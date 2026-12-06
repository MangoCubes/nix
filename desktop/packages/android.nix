{
  config,
  lib,
  username,
  unfreeUnstable,
  ...
}:
let
  cfg = config.custom.android;
  sdk = ((import ./android/sdk.nix) unfreeUnstable);
in
{
  imports = [
    ./android/studio.nix
    ./android/heimdall.nix
  ];

  options.custom.android = {
    enable = lib.mkEnableOption "Enable Android tools and scrcpy";
    androidStudio = lib.mkEnableOption "Android development in Neovim";
    heimdall = lib.mkEnableOption "Heimdall GUI and udev rules";
  };

  config = lib.mkIf cfg.enable {
    home-manager.users."${username}" =
      { pkgs, ... }:
      {
        home.packages = [
          sdk.platform-tools
          pkgs.scrcpy
        ];
      };
  };
}
