{
  name,
  image,
  dependsOn,
  network ? "proxy",
  environment ? { },
  environmentFile ? [ ],
  labels ? { },
  ports ? [ ],
  dropCapabilities ? [ ],
  addCapabilities ? [ ],
  extraPodmanArgs ? [ ],
  devices ? [ ],
  needRoot ? false,
  exec ? null,
  autoStart ? true,
  daily ? null,
  ip4 ? null,
  vpn ? null,
  domain ? null,
  postgresql ? null,
  redis ? false,
  volumes ? [ ],
  mounts ? [ ],
  entrypoint ? null,
  uid ? null,
  ...
}:
{
  lib,
  config,
  pkgs,
}:
let
  storage = import ./container/mounts.nix {
    inherit
      lib
      config
      pkgs
      name
      volumes
      mounts
      entrypoint
      uid
      ;
  };
  vpnEnabled = vpn != null;
  vpnContainer = "gluetun-${vpn}";

  # List of containers this container needs running already to get it running
  deps =
    (lib.optionals (dependsOn != null) (map (e: "podman-${e}.service") dependsOn))
    ++ [ "podman.socket" ]
    ++ (lib.optional vpnEnabled "podman-${vpnContainer}.service");
  dbDeps = map (db: "podman-${db}-${name}.service") (
    (lib.optional (postgresql != null) "postgresql") ++ (lib.optional redis "redis")
  );
  traefikLabels = import ./container/traefik-labels.nix { inherit lib name domain; };
in
{
  systemd = lib.mkIf (daily != null) (
    import ./container/backup.nix {
      inherit
        config
        pkgs
        name
        ;
      backupCmd = daily;
      mkDiskPathsScript = storage.mkDiskPathsScript;
    }
  );
  activation = storage.activation;
  container."${name}" = {
    volumes = storage.volumes;
    entrypoint = storage.entrypoint;
    inherit
      environmentFile
      image
      environment
      ports
      dropCapabilities
      addCapabilities
      devices
      exec
      autoStart
      extraPodmanArgs
      ip4
      ;
    network = if vpnEnabled then [ "container:${vpnContainer}" ] else network;
    extraConfig = {
      # Not setting this causes the container startup to be delayed by 90 seconds because the container dependencies are not satisfied
      Quadlet.DefaultDependencies = false;
      # Start dependencies first, but don't make container's restart and stops spread to other containers
      Unit = {
        After = deps ++ dbDeps;
        Wants = deps;
        Requires = dbDeps;
      };
      Service.ExecStartPre = storage.mkDiskPathsScript;
    };
    # If [`needRoot`], container is run as fakeroot (ie current user)
    user = if needRoot then 0 else null;
    labels = lib.mkMerge [
      traefikLabels
      labels
    ];
  };
}
