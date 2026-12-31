{ config, pkgs, lib, ... }:
let
	cfg = config.hosted-services;
	url = "${cfg.grist.subdomain}.${cfg.domain}";
in
{
	options.hosted-services.grist = (import ./_options.nix { inherit lib; }) // {
		enable = lib.mkEnableOption "grist";
		
		username = lib.mkOption {
			type = lib.types.str;
		};

		password-env-file = lib.mkOption {
			type = lib.types.path;
		};

		data-dir = lib.mkOption {
			type = lib.types.path;
			default = "/var/lib/grist";
			description = "The path that will hold persistent data.";
		};
		org = lib.mkOption {
			type = lib.types.str;
			default = "local";
			description = "The name of the organization. e.g. 'local'. See https://getgrist.com for more info."; 
		};
	};

	config = lib.mkIf cfg.grist.enable {
		virtualisation.docker = {
			enable = true;
		};
		virtualisation.oci-containers.backend = "docker";

		virtualisation.oci-containers.containers.grist = {
			image = "gristlabs/grist:latest";
			autoStart = true;
			ports = [ "${toString cfg.grist.port}:8484" ];
			volumes = [ "${cfg.grist.data-dir}:/persist" ];
			
			environment = {
				APP_HOME_URL = "https://${url}";
				GRIST_FORWARD_AUTH_HEADER = "X-Forwarded-User";
				GRIST_SINGLE_ORG = cfg.grist.org;
			};
		};

		services.caddy.virtualHosts."${url}".extraConfig = ''
			basic_auth bcrypt Grist {
				${cfg.grist.username} {env.GRIST_PASSWORD_HASH}
			}
			
			reverse_proxy ${cfg.ip}:${toString cfg.grist.port} {
				header_up X-Forwarded-User {http.auth.user.id}
				header_up X-Forwarded-Proto {http.request.scheme}
			}
		'';

		systemd.services.caddy.serviceConfig.EnvironmentFile = cfg.grist.password-env-file;
	};
}
