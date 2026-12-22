{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
[
  {
    key = "k";
    desc = "Keys";
    cmd =
      let
        keys = lib.escapeShellArg config.custom.bookmarks.Secrets.path;
      in
      ''
        if ${pkgs.util-linux}/bin/mountpoint -q -- ${keys}; then
          dragevac dir ${keys}
        else
          ${osConfig.custom.fn.notify {
            title = "DragEvac";
            body = "Unlock Keys first.";
          }}
        fi
      '';
  }
  {
    key = "t";
    desc = "Temp";
    cmd = "dragevac dir ${lib.escapeShellArg config.custom.bookmarks.Temp.path}";
  }
]
