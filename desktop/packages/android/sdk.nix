unfreeUnstable:
let
  platformVersion = "36";
  buildToolsVersion = "36.0.0";
  packages = unfreeUnstable.androidenv.composeAndroidPackages {
    platformVersions = [ platformVersion ];
    buildToolsVersions = [ buildToolsVersion ];
    includeSources = true;
    includeEmulator = true;
    includeSystemImages = true;
    systemImageTypes = [ "default" ];
    abiVersions = [ "x86_64" ];
    includeNDK = true;
    includeCmake = true;
  };
  sdk = packages.androidsdk;
in
{
  inherit platformVersion buildToolsVersion sdk;
  platform-tools = packages.platform-tools;
  home = "${sdk}/libexec/android-sdk";
}
