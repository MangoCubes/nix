{
  config,
  lib,
  username,
  utils,
  pkgs,
  ...
}:
let
  promisc = pkgs.writeShellApplication {
    name = "promisc";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.gnugrep
    ];
    text = ''
      iface=${lib.escapeShellArg cfg.name}
      if ip -o link show dev "$iface" | grep -q PROMISC; then
        state=off
      else
        state=on
      fi
      sudo ip link set dev "$iface" promisc "$state"
      echo "$iface: Promisc now set to $state"
    '';
  };
  cfg = config.custom.networking.secondary;
  dev = "sys-subsystem-net-devices-${utils.escapeSystemdPath cfg.name}.device";
in
{
  config = lib.mkIf cfg.promisc {

    home-manager.users."${username}".home.packages = [ promisc ];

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
  };
}
