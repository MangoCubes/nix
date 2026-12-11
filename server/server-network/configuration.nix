# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ secrets, ... }:
{
  imports = [
    secrets.hw.server-network
    ./home.nix
    ./traefik.nix

    ../packages/podman/adguard.nix
    ../packages/podman/headscale.nix

    secrets.server-network.restic
    ../packages/restic.nix
  ];

  custom.domain = "vpn.skew.ch";
}
