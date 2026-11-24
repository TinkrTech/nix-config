{ config, pkgs, lib, ... }:
{
	imports = [
		../../modules/sops.nix
	];
	
	nix.settings.trusted-users = [ "root" "admin" ];
	security.sudo.wheelNeedsPassword = false;
	
	services.openssh.settings.AllowUsers = [ "admin" "vanasa" ];

	sops.secrets = {
		"admin/passwordHash".neededForUsers = true;
		"vanasa/passwordHash".neededForUsers = true;
	};
	
	users.groups.admin = {
		gid = 1000;
	};
	
	users.groups.vanasa = {
		gid = 3000;
	};

	users.groups.apps = {
		gid = 568;
	};

	# High-privilege user for system admin
	users.users.admin = {
		isNormalUser = true;
		description = "Admin";
		uid = 1000;
		group = "admin";
		extraGroups = [ "vanasa" "apps" "docker" "networkmanager" "wheel" ];
		packages = with pkgs; [
		];

		openssh.authorizedKeys.keys = [
			"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOQKNo6ldbeXdlj70TCb9S41EXzsgum5Q94o/2S4Ywh7 jade@Ryzen-Desktop"
			"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGk8iiJUsUpaxWnJc0PRIneTrt0Oz8fHgR2+5wDuwURf jade@lopen"
		];

		hashedPasswordFile = config.sops.secrets."admin/passwordHash".path;
	};
	
	# Low-privilege user for shares
	users.users.vanasa = {
		isNormalUser = true;
		description = "vanasa";
		uid = 3000; # keep same uid as vanasa on truenas
		group = "vanasa";
		openssh.authorizedKeys.keys = [
			"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFtiSdfFJ3zCLbrnsaMt81YSH9cKWEpPxm+pSSDn9eOY jade@lopen"
			"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBclSo6bBh2PgFgUvMpS3Da/OIPuxe6jTrhVQ4kry56f jade@Ryzen-Desktop"
		];
		hashedPasswordFile = config.sops.secrets."vanasa/passwordHash".path;
	};

	users.users.apps = {
		isSystemUser = true;
		description = "apps";
		uid = 568;
		group = "apps";
	};
}
