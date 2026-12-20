{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.packages.airdrop;
	omdrop = pkgs.callPackage ./. { };
in
with lib;
{
	options.fndx.packages.airdrop = {
		enable = mkEnableOption ''
      AirDrop with nearby Apple devices, through omdrop over OWL. Off by
      default: it lets the active local session start a root helper without a
      password, puts the Wi-Fi card's station address on a monitor interface,
      and in "Everyone" mode accepts files from any nearby device unprompted.
      Tested upstream on the MediaTek MT7925; the access point has to be on
      channel 6, 44 or 149
    '';
		package = mkOption {
			type = types.nullOr types.package;
			default = if cfg.enable then omdrop else null;
			readOnly = true;
			description = "The omdrop package the shell drives, or null when AirDrop is off.";
		};
	};

	config = mkIf cfg.enable {
		environment.systemPackages = [ omdrop ];
		# The policy that lets the active session run the radio helper.
		security.polkit.enable = true;

		# awdl0 is OWL's tap device and mon0 its monitor interface: NetworkManager
		# must leave both alone, or awdl0 loses the link-local address transfers
		# are delivered to.
		networking.networkmanager.unmanaged = [
			"interface-name:awdl0"
			"interface-name:mon0"
		];

		# The receiver listens on every interface; only AWDL may reach it.
		networking.firewall.interfaces.awdl0.allowedTCPPorts = [ 8771 ];

		# The receiver's unit is confined to the download folder, which therefore
		# has to exist.
		systemd.tmpfiles.rules = [
			"d /home/${config.fndx.user.name}/Downloads 0755 ${config.fndx.user.name} users -"
		];
	};
}
