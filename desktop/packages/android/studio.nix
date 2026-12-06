{
  config,
  lib,
  username,
  unfreeUnstable,
  ...
}:
let
  cfg = config.custom.android;
  sdk = ((import ./sdk.nix) unfreeUnstable);
  home = sdk.home;
  platformVersion = sdk.platformVersion;
  buildToolsVersion = sdk.buildToolsVersion;
in
{
  config = lib.mkIf cfg.androidStudio {
    custom.android.enable = true;

    users.users."${username}".extraGroups = [ "kvm" ];

    home-manager.users."${username}" =
      { pkgs, unfreeUnstable, ... }:
      let
        jdk = pkgs.jdk21;
        gradle = pkgs.gradle_8;
        kotlin-lsp = unfreeUnstable.callPackage ./kotlin-lsp.nix { };
      in
      {
        home.packages =
          (with pkgs; [
            jdt-language-server
            lemminx
            groovy-language-server
            ktlint
          ])
          ++ [
            sdk.sdk
            jdk
            gradle
            kotlin-lsp
          ];
        home.sessionVariables = {
          ANDROID_HOME = home;
          ANDROID_SDK_ROOT = home;
          ANDROID_NDK_ROOT = "${home}/ndk-bundle";
          ANDROID_AVD_HOME = "$HOME/.android/avd";
          JAVA_HOME = jdk.home;
          KOTLIN_LSP_DIR = "${kotlin-lsp}/share/kotlin-lsp";
          GRADLE_HOME = "${gradle}/libexec/gradle";
          GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${home}/build-tools/${buildToolsVersion}/aapt2";
          NEOVIM_JAVA_DEBUG_JAR = "${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server/com.microsoft.java.debug.plugin-*.jar";
          NEOVIM_ANDROID_LIBRARIES = "${home}/platforms/android-${platformVersion}";
          NEOVIM_ANDROID_SOURCES = "${home}/sources/android-${platformVersion}";
        };
      };
  };
}
