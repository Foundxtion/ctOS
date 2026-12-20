{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.graphical;
in
with lib;
{
	imports = [ ./boot.nix ];

	options = {
		fndx.graphical = {
			enable = mkEnableOption "ctOS graphic interface";
			enableTouchpad = mkEnableOption "touchpad on ctOS graphical interface";
			background = mkOption {
				default = ../../wallpapers/macos-1.jpg;

				description = mdDoc "ctOS background for graphical interface";
			};
			loginBackground = mkOption {
				default = ../../wallpapers/macos-1.jpg;

				description = mdDoc "ctOS login background for graphical interface";
			};
			loginPicture = mkOption {
				default = null;
				example = literalExpression "./me.jpg";
				type = types.nullOr types.path;
				description = mdDoc ''
          Account picture of the ctOS user (fndx.user.name) on the login
          window. Null shows the picture the account already has, or a
          grey silhouette. It takes precedence over ~/.face.icon and
          AccountsService pictures.
        '';
			};
			hidpi = mkOption {
				default = false;
				description = mdDoc "Option to set the dpi for 4K Display and Apple's Retina Display";
				type = types.bool;
			};
			wm = mkOption {
				type = types.enum [
					"i3"
					"hyprland"
				];
				default = "i3";
				description = mdDoc "Window manager to use (i3 or hyprland)";
			};
			cursor = {
				size = mkOption {
					type = types.ints.positive;
					default = 24;
					description = "Cursor size in logical pixels, shared by SDDM and desktop sessions.";
				};
				name = mkOption {
					type = types.str;
					default = "macOS";
					description = "Cursor theme directory name.";
				};
				package = mkOption {
					type = types.package;
					default = pkgs.apple-cursor;
					description = "Package containing the cursor theme.";
				};
			};
			sddm = {
				theme = mkOption {
					type = types.str;
					default = "ctos";
					description = mdDoc "Theme directory name inside the SDDM theme package.";
				};
				themePackage = mkOption {
					type = types.package;
					# The ctOS login window: Qt 6 QML modelled on macOS's.
					default = pkgs.callPackage ./sddm/macos.nix { background = cfg.loginBackground; };
					description = mdDoc "SDDM theme package. Match SDDM's Qt version to the theme's dependencies.";
				};
			};
		};
	};

	config = mkMerge [
		(mkIf cfg.enable {
			environment.systemPackages = with pkgs; [
				google-chrome
				feh
			];

			services.xserver.dpi = if (cfg.hidpi) then 200 else 90;

			fndx.packages = {
				firefox.enable = true;
				i3.enable = cfg.wm == "i3";
				hyprland.enable = cfg.wm == "hyprland";
			};

			fndx.hardware = {
				bluetooth.enable = true;
				pulseaudio.enable = cfg.wm == "i3";
				pipewire.enable = cfg.wm == "hyprland";
				touchpad.enable = cfg.enableTouchpad && cfg.wm == "i3";
			};

			fonts = {
				enableDefaultPackages = true;
				enableGhostscriptFonts = true;
				packages = with pkgs; [
					corefonts
					nerd-fonts.dejavu-sans-mono
					nerd-fonts.iosevka
					nerd-fonts.meslo-lg
					unifont_upper
					google-fonts
				];
			};
		})
		(mkIf (cfg.enable || config.fndx.packages.i3.enable || config.fndx.packages.hyprland.enable) {
			# The greeter's display protocol is independent of the user's session.
			# An X11 SDDM greeter can launch Hyprland's registered Wayland session.
			services.xserver.enable = true;
			services.displayManager = {
				autoLogin.enable = mkDefault false;
				defaultSession = mkDefault (if config.fndx.packages.hyprland.enable then "hyprland" else "none+i3");
				sddm = {
					enable = true;
					package = mkDefault pkgs.kdePackages.sddm;
					wayland.enable = mkDefault false;
					theme = mkDefault "${cfg.sddm.themePackage}/share/sddm/themes/${cfg.sddm.theme}";
					# The theme's glyphs are SVG.
					extraPackages = mkDefault [ pkgs.kdePackages.qtsvg ];
					settings = {
						# The greeter reads the battery and Wi-Fi state from sysfs.
						General.GreeterEnvironment = mkDefault (
							concatStringsSep "," (
								optional (
									config.services.displayManager.sddm.wayland.enable
									&& config.services.displayManager.sddm.wayland.compositor == "kwin"
								) "QT_WAYLAND_SHELL_INTEGRATION=layer-shell"
								++ [ "QML_XHR_ALLOW_FILE_READ=1" ]
							)
						);
						Theme = {
							CursorTheme = mkDefault cfg.cursor.name;
							CursorSize = mkDefault cfg.cursor.size;
						};
					};
				};
			};
			environment.systemPackages = [
				cfg.sddm.themePackage
				cfg.cursor.package
			]
			# SDDM looks for <user>.face.icon in share/sddm/faces before anything else.
			++ optional (cfg.loginPicture != null) (
				pkgs.runCommand "ctos-login-picture" { } ''
          install -Dm444 "${cfg.loginPicture}" "$out/share/sddm/faces/${config.fndx.user.name}.face.icon"
        ''
			);
			home-manager.sharedModules = [
				{
					home.pointerCursor = {
						enable = mkDefault true;
						gtk.enable = mkDefault true;
						x11.enable = mkDefault true;
						package = mkDefault cfg.cursor.package;
						name = mkDefault cfg.cursor.name;
						size = mkDefault cfg.cursor.size;
					};
				}
			];
		})
	];
}
