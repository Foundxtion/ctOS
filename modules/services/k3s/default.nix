{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.services.k3s;
in
with lib;
{
	imports = [
		./maintenance.nix
	];
	options = {
		fndx.services.k3s = {
			enable = mkEnableOption "k3s for ctOS";
			token = mkOption {
				example = [ "super private token" ];
				type = types.str;
				description = mdDoc ''
          					The token used for authentication.
          					You can generate this token with the following command:
          					```sh
          					pwgen -s -n 16 | head -n1
          					```
          				'';
			};
			headNode = mkEnableOption "head node of the cluster";
			headAddress = mkOption {
				example = [ "http://head-node:6443" ];
				default = "";
				type = types.str;
				description = mdDoc ''
          					Set the address towards the head-node of the cluster.
          					Warning: Set this attribute only for nodes that are not the head-node. 
          				'';
			};
		};
	};

	config = mkIf cfg.enable {
		assertions = [
			{
				assertion = (cfg.headNode == (cfg.headAddress == ""));
				message = "The headNode and headAddress attributes have been set together.";
			}
		];

		services.k3s = {
			enable = true;
			role = "server";
			token = cfg.token;
			clusterInit = cfg.headNode;
			serverAddr = mkIf (!cfg.headNode) cfg.headAddress;

			extraKubeletConfig = {
				nodeLeaseDurationSeconds = 240;
				nodeStatusUpdateFrequency = "10s";
				nodeStatusReportFrequency = "5m";
			};

			extraFlags = [
				"--write-kubeconfig-mode 0600"
				"--disable servicelb"
				"--disable local-storage"

				"--kube-controller-manager-arg=node-monitor-grace-period=5m"
				"--kube-controller-manager-arg=leader-elect-lease-duration=30s"
				"--kube-controller-manager-arg=leader-elect-renew-deadline=20s"
				"--kube-controller-manager-arg=leader-elect-retry-period=5s"

				"--kube-scheduler-arg=leader-elect-lease-duration=30s"
				"--kube-scheduler-arg=leader-elect-renew-deadline=20s"
				"--kube-scheduler-arg=leader-elect-retry-period=5s"

				"--kube-cloud-controller-manager-arg=leader-elect-lease-duration=30s"
				"--kube-cloud-controller-manager-arg=leader-elect-renew-deadline=20s"
				"--kube-cloud-controller-manager-arg=leader-elect-retry-period=5s"
			];
		};

		# Wrangler manages the internal k3s and k3s-etcd elections.
		systemd.services.k3s.environment.CATTLE_ELECTION_RETRY_PERIOD = "5s";

		# for longhorn
		systemd.tmpfiles.rules = [
			"L+ /usr/local/bin - - - - /run/current-system/sw/bin"
		];
		virtualisation.docker.logDriver = "json-file";

		environment.systemPackages = [ pkgs.nfs-utils ];
		services.openiscsi = {
			enable = true;
			name = "${config.networking.hostName}-initiatorhost";
		};
	};
}
