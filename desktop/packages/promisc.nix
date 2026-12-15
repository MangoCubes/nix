{
  config,
  lib,
  utils,
  pkgs,
  username,
  ...
}:
let
  cfg = config.custom.networking.secondary;
  dev = "sys-subsystem-net-devices-${utils.escapeSystemdPath cfg.name}.device";
  scan = pkgs.writeShellApplication {
    name = "aircrack-scan";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.iw
      pkgs.aircrack-ng
    ];
    text = ''
      iface=${lib.escapeShellArg cfg.name}

      restore() {
        ip link set dev "$iface" down
        iw dev "$iface" set type managed
        ip link set dev "$iface" up
      }

      trap restore EXIT

      ip link set dev "$iface" down
      iw dev "$iface" set type monitor
      ip link set dev "$iface" up
      airodump-ng ''${1:+-c "$1"} -w handshake "$iface"
    '';
  };
in
lib.mkIf (cfg != null) (
  lib.mkMerge [
    (lib.mkIf (cfg.mode == "promisc") {
      systemd.services."promisc-${cfg.name}" = {
        bindsTo = [ dev ];
        after = [ dev ];
        wantedBy = [ dev ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.iproute2}/bin/ip link set dev ${cfg.name} promisc on";
          ExecStop = "${pkgs.iproute2}/bin/ip link set dev ${cfg.name} promisc off";
        };
      };
    })

    (lib.mkIf (cfg.mode == "aircrack") {
      networking.networkmanager.unmanaged = [ cfg.name ];
      home-manager.users."${username}".home.packages = [ scan ];
    })
  ]
)
