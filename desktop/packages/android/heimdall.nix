{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.custom.android;
in
{
  config = lib.mkIf (cfg.enable && cfg.heimdall) {
    home-manager.users."${username}" =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.heimdall-gui ];
      };

    services.udev.extraRules = ''
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="6601", MODE="0666"
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="685d", MODE="0666"
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="68c3", MODE="0666"
    '';
  };
}
