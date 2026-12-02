{ config, lib, ... }: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "dev-vm" = lib.hm.dag.entryBefore [ "*" ] {
        HostName = "localhost";
        Port = 2222;
        ProxyJump = "server-home";
        ForwardAgent = false;
        StrictHostKeyChecking = false;
        UserKnownHostsFile = "/dev/null";
      };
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
