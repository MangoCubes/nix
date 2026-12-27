{ config, ... }:
{
  # Import is basically "merge these files into this file"
  # This allows you to split files into multiple parts
  imports = [
    ./time.nix
    ./users.nix
    ./environment.nix
    ./home.nix
    ./packages/tailscale.nix
    ./packages/zsh.nix
    ./packages/ssh.nix
    ./packages/podman.nix
    ./packages/podman/traefik.nix
    ../vm/dev/host.nix
  ];
  custom.ssh = config.custom.device.type != "vm";
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
  services.udisks2 = {
    enable = true;
    mountOnMedia = true;
  };
}
