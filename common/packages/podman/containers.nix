vpnKeys:
{
  lib,
  config,
  pkgs,
}:
let
  containers = config.custom.podman.containers;
  mkContainer = c: (import ./containers/container.nix c) { inherit lib config pkgs; };
  mkConfigs =
    condition: genContainer:
    lib.mapAttrsToList (name: c: mkContainer (genContainer name c)) (
      lib.filterAttrs (_: condition) containers
    );

  containerConfigs = lib.mapAttrsToList (name: c: mkContainer (c // { inherit name; })) containers;
  anubisConfigs = mkConfigs (c: c.anubis) (import ./containers/anubis.nix);
  vpnConfigs = map (vpn: mkContainer (import ./containers/gluetun.nix vpn config)) vpnKeys;
  postgresqlConfigs = mkConfigs (c: c.postgresql != null) (
    name: c: (import ./containers/postgresql.nix name c config)
  );
  redisConfigs = mkConfigs (c: c.redis) (name: _: import ./containers/redis.nix name config);
in
# All container configs in a form of list
containerConfigs ++ anubisConfigs ++ vpnConfigs ++ postgresqlConfigs ++ redisConfigs
