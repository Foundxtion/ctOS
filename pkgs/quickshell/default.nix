{
	lib,
	pkgs,
	sounds ? pkgs.callPackage ./sounds.nix { },
	wallpaper ? null,
	screenshotDir ? null,
	airdrop ? null,
}:
# The ctOS shell (SPEC.md section 15): `fndx-quickshell` starts it,
# `ctos-shell-ipc` talks to it, and `ctos-shell-key` is what key bindings run.
let
	config = ./quickshell-config;
	quickshell = "${pkgs.quickshell}/bin/quickshell";
	# What the shell and its scripts call. Network, Bluetooth and session tools
	# are expected on the system path already.
	tools = with pkgs; [
		pipewire
		wireplumber
		grim
		slurp
		wl-clipboard
		brightnessctl
		xdg-utils
		coreutils
		gawk
	];
	path = lib.makeBinPath tools;

	shell = pkgs.writeShellScriptBin "fndx-quickshell" ''
    export PATH=${path}''${PATH:+:$PATH}
    ${lib.optionalString (sounds != null) "export CTOS_SHELL_SOUNDS=${sounds}"}
    ${lib.optionalString (wallpaper != null) "export CTOS_SHELL_WALLPAPER=${wallpaper}"}
    ${lib.optionalString (
      screenshotDir != null
    ) "export CTOS_SHELL_SCREENSHOTS=${lib.escapeShellArg screenshotDir}"}
    ${lib.optionalString (airdrop != null) "export CTOS_SHELL_AIRDROP=${airdrop}"}
    exec ${quickshell} -p ${config}
  '';

	ipc = pkgs.writeShellScriptBin "ctos-shell-ipc" ''
    exec ${quickshell} -p ${config} ipc call "$@"
  '';

	# Hardware keys must keep working when the shell is not running, so each
	# action falls back to the tool the shell would have driven.
	key = pkgs.writeShellApplication {
		name = "ctos-shell-key";
		runtimeInputs = tools;
		text = ''
      ipc() { ${quickshell} -p ${config} ipc call "$@" 2>/dev/null; }
      case "''${1:-}" in
      volume-up)       ipc volume up       || wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 6.25%+ ;;
      volume-down)     ipc volume down     || wpctl set-volume @DEFAULT_AUDIO_SINK@ 6.25%- ;;
      volume-mute)     ipc volume mute     || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
      mic-mute)        ipc volume micMute  || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
      brightness-up)   ipc brightness up   || brightnessctl -q set 6%+ ;;
      brightness-down) ipc brightness down || brightnessctl -q set 6%- ;;
      media-play)      ipc media playPause || true ;;
      media-next)      ipc media next      || true ;;
      media-previous)  ipc media previous  || true ;;
      screenshot)      ipc screenshot full ;;
      screenshot-region) ipc screenshot region ;;
      screenshot-window) ipc screenshot window ;;
      control-center)  ipc controlcenter toggle ;;
      notifications)   ipc notifications toggle ;;
      *) echo "usage: ctos-shell-key <action>" >&2; exit 2 ;;
      esac
    '';
	};
in
pkgs.symlinkJoin {
	name = "ctos-shell";
	paths = [
		shell
		ipc
		key
	];
	passthru = { inherit config sounds; };
	meta.mainProgram = "fndx-quickshell";
}
