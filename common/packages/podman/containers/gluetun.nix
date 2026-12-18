vpn: config:
let
  name = "gluetun-${vpn}";
in
{
  inherit name;
  image = "qmcgaw/gluetun:latest";
  dependsOn = null;
  addCapabilities = [
    "NET_ADMIN"
    "NET_RAW"
  ];
  devices = [ "/dev/net/tun:/dev/net/tun" ];
  environmentFile = [ config.sops.secrets."${name}".path ];
}
