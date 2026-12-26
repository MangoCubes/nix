{
  config,
  osConfig,
  lib,
  ...
}:
let
  dev-vms = osConfig.custom.fn.forHosts (
    hostname: host:
    let
      cfg = host.custom.dev-vm;
    in
    lib.optionalAttrs cfg.enable {
      ${cfg.name} = lib.hm.dag.entryBefore [ "*" ] {
        HostName = "localhost";
        Port = cfg.port;
        ProxyJump = hostname;
        ForwardAgent = false;
        StrictHostKeyChecking = false;
        UserKnownHostsFile = "/dev/null";
      };
    }
  );
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = dev-vms // {
      "*" = {
        ForwardAgent = true;
        SetEnv = {
          TERM = "xterm-256color";
        };
      };
      "git.int" = {
        User = "git";
        Port = 2222;
        IdentityFile = config.custom.keys.gitea;
        IdentitiesOnly = true;
      };
    };
  };
}
