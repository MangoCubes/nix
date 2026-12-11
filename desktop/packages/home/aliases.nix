{
  config,
  osConfig,
  ...
}:
let
  aliases =
    let
      cmds = osConfig.custom.fn.forHosts (
        hostname: _:
        let
          # These servers are VPS, they should pull stuff from cache themselves
          onlineServers = builtins.elem hostname [
            "server-main"
            "server-network"
          ];
        in
        {
          "rebuild-${hostname}" =
            "NIX_SSHOPTS=-A nixos-rebuild --flake ${config.custom.bookmarks.NixConfig.path}#${hostname} --target-host main@${hostname} --sudo --diff ${
              if onlineServers then "--use-substitutes" else ""
            } switch";
        }
      );
    in
    {
      # Bunch of commands I seem to use a lot
      listen = "nc -lk $@";
      nixiso = "nix build ${config.custom.bookmarks.NixConfig.path}#iso.$1";
    }
    // cmds;
in
{
  custom.shell.aliases = aliases;
}
