{ config, lib, pkgs, ... }:
let
	cfg = config.hosted-services;
	url = "${cfg.pihole.subdomain}.${cfg.domain}";
in
{
	options.hosted-services.pihole = (import ./_options.nix { inherit lib; }) // {
		enable = lib.mkEnableOption "pihole";
	};

	config = lib.mkIf cfg.pihole.enable {
		services.pihole-ftl = {
			enable = true;
			settings = {
				dns.upstreams = [
					"9.9.9.9" # Quad9
					"1.1.1.1" # cloudflare
				];
				misc.dnsmasq_lines = [
					"address=/${cfg.domain}/${cfg.ip}"
				];
				# local DNS resolving
				dns.hosts = [ "${cfg.ip} ${cfg.domain}" ];	
			};
			
			lists = [
				{
					url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
					type = "block";
					enabled = true;
					description = "hagezi blocklist";
				}
			];
			openFirewallDNS = true;
			openFirewallDHCP = true;
		};
		
		services.pihole-web = {
			enable = true;
			ports = [ "${toString cfg.pihole.port}s" ];
		};

		services.caddy.virtualHosts."${url}".extraConfig = ''
			reverse_proxy ${cfg.ip}:${toString cfg.pihole.port}
		'';
	};
}
