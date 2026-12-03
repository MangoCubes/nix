fileSystems:
let
  all = builtins.attrValues fileSystems;
  onDisk = builtins.filter (fs: fs.device != null && builtins.substring 0 5 fs.device == "/dev/") all;
in
builtins.filter (
  fs: (!builtins.elem "nofail" fs.options) && (!builtins.elem "noauto" fs.options)
) onDisk
