{
  pkgs,
  lib,
  config,
  osConfig,
  inputs,
  ...
}:
let
  extension = name: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${name}/latest.xpi";
    installation_mode = "force_installed";
  };
  extensionsBase = {
    # "*".installation_mode = "blocked"; # blocks all addons except the ones specified below
    # The ID of each plugin can be found in about:support when you install them
    # The install_url seems to be https://addons.mozilla.org/firefox/downloads/latest/<NAME>/latest.xpi,
    # where the <NAME> part is https://addons.mozilla.org/en-US/firefox/addon/<NAME> in the addon URL

    # Redirect websites
    "7esoorv3@alefvanoon.anonaddy.me" = extension "libredirect";
    # Disable cookie overlay
    "idcac-pub@guus.ninja" = extension "istilldontcareaboutcookies";
    # uBlock Origin
    "uBlock0@raymondhill.net" = extension "ublock-origin";
    # KeepassXC
    "keepassxc-browser@keepassxc.org" = extension "keepassxc-browser";
    # Vimium
    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = extension "vimium-ff";
    # TubeArchivist
    "{08f0f80f-2b26-4809-9267-287a5bdda2da}" = extension "tubearchivist-companion";
    # "@testpilot-containers" = {
    #   install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
    #   installation_mode = "force_installed";
    # };
  }
  // (
    if config.custom.device.presentation then
      {
        "{8d656ba5-0532-4eec-8c8f-766020caef13}" = extension "nyan-cat-animated";
      }
    else
      {
        # MIKU THEME
        "{746ecd4b-0121-453a-862d-e378c0254733}" = extension "sleeping-hatsune-miku-animate2";
      }
  );
in
let
  network = extensionsBase // {
    # Simplelogin
    "addon@simplelogin" = extension "simplelogin";
    # NoScript
    "{73a6fe31-595d-460b-a920-fcc0f8843232}" = extension "noscript";
    # Bypass right click and select protection
    "{9350bc42-47fb-4598-ae0f-825e3dd9ceba}" = extension "absolute-enable-right-click";
  };
in
let
  profiles = (import ./firefox/profiles.nix) {
    hostname = osConfig.networking.hostName;
    inherit lib;
  };
  policy = plugins: {
    DisableTelemetry = true;
    DisableFirefoxStudies = true;
    EnableTrackingProtection = {
      Value = true;
      Locked = true;
      Cryptomining = true;
      Fingerprinting = true;
    };
    DisablePocket = true;
    DisableFirefoxAccounts = true;
    DisableAccounts = false;
    # DisableFirefoxScreenshots = true;
    OverrideFirstRunPage = "";
    OverridePostUpdatePage = "";
    DontCheckDefaultBrowser = true;
    DisplayBookmarksToolbar = "always"; # alternatives: "always" or "newtab"
    DisplayMenuBar = "default-off"; # alternatives: "always", "never" or "default-on"
    SearchBar = "unified"; # alternative: "separate"
    ExtensionSettings = plugins;
    "3rdparty".Extensions."keepassxc-browser@keepassxc.org".settings = {
      passkeys = true;
      redirectAllowance = 1;
      usePasswordGeneratorIcons = true;
      autoReconnect = true;
      saveDomainOnly = true;
    };
    "3rdparty".Extensions."uBlock0@raymondhill.net".userSettings = [
      [
        "cloudStorageEnabled"
        "true"
      ]
    ];
    DisableSetDesktopBackground = true;
  };
  searches = (import ./firefox/search.nix);
in
let
  genProfile =
    {
      name,
      id,
      engines ? [ ],
      resetOnClose ? false,
      vpn ? false,
      ...
    }:
    {
      "${name}" = lib.mkMerge [
        {
          inherit id;
          isDefault = name == "Sandbox";
          name = "${name}";
          settings = (
            (import ./firefox/base.nix) {
              inherit
                lib
                resetOnClose
                vpn
                config
                ;
            }
          );
        }
        (lib.mkIf ((builtins.length engines) != 0) {
          search = {
            engines = (lib.mkMerge (map (k: { "${k}" = searches."${k}"; }) engines));
            force = true;
          };
        })
      ];
    };
  profilebrowser = pkgs.writeShellScriptBin "profilebrowser" ''floorp -P "$@"'';
  browser = pkgs.writeShellScriptBin "browser" ''floorp -P Sandbox "$@"'';
in
{
  imports = [
    ./firefox/options.nix
    ./firefox/permissions.nix
    ./firefox/vpn.nix
  ];
  home.packages = [
    profilebrowser
    browser
  ];
  programs.floorp = {
    enable = true;
    package = inputs.floorp.packages.${pkgs.stdenv.hostPlatform.system}.default;
    policies = (policy network);
    profiles = (lib.mkMerge (map genProfile profiles));
  };
  custom.browser."Sandbox".trustedUrls = [ "https://cloud.skew.ch" ];
  xdg = {
    desktopEntries.firefox-temp = {
      name = "Temporary Firefox";
      genericName = "Temporary Browser";
      exec = "${browser}/bin/browser %u";
      terminal = false;
      mimeType = [
        "application/pdf"
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
    };
    mimeApps.defaultApplications =
      let
        ftXdg = "firefox-temp.desktop";
      in
      {
        "application/pdf" = ftXdg;
        "text/html" = ftXdg;
        "x-scheme-handler/http" = ftXdg;
        "x-scheme-handler/https" = ftXdg;
      };
  };
}
