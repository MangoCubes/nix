{ config, lib, ... }:
{
  imports = [ ./fn.nix ];

  # Refuses to switch or boot into a configuration that belongs to another device
  system.preSwitchChecks = {
    hostname = ''
      current=$(< /proc/sys/kernel/hostname)
      if [ "$current" != ${lib.escapeShellArg config.networking.hostName} ]; then
        echo "This configuration is for ${config.networking.hostName}!"
        exit 1
      fi
    '';
    disks = lib.concatMapStrings (fs: ''
      if [ ! -e ${lib.escapeShellArg fs.device} ]; then
        echo "${fs.device} (${fs.mountPoint}) is missing! OS may not boot after this."
        exit 1
      fi
    '') (config.custom.fn.disks config.fileSystems);
  };
  nix = {
    # Removes that nix channel thing, which is not useful in flake setup
    channel.enable = false;
    settings = {
      trusted-users = [ "@wheel" ];
      # This is necessary to enable flakes
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 10d";
    };
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };
  };
}
