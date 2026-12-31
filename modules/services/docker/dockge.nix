{ config, lib, ... }:
let
	cfg = config.hosted-services;
	volumes = {
		data = "/var/lib/dockge";
		stacks = "/var/lib/dockge/stacks";
	};
in
{
	config = lib.mkIf cfg.docker.enable {
		system.activationScripts.dockge-dirs = ''
			mkdir -p ${volumes.data} ${volumes.stacks}
		'';
	
		virtualisation.oci-containers.containers.dockge = {
			image = "louislam/dockge:latest";
			autoStart = true;
			ports = [ "5001:5001" ];
			volumes = [
				"${volumes.data}:/app/data"
				"${volumes.stacks}:/opt/stacks"
				"/var/run/docker.sock:/var/run/docker.sock"
			];
			environment = {
				DOCKER_RESTART_POLICY = "unless-stopped";
			};
		};

		services.caddy.virtualHosts."dockge.tinkrtech.net".extraConfig = ''
			reverse_proxy ${cfg.ip}:5001
		'';
	};
}
