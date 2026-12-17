{
  lib,
  config,
  pkgs,
  name,
  volumes,
  mounts,
  entrypoint,
  uid,
}:
let
  entrypointPath = "/my/podman-start.sh";
  allMounts = [
    {
      inside = "/etc/ssl/certs/ca-certificates.crt";
      outside = "/etc/ssl/certs/ca-certificates.crt";
    }
  ]
  ++ lib.optional (entrypoint != null) {
    inside = entrypointPath;
    outside = "${start}/bin/podman-start.sh";
  }
  ++ mounts;
  diskPaths = map (m: m.outside) (builtins.filter (m: m.create or true) mounts);
  defaultPaths = map (path: "${config.home.homeDirectory}/.podman/${path}") (
    lib.optionals (volumes != [ ] || mounts != [ ]) [
      "mounts/${name}"
      "logs/${name}"
      "shared/backups"
      name
    ]
  );
  rootless = lib.optionalString (
    uid != null
  ) "PATH=/run/wrappers/bin:$PATH ${pkgs.rootlesskit}/bin/rootlesskit";
  mkDiskPaths = builtins.concatStringsSep "\n" (
    map (p: "${rootless} mkdir -p ${lib.escapeShellArg p}") (diskPaths ++ defaultPaths)
    ++ lib.optionals (uid != null) (
      map (p: "${rootless} chown ${toString uid}:${toString uid} ${lib.escapeShellArg p}") diskPaths
    )
  );
  # This creates an executable bash script if the entrypoint is given
  # Entrypoint must be a single executable
  # To circumvent this limit, we create a bash script, and mount it onto the podman volume, and then set that script as an entrypoint
  start = pkgs.writeScriptBin "podman-start.sh" ''
    #!/bin/sh
    ${entrypoint}'';
in
{
  mkDiskPathsScript = lib.mkIf (
    mkDiskPaths != ""
  ) "${pkgs.writeShellScript "podman-${name}-disk" mkDiskPaths}";
  # Automatically create paths for the container
  activation = lib.mkIf (mkDiskPaths != "") {
    "podman-${name}" = lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "writeBoundary" ] mkDiskPaths;
  };
  # Podman volumes are named after the container and the path inside it
  volumes =
    map (inside: "${name}${builtins.replaceStrings [ "/" ] [ "-" ] inside}:${inside}") volumes
    ++ map (m: "${m.outside}:${m.inside}${lib.optionalString (m.readOnly or false) ":ro"}") allMounts;
  # Set entrypoint if specified
  entrypoint = if entrypoint == null then null else entrypointPath;
}
