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
  options.custom.android = {
    enable = lib.mkEnableOption "Enable Android tools and scrcpy";
    androidStudio = lib.mkEnableOption "Android Studio";
    heimdall = lib.mkEnableOption "Heimdall GUI and udev rules";
  };

  config = lib.mkIf cfg.enable {
    home-manager.users."${username}" =
      { pkgs, unfreeUnstable, ... }:
      let
        androidSdk =
          (unfreeUnstable.androidenv.composeAndroidPackages {
            platformVersions = [ "36" ];
            includeEmulator = true;
            includeSystemImages = true;
            systemImageTypes = [ "default" ];
            abiVersions = [ "x86_64" ];
          }).androidsdk;
        androidHome = "${androidSdk}/libexec/android-sdk";
      in
      {
        home.packages = lib.mkMerge [
          [
            pkgs.android-tools
            pkgs.scrcpy
          ]
          (lib.mkIf cfg.androidStudio [ (unfreeUnstable.android-studio.withSdk androidSdk) ])
          (lib.mkIf cfg.heimdall [ pkgs.heimdall-gui ])
        ];
        home.sessionVariables = lib.mkIf cfg.androidStudio {
          ANDROID_HOME = androidHome;
          ANDROID_SDK_ROOT = androidHome;
          ANDROID_AVD_HOME = "$HOME/.android/avd";
        };
      };

    services.udev.extraRules = lib.mkIf cfg.heimdall ''
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="6601", MODE="0666"
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="685d", MODE="0666"
      SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", ATTR{idProduct}=="68c3", MODE="0666"
    '';
  };
}
