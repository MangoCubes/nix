{
  config,
  lib,
  pkgs,
  inputs,
  secrets,
  unfreeUnstable,
  username,
  ...
}:
let
  cfg = config.custom.dev-vm;
in
{
  imports = [ secrets.vm.host ];
  options.custom.dev-vm = {
    enable = lib.mkEnableOption "Run the development VM on this device";
    name = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = "${config.networking.hostName}-vm";
    };
    memory = lib.mkOption {
      type = lib.types.int;
      description = "The guest's RAM in GB";
    };
    readOnly = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Dirs shared with the VM (Read-only)";
    };
    readWrite = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Dirs shared with the VM";
    };
    hidden = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Full path that matches these regexes will be excluded by the VM, even if they are marked as readable";
    };
    system = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      internal = true;
      default = inputs.unstablePkg.lib.nixosSystem {
        system = pkgs.stdenv.hostPlatform.system;
        specialArgs = {
          inherit
            inputs
            secrets
            unfreeUnstable
            username
            ;
          dev-vm = cfg;
        };
        modules = [
          {
            networking.hostName = cfg.name;
            virtualisation = {
              memorySize = cfg.memory * 1024;
              forwardPorts = [
                {
                  host.address = "127.0.0.1";
                  host.port = 2222;
                  guest.port = 22;
                }
              ];
            };
            swapDevices = lib.mkVMOverride [
              {
                device = "/var/lib/swapfile";
                size = cfg.memory * 2 * 1024;
              }
            ];
          }
          ../../minimal/configuration.nix
          ./configuration.nix
          ../base/configuration.nix
        ];
      };
      description = "Guest VM config";
    };
  };
  config = lib.mkIf cfg.enable {
    boot.kernelModules = [
      "kvm-intel"
      "kvm-amd"
    ];
  };
}
