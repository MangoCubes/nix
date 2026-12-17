{
  username,
  config,
  ...
}:
let
  isPodmanUsed = config.home-manager.users."${username}".services.podman.containers != { };
in
{
  config = {
    # When using home-manager podman, this option must be enabled
    virtualisation.podman.enable = isPodmanUsed;

    home-manager.users."${username}" =
      {
        pkgs,
        config,
        lib,
        secrets,
        ...
      }:
      let
        # Name of VPNs to use
        vpns = builtins.catAttrs "vpn" (builtins.attrValues config.custom.podman.containers);
        vpnKeys = lib.unique (lib.remove null vpns);
        containers = import ./podman/containers.nix vpnKeys { inherit lib config pkgs; };
        mergeAll = key: lib.mkMerge (builtins.catAttrs key containers);
        vpnSecrets = name: {
          "gluetun-${name}" = secrets.common.packages.home.gluetun { inherit name; };
        };
      in
      {
        imports = [
          ./podman/options.nix
          (import ./podman/prune.nix isPodmanUsed)
          (import ./podman/shell.nix isPodmanUsed)
        ];
        config = lib.mkMerge [
          {
            custom.podman = {
              dnsProvider = "10.10.0.53";
              subnet = "10.10.0.0/24";
            };
            services.podman.containers = mergeAll "container";
          }
          (lib.mkIf isPodmanUsed {
            sops.secrets = lib.mkMerge (map vpnSecrets vpnKeys);
            services.podman = {
              autoUpdate.enable = true;
              enable = true;
              settings = {
                containers.network.rootless_port_forwarder = "pasta";
                storage = {
                  storage.driver = "overlay";
                  storage.options.overlay.mount_program = "${pkgs.fuse-overlayfs}/bin/fuse-overlayfs";
                };
              };
            };
            home.activation = mergeAll "activation";
            systemd.user = mergeAll "systemd";
          })
        ];
      };
  };
}
