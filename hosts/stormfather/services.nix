{ config, pkgs, ... }:
{
	imports = [
		../../modules/services
		../../modules/sops.nix
	];

	sops = {
		secrets."grist-password-hash" = { };
		templates."grist.env".content = ''
			GRIST_PASSWORD_HASH=${config.sops.placeholder."grist-password-hash"}
		'';
	};

	hosted-services = {
		domain = "tinkrtech.net";
		ip = "10.0.0.99";
		
		docker.enable = false;

		grist = {
			enable = true;
			subdomain = "grist";
			port = 8108;
			data-dir = "/mnt/vdev1/Grist";
			org = "vanasa";
			
			username = "jade@tinkrtech.net";
			password-env-file = config.sops.templates."grist.env".path;
		};

		immich = {
			enable = true;
			subdomain = "photos";
			port = 8098;
			media-dir = "/mnt/vdev1/Photos";
		};

		jellyfin = {
			enable = true;
			subdomain = "jellyfin";
			port = 8096;
			media-dir = "/mnt/vdev1/Media";
			cache-dir = "/mnt/vdev1/configs/jellyfin/cache";
			config-dir = "/mnt/vdev1/configs/jellyfin/config/config"; 
			data-dir = "/mnt/vdev1/configs/jellyfin/config";
		};

		pihole = {
			enable = true;
			subdomain = "dns";
			port = 8102;
		};
	
		uptime-kuma = {
			enable = true;
			subdomain = "status";
			port = 8106;
			data-dir = "/mnt/vdev1/configs/UptimeKuma";
		};

		vaultwarden = {
			enable = true;
			subdomain = "vault";
			port = 8104;
		};
		
		wireguard = {
			enable = true;
			port = 37073;
		};
	};
}
