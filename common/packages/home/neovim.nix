{
  config,
  lib,
  pkgs,
  unstable,
  ...
}:
let
  isDesktop = builtins.elem config.custom.device.type [
    "desktop"
    "laptop"
  ];
  nvim-debug = pkgs.writeShellScriptBin "nvim-debug" ''
    export NVIM_LOG_FILE="$PWD/neovim-debug-$(date +%Y%m%d-%H%M%S).log";
    nvim -V16"$NVIM_LOG_FILE" "$@"
  '';
  # Note to self:
  # If I am searching for a package because of an error "File `stuff.sty' not found", go to https://ctan.org/search and search for the package that contains that sty
  tex = (
    pkgs.texliveMedium.withPackages (
      ps: with ps; [
        dvisvgm
        dvipng # for preview and export as html
        wrapfig
        amsmath
        ulem
        hyperref
        capt-of
        collection-langkorean
        environ
        sttools
        breakurl
        tabularray
        ninecolors
        listings
      ]
    )
  );
in
{
  home.packages = lib.mkMerge [
    (with unstable; [
      nvim-debug
      nixd
      nixfmt
      fd
      tree-sitter
    ])
    (lib.mkIf isDesktop (
      (with unstable; [
        w3m
        lua-language-server
        pyright
        clang-tools
        libxml2
        typescript-language-server
        typescript
        nodejs
        prettier
        vscode-langservers-extracted
      ])
      ++ (with pkgs; [
        mermaid-cli
        imagemagick
        ghostscript
        # Necessary for exporting an .org document as .odt
        zip
        unzip
        tex
      ])
    ))
  ];
  programs.neovim = {
    sideloadInitLua = true;
    enable = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    withRuby = false;
    withPython3 = false;
  };
  xdg = {
    configFile."nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.custom.bookmarks.GeneralConfig.path}/Neovim";
    dataFile."nvim/undo/.keep".text = "";
    mimeApps.defaultApplications."text/plain" = "nvim.desktop";
  };
  home.sessionVariables.EDITOR = "nvim";
}
