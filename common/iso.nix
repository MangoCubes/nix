target:
{
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  hostName = target.networking.hostName;
  toplevel = target.system.build.toplevel;
  mount =
    fs:
    let
      dest = lib.escapeShellArg "/mnt${fs.mountPoint}";
    in
    "mountpoint -q ${dest} || mount --mkdir -t ${fs.fsType} ${
      lib.escapeShellArgs [
        "-o"
        (lib.concatStringsSep "," fs.options)
        fs.device
      ]
    } ${dest}";
in
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];
  networking.hostName = hostName;
  isoImage.storeContents = [ toplevel ];
  nix.settings.substituters = lib.mkForce [ ];
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "mount-${hostName}" ''
      set -euo pipefail
      ${lib.concatLines (
        map mount (lib.sortOn (fs: fs.mountPoint) (import ./disks.nix target.fileSystems))
      )}
      nixos-install --root /mnt --system ${toplevel} --no-root-passwd
    '')
  ];
}
