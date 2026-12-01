{
  unstable,
  pkgs,
  config,
  ...
}:
let
  genCmdList =
    {
      command ? null,
      detached ? false,
      title ? null,
      workingDirectory ? null,
      ...
    }:
    (if detached then [ "n" ] else [ ])
    ++ [ "ghostty" ]
    ++ (if workingDirectory == null then [ ] else [ "--working-directory=${workingDirectory}" ])
    ++ (if title == null then [ ] else [ "--title=${title}" ])
    ++ (
      if command == null then
        [ ]
      else
        [
          "-e"
          "${command}"
        ]
    );
  genCmd =
    {
      command ? null,
      detached ? false,
      title ? null,
      workingDirectory ? null,
    }:
    builtins.concatStringsSep " " (genCmdList {
      inherit
        command
        detached
        title
        workingDirectory
        ;
    });
  t = pkgs.writeShellScriptBin "t" (genCmd { });
  tc = pkgs.writeShellScriptBin "tc" (genCmd {
    command = ''"$@"'';
  });
  detached = pkgs.writeShellScriptBin "td" (genCmd {
    command = "shell";
    detached = true;
  });
  attached = pkgs.writeShellScriptBin "ta" (genCmd {
    command = "shell";
  });
  # Terminal Detached At
  tdat = pkgs.writeShellScriptBin "tdat" (genCmd {
    command = "shell";
    detached = true;
    workingDirectory = ''"$@"'';
  });
in
{
  programs.zsh.shellAliases = {
    fastfetch = "fastfetch --logo ~/.config/configMedia/logo/nix.png --logo-type kitty-direct --logo-width 30 --logo-height 14";
  };
  home.packages = [
    detached
    attached
    tdat
    tc
    t
  ];
  imports = [ ./ghostty/options.nix ];
  custom.terminal = {
    program = "ghostty";
    inherit genCmd;
    inherit genCmdList;
  };
  programs.ghostty = {
    clearDefaultKeybinds = true;
    enableZshIntegration = true;
    enable = true;
    package = unstable.ghostty;
    settings = {
      keybind = [
        "ctrl+shift+c=copy_to_clipboard"
        "ctrl+shift+v=paste_from_clipboard"
        "ctrl+shift+equal=increase_font_size:1"
        "ctrl+shift+minus=decrease_font_size:1"
        "ctrl+shift+arrow_up=increase_font_size:1"
        "ctrl+shift+arrow_down=decrease_font_size:1"
        "ctrl+shift+0=reset_font_size"
      ];
      font-family = "FiraCode Nerd Font";
      custom-shader-animation = true;
      custom-shader = [
        "${./ghostty/trail.glsl}"
        "${./ghostty/pulse.glsl}"
      ];
      theme = "Dark Pastel";
      background-opacity = 0.625;
      background-blur = true;
      background = "#000000";
      font-size = if config.custom.device.presentation then 20 else 10;
      window-save-state = "never";
      window-inherit-working-directory = false;
      working-directory = "home";
    };
  };
}
