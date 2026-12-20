{
	lib,
	runCommand,
	background,
	blur ? 0,
}:
# The ctOS login window: a Qt 6 SDDM theme modelled on macOS's.
# `background` is fndx.graphical.loginBackground; `blur` (0–1) softens it.
runCommand "ctos-sddm-theme"
	{
		meta = {
			description = "macOS-style SDDM login window for ctOS";
			license = lib.licenses.gpl3Plus;
			platforms = lib.platforms.linux;
		};
	}
	''
    theme="$out/share/sddm/themes/ctos"
    mkdir -p "$theme"
    cp -r ${./macos}/. "$theme/"
    chmod -R u+w "$theme"
    # Interpolation copies a local wallpaper path into the store.
    cat > "$theme/theme.conf" <<CONF
    [General]
    background=${background}
    blur=${toString blur}
    CONF
  ''
