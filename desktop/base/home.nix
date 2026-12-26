{ username, ... }:
{
  home-manager.users."${username}" =
    {
      pkgs,
      unstable,
      secrets,
      config,
      lib,
      ...
    }:
    {
      custom.rclone.sftp = [
        "server-home"
        "server-main"
        "server-network"
        "work"
        "main"
      ];
      home.activation.dirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p ${config.custom.bookmarks.Temp.path}
        mkdir -p ${config.custom.bookmarks.Downloads.path}
      '';
      imports = [
        ./home-options.nix

        ../packages/home/dictionary.nix
        ../packages/home/ghostty.nix
        ../packages/home/firefox.nix
        ../packages/home/xdg.nix
        ../packages/home/rofi.nix
        ../packages/home/aliases.nix
        ../packages/home/polkit.nix
        ../packages/home/git.nix
        ../packages/home/accounts.nix
        ../packages/home/awww.nix
        ../packages/home/niri.nix
        ../packages/home/swaync.nix
        ../packages/home/ags.nix
        ../packages/home/dragevac.nix
        ../packages/home/qagenda.nix
        ../packages/home/korean.nix
        ../packages/home/mitm-proxy.nix
        ../packages/home/wlr-which-key.nix
        ../packages/home/nextcloud.nix
        ../packages/home/periodic.nix
        ../packages/home/packet.nix
        ../packages/home/keepassxc.nix
        ../packages/home/gocryptfs.nix
        ../packages/home/ampterm.nix
        ../packages/home/ssh.nix
        ../packages/home/matrix.nix
        ../packages/home/rust.nix
      ];
      xdg = {
        # Some programs create entries in ~/.config/autostart/, and it doesn't get deleted when the program is removed
        autostart = {
          enable = true;
          readOnly = true;
        };
        # Same for ~/.local/share/applications
        dataFile = {
          "applications/mimeapps.list".enable = lib.mkForce false;
          "applications".source = pkgs.linkFarm "applications" {
            "mimeapps.list" = config.xdg.configFile."mimeapps.list".source;
          };
        };
        configFile."configMedia" = {
          source = "${secrets.res}/media";
          recursive = true;
        };
      };
      home.packages = lib.mkMerge [
        (with unstable; [
          wl-clipboard
          adwaita-icon-theme
          vlc
          sshpass
          sops
          pulseaudio
          signal-desktop
          tokei
          sqlitebrowser
        ])
        (with pkgs; [
          jq
          dconf
          tor-browser
          python3
        ])
        (lib.mkIf config.custom.microsoftTeams.enable [
          unstable.teams-for-linux
        ])
      ];
    };
}
