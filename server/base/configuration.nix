{ secrets, ... }:
{
  networking.firewall.enable = true;
  imports = [
    secrets.server.common
    ./noswap.nix
  ];
  custom.device.type = "server";
  custom.traefik.enable = true;
}
