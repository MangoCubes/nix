{ config, ... }:
{
  virtualisation = {
    graphics = false;
    writableStoreUseTmpfs = false;
    useNixStoreImage = true;
    writableStore = true;
    qemu.forceAccel = true;
    qemu.options = [ "-set drive.drive1.discard=unmap" ];
  };
  services.fstrim = {
    enable = true;
    interval = "daily";
  };
  systemd.services.nix-store-verify = {
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.nix.package}/bin/nix-store --verify --repair";
    };
  };
}
