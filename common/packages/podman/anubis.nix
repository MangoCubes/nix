target: c:
let
  # Random number, hopefully no services use this
  anubisPort = 57261;
  host = if c.vpn == null then target else "127.0.0.1";
  port = (builtins.head c.domain).port;
in
{
  name = "anubis-${target}";
  image = "ghcr.io/techarohq/anubis:latest";
  vpn = c.vpn;
  network = c.network;
  dependsOn = [ target ];
  mounts = [
    {
      inside = "/data/cfg/botPolicy.json";
      outside = "${./anubis/botPolicy.json}";
      create = false;
    }
  ];
  domain = map (d: d // { port = anubisPort; }) c.domain;
  environment = {
    BIND = ":${toString anubisPort}";
    DIFFICULTY = "4";
    SERVE_ROBOTS_TXT = "true";
    TARGET = "http://${host}:${toString port}";
    POLICY_FNAME = "/data/cfg/botPolicy.json";
    OG_PASSTHROUGH = "true";
    OG_EXPIRY_TIME = "24h";
  };
}
