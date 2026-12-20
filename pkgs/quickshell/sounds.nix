{
	lib,
	fetchurl,
	runCommand,
}:
# Sound effects of the shell (SPEC.md section 10). They are Apple's own
# recordings: fetched at pinned commits when the system is built, never stored
# in this repository, and not covered by its license.
let
	sapphire = "https://raw.githubusercontent.com/cshariq/Sapphire/dac4dd52e12cc419c28ebea0664ed1412a44f1e8/SystemSounds";
	bigSur = "https://raw.githubusercontent.com/ThisIsNoahEvans/BigSurSounds/20dab112698edc9523afe9f09b8e921f75da8a96/sounds";
	fetch =
		name: urls: hash:
		fetchurl {
			inherit name urls hash;
			meta.license = lib.licenses.unfree;
		};
	# effect name = file; the shell looks effects up by name, whatever the extension.
	sounds = {
		"power-connect.caf" = fetch "connect_power.caf" [
			"https://raw.githubusercontent.com/extratone/iOSSystemSounds/04048879c4b16f2372009e1a1d75207647ce16da/caf/connect_power.caf"
			"https://raw.githubusercontent.com/rob-paprocki/iOS-System-Sounds/7d389913639532e390bf9bbf59f2f933f13f2bd0/Current/UI%20Sounds/iPhone/Connect%20Power.caf"
		] "sha256-B5i5S/sJN2wl5Ra8rQWtf5v+mq5vlAfbn/ExggvKdyI=";
		"volume.aiff" = fetch "volume.aiff" [
			"https://raw.githubusercontent.com/dannystewart/volumeHUD/ceb8939997cc93ed0c917254f4cf3d147088b966/volumeHUD/Assets.xcassets/volume.dataset/volume.aiff"
		] "sha256-BbpR+k03/8ODuEJ6DPCNpoh2Gmr7l99+gop2Pvvcj/I=";
		"screenshot.aif" = fetch "screen-capture.aif" [
			"${sapphire}/system/Screen%20Capture.aif"
			"https://raw.githubusercontent.com/SamuelZ12/screen-scribe/b93dd82e7badddd6342cdbb0aebefb91e53cc8e2/ScreenScribe/Screen%20Capture.aif"
		] "sha256-da1wIypNjGTvpCehV7n86fOrKYT0iXtjsYtzSeSzPQ8=";
		"notification.aiff" = fetch "Tink.aiff" [
			"${bigSur}/error/Tink.aiff"
		] "sha256-tjTpwDvc5BNTOlH8MtimMbOahiGx7o+asYJbbKBDFwI=";
		"error.aiff" = fetch "Basso.aiff" [
			"${bigSur}/error/Basso.aiff"
		] "sha256-xBszcptNf4lQc1eK23GSvEFXHM7IVcaxLYEnpGSwVEU=";
		"airdrop-received.aiff" = fetch "Hero.aiff" [
			"${bigSur}/error/Hero.aiff"
		] "sha256-k8TG2rOHkU7pA+PbtpMrghkorCayJUq/j1ZC18uIayw=";
		"airdrop-sent.caf" = fetch "SentMessage.caf" [
			"${sapphire}/system/SentMessage.caf"
			"${bigSur}/system/SentMessage.caf"
		] "sha256-M6e4ABbeVyMnfzWw/ky1sz/L579HOGgOl/Bp1s/H6OA=";
	};
in
runCommand "ctos-shell-sounds"
	{
		meta = {
			description = "macOS sound effects for the ctOS shell";
			license = lib.licenses.unfree;
		};
	}
	''
    mkdir -p "$out"
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: file: ''ln -s ${file} "$out/${name}"'') sounds
    )}
  ''
