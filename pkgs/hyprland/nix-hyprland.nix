{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.packages.hyprland;
in
with lib;
{
	options = {
		fndx.packages.hyprland = {
			enable = mkEnableOption "Hyprland for ctOS";
			openSshTab = {
				enable = mkEnableOption "Opening of an alacritty directly connecting to an ssh session";
				userName = mkOption {
					example = "user";
					type = types.str;
					description = mdDoc "The user to connect during the ssh session";
				};
				domainName = mkOption {
					example = "example.org";
					type = types.str;
					description = mdDoc "The domain on which to connect during the ssh session";
				};
			};
		};
	};

	config = mkIf cfg.enable {
		# Register Hyprland's Wayland desktop entry with display managers and
		# enable its system integration independently of Home Manager.
		programs = {
			hyprland.enable = true;
			hyprlock.enable = true;
		};
		xdg.portal = {
			enable = true;
			extraPortals = with pkgs; [ xdg-desktop-portal-hyprland ];
			config.common.default = [ "hyprland" ];
		};

		fndx.packages = {
			rofi.enable = true;
			alacritty.enable = true;
			nautilus.enable = true;
			gtk.enable = true;
		};

		environment.sessionVariables.NIXOS_OZONE_WL = "1";

		# GNOME Calendar, which the shell's calendar widget opens, keeps its
		# calendars in Evolution Data Server.
		services.gnome.evolution-data-server.enable = true;
	};
}
