{ inputs, lib, ... }: {
  options.custom.fn = lib.mkOption {
    type = lib.types.attrsOf lib.types.raw;
    default = { };
    description = "Functions shared across the config";
  };

  config.custom.fn = {
    disks =
      fileSystems:
      let
        all = builtins.attrValues fileSystems;
        onDisk = builtins.filter (fs: fs.device != null && builtins.substring 0 5 fs.device == "/dev/") all;
      in
      builtins.filter (
        fs: (!builtins.elem "nofail" fs.options) && (!builtins.elem "noauto" fs.options)
      ) onDisk;
    forHosts =
      f:
      builtins.foldl' (
        acc: hostname: acc // (f hostname inputs.self.nixosConfigurations.${hostname}.config)
      ) { } (builtins.attrNames inputs.self.nixosConfigurations);
  };
}
