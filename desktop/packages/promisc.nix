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
  setup = ''
    restore() {
      airmon-ng stop $iface
    }

    trap restore EXIT

    airmon-ng check kill
    airmon-ng start $iface
  '';
  scan = pkgs.writeShellApplication {
    name = "aircrack-scan";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.iw
      pkgs.aircrack-ng
    ];
    text = ''
      iface=${lib.escapeShellArg cfg.name}
      ${setup}
      airodump-ng ''${1:+-c "$1"} -w handshake "$iface"
    '';
  };
  deauth = pkgs.writeShellApplication {
    name = "deauth";
    runtimeInputs = [
      pkgs.aircrack-ng
      pkgs.gnugrep
    ];
    text = ''
      iface=${lib.escapeShellArg cfg.name}
      bssid=$1
      ${setup}
      ch=$(tshark -i "$iface" -c 1 -a duration:10 -f "type mgt subtype beacon and wlan addr3 $bssid" -T fields -e wlan.ds.current_channel 2>/dev/null)
      [ -n "$ch" ] || { echo "Failed to find the channel."; return 1; }
      iw dev "$iface" set channel "$ch"
      aireplay-ng --deauth 1 -a "$bssid" "$iface"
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
      home-manager.users."${username}".home.packages = [
        scan
        deauth
        pkgs.aircrack-ng
      ];
    })
  ]
)
