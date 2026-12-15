{
  imports = [ ../packages/promisc.nix ];
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.
  services.tor.enable = true;
  services.tor.client.enable = true;
}
