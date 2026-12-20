{
	lib,
	stdenv,
	fetchFromGitHub,
	runCommand,
	writeShellScript,
	cmake,
	pkg-config,
	libpcap,
	libev,
	libnl,
	python3,
	bash,
	coreutils,
	gnused,
	gawk,
	gnugrep,
	util-linux,
	procps,
	iproute2,
	iputils,
	iw,
	networkmanager,
	systemd,
	openssl,
	hostname,
	libnotify,
	wl-clipboard,
	xdg-utils,
	libarchive,
	glib,
	gobject-introspection,
	bluez,
}:
# AirDrop for the ctOS shell (SPEC.md section 11): the omdrop receiver and
# sender, over AWDL run in user space by OWL, as assembled by omdrop-owl for
# Wi-Fi cards without Apple's firmware.
#
# Everything is fetched from its upstream at a pinned commit and laid out the
# way omdrop-owl's own package does it; what changes is where things live,
# because the upstream tools assume /usr/lib/omdrop and a conventional PATH.
let
	omdropOwl = fetchFromGitHub {
		owner = "t4t5";
		repo = "omdrop-owl";
		rev = "1a952d21f798bd045e505a5dc583f940b025177a";
		hash = "sha256-HzFq/c27G5zQBTNUJjNXI+G8MuJXdlmc+UgUhPx9/wo=";
	};
	# The Omarchy plugin: only its command line, receiver and identity tools
	# are used; its panel is replaced by the shell's own.
	omdropPlugin = fetchFromGitHub {
		owner = "brentkearney";
		repo = "omdrop-plugin";
		rev = "0238a47985abc04f01402f84b409a5c3c9f5cc8d";
		hash = "sha256-5Ggp9UKeGB+ZHK5LTjyJE/VVjxPnnI4g6ndRBlEMaFY=";
	};
	# The radio-independent tools omdrop-owl reuses, at the commit it pins.
	omdropAwdl = fetchFromGitHub {
		owner = "brentkearney";
		repo = "omdrop-awdl";
		rev = "534f91a525337951ca19c311e53d333bd6d55100";
		hash = "sha256-GqxaM/5Qnj458AQPdHp1Jyfa6HK7tdybO6xDBbKUWc4=";
	};

	owl = stdenv.mkDerivation {
		pname = "owl";
		version = "0-unstable-2026-09-26";
		src = fetchFromGitHub {
			owner = "jedbillyb";
			repo = "owl";
			rev = "832d70f815c3d4a06a02117bf0fc5e868daa1ff0";
			fetchSubmodules = true;
			hash = "sha256-wke+tR6E4mfmzlGw1tgXiYOkSxeIRvaOmOYNWXIUVR8=";
		};
		patches = [
			"${omdropOwl}/patches/owl-01-tx-rate.patch"
			"${omdropOwl}/patches/owl-02-awdl-addr.patch"
		];
		nativeBuildInputs = [
			cmake
			pkg-config
		];
		buildInputs = [
			libpcap
			libev
			libnl
		];
		# The bundled googletest predates CMake 3.5 and is never built.
		cmakeFlags = [ "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" ];
		buildFlags = [ "owl" ];
		installPhase = ''
      runHook preInstall
      install -Dm755 daemon/owl "$out/bin/owl"
      runHook postInstall
    '';
		meta.license = lib.licenses.gpl3Plus;
	};

	python = python3.withPackages (
		ps: with ps; [
			libarchive-c
			pillow
			zeroconf
			ifaddr
			dbus-python
			pygobject3
		]
	);

	# omdrop announces what it received through Omarchy's notifier; this stands
	# in for it and hands the notification to whichever daemon is running, which
	# under the ctOS shell is the shell itself.
	notifier = writeShellScript "omarchy-notification-send" ''
    timeout=8000 image= title= body= run=()
    while [ $# -gt 0 ]; do
      case "$1" in
      -t) timeout=$2; shift 2 ;;
      --image) image=$2; shift 2 ;;
      --exec) shift; run=("$@"); break ;;
      *) if [ -z "$title" ]; then title=$1; else body=$1; fi; shift ;;
      esac
    done
    args=(--app-name AirDrop --expire-time "$timeout" --hint string:x-ctos-source:airdrop)
    [ -n "$image" ] && args+=(--hint "string:image-path:$image")
    if [ ''${#run[@]} -gt 0 ]; then
      # Waits for the notification to be answered, so it must not hold omdrop up.
      ( [ "$(${libnotify}/bin/notify-send "''${args[@]}" --action default=Open "$title" "$body")" = default ] && exec "''${run[@]}" ) >/dev/null 2>&1 &
    else
      ${libnotify}/bin/notify-send "''${args[@]}" "$title" "$body"
    fi
  '';

	# pkexec comes from the setuid wrappers; everything else is named here
	# because pkexec and transient systemd units both start from an empty PATH.
	rootPath = lib.makeBinPath [
		bash
		coreutils
		gnused
		gawk
		gnugrep
		util-linux
		procps
		iproute2
		iputils
		iw
		networkmanager
		python
		owl
	];
	userPath =
		"/run/wrappers/bin:"
		+ lib.makeBinPath [
			bash
			coreutils
			gnused
			gawk
			gnugrep
			util-linux
			procps
			iproute2
			systemd
			openssl
			hostname
			python
			wl-clipboard
			xdg-utils
		];
in
runCommand "omdrop-0.14.2"
	{
		passthru = { inherit owl python; };
		meta = {
			description = "AirDrop between Linux and Apple devices: omdrop over OWL";
			homepage = "https://github.com/t4t5/omdrop-owl";
			# omdrop MIT, omdrop-awdl's tools GPL-2.0-only, OWL GPL-3.0-or-later; they
			# run as separate programs. omdrop-owl's own helper carries no licence
			# statement upstream.
			license = with lib.licenses; [
				mit
				gpl2Only
				gpl3Plus
			];
			platforms = lib.platforms.linux;
			mainProgram = "omdrop";
		};
	}
	''
      lib="$out/lib/omdrop"
      plugin="$out/share/omdrop"
      mkdir -p "$lib" "$plugin" "$out/bin" "$out/libexec" "$out/share/polkit-1/actions"

      # ── The radio side: one directory, as upstream's /usr/lib/omdrop ──
      install -m755 ${omdropOwl}/userspace/omdrop-discoverable "$lib/omdrop-discoverable"
      install -m644 ${omdropOwl}/userspace/owl-profiles "$lib/owl-profiles"
      ln -s ${owl}/bin/owl "$lib/owl"
      for tool in send-to-peer airdrop-send.py awdl-af-parse.py awdl_identity.py awdl_debug.py \
                  ble-airdrop-adv.py awdl-airdrop-adv.py awdl-mdns-respond.py; do
        install -m755 "${omdropAwdl}/userspace/$tool" "$lib/$tool"
      done
      # The helper finds OWL and its profiles beside its real path; keep OWL a
      # real file there, not a link out of the directory.
      rm "$lib/owl" && install -m755 ${owl}/bin/owl "$lib/owl"
      substituteInPlace "$lib/omdrop-discoverable" \
        --replace-fail "set -uo pipefail" "set -uo pipefail
    export PATH=${rootPath}"
      sed -i "1s|.*|#!${bash}/bin/bash|" "$lib/omdrop-discoverable"
      for script in "$lib"/*.py "$lib/send-to-peer"; do
        sed -i "1s|.*|#!${python}/bin/python3|" "$script"
      done
      # send-to-peer reaches the helper through pkexec, which lives in the wrappers.
      substituteInPlace "$lib/send-to-peer" --replace-quiet '"pkexec"' '"/run/wrappers/bin/pkexec"'

      # ── The user side: omdrop's layout, with manifest.json above bin/ ──
      cp -r ${omdropPlugin}/bin ${omdropPlugin}/share ${omdropPlugin}/manifest.json "$plugin/"
      chmod -R u+w "$plugin"
      rm -f "$plugin/bin/pick.py"
      ln -s ${notifier} "$out/libexec/omarchy-notification-send"
      substituteInPlace "$plugin/bin/omdrop" \
        --replace-fail "set -uo pipefail" "set -uo pipefail
    export PATH=$out/libexec:${userPath}:\$PATH" \
        --replace-fail "/usr/lib/omdrop/omdrop-discoverable" "$lib/omdrop-discoverable" \
        --replace-fail "/usr/lib/omdrop/send-to-peer" "$lib/send-to-peer"
      sed -i "1s|.*|#!${bash}/bin/bash|" "$plugin/bin/omdrop"
      for script in "$plugin"/bin/*.py; do
        sed -i "1s|.*|#!${python}/bin/python3|" "$script"
      done
      # The receiver's unit is rendered from this template on every `omdrop on`.
      substituteInPlace "$plugin/share/airdrop-receiver.service" \
        --replace-fail "ExecStart=/usr/bin/python3" "Environment=PATH=${userPath}
    ExecStart=${python}/bin/python3"
      ln -s "$plugin/bin/omdrop" "$out/bin/omdrop"
      ln -s "$lib/omdrop-discoverable" "$out/bin/omdrop-discoverable"

      # The polkit action names the helper by its real path.
      substitute ${omdropOwl}/packaging/omdrop-owl.policy "$out/share/polkit-1/actions/io.github.t4t5.omdrop-owl.policy" \
        --replace-fail "/usr/lib/omdrop/omdrop-discoverable" "$lib/omdrop-discoverable"
  ''
