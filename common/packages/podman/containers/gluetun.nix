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
  entrypoint = ''
    export SERVER_COUNTRIES=$(/gluetun-entrypoint format-servers -protonvpn -format json | grep country | uniq | shuf | head -n 1 | sed -nE 's/.+"country": "(.+)".+/\1/p');
    /gluetun-entrypoint
  '';
  environmentFile = [ config.sops.secrets."${name}".path ];
}
