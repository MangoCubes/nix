isPodmanUsed:
{
  pkgs,
  config,
  lib,
  ...
}:
let
  podman-watcher = pkgs.callPackage ./shell/podman-watcher.nix { };
  # List of all container services
  services = map (name: "podman-${name}.service") (
    builtins.attrNames config.services.podman.containers
  );
  podmanStatus = pkgs.writeShellScriptBin "podman-status" ''
    ${podman-watcher}/bin/podman-watcher ${builtins.concatStringsSep " " services}
  '';
  genCmd =
    action: message:
    pkgs.writeShellScriptBin "podman-${action}" (
      lib.concatMapStringsSep "\n" (
        service: ''(echo "${message} ${service}..." && systemctl --user ${action} ${service} &); ''
      ) services
    );
in
{
  custom.shell.aliases = lib.mkIf isPodmanUsed {
    ubuntu = "podman run --rm -it ubuntu bash";
    docker = "podman $@";
    pcu = "podman compose up -d";
    pcul = "podman compose up -d && podman compose logs -f";
    pcl = "podman compose logs -f";
    pcd = "podman compose down";
    pcdv = "podman compose down -v";
    pcr = "podman compose restart";
    pcrv = "podman compose down -v && podman compose up -d";
    pcrvl = "podman compose down -v && podman compose up -d && podman compose logs -f";
  };
  home.packages = lib.mkIf isPodmanUsed (
    with pkgs;
    [
      dive # look into podman image layers
      podman-tui # status of containers in the terminal
      podman-compose # start group of containers for dev
      rootlesskit
      podmanStatus
      (genCmd "start" "Starting")
      (genCmd "stop" "Stopping")
      (genCmd "restart" "Restarting")
    ]
  );
}
