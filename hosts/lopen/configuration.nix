{ config, pkgs, inputs, ... }:
{
	imports = [ 
		./hardware-configuration.nix
		./networking.nix

		../../modules/defaults
		../../modules/desktop-envs/dwm
		../../modules/nas-nfs.nix
		../../modules/no-tpm.nix
	];
	sops.age.keyFile = "/home/jade/.config/sops/age/keys.txt";
	users.users.jade.packages = with pkgs; [
		termusic
		playerctl
	];

	# List packages installed in system profile. To search, run:
	# $ nix search wget
	environment.systemPackages = with pkgs; [
		deploy-rs
		nixfmt
		qrencode
		wireguard-tools
		uv
	];
	
	programs.nix-ld.enable = true;
	# This value determines the NixOS release from which the default
	# settings for stateful data, like file locations and database versions
	# on your system were taken. It‘s perfectly fine and recommended to leave
	# this value at the release version of the first install of this system.
	# Before changing this value read the documentation for this option
	# (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
	system.stateVersion = "25.05"; # Did you read the comment?
}
