{
  pkgs,
  config,
  osConfig,
  ...
}:
let
  mountDir = "${config.custom.bookmarks.Secrets.path}";
  encDir = "${config.custom.bookmarks.Passwords.path}/Secrets";
  unlockkeys = pkgs.writeShellScriptBin "unlockkeys" ''
    mkdir -p ${mountDir};
    ${
      osConfig.custom.fn.notify {
        title = "GocryptFS";
        body = "$(${pkgs.gocryptfs}/bin/gocryptfs -extpass '${pkgs.libsecret}/bin/secret-tool lookup Use GocryptFS_Secret_Encryption_Key' ${encDir} ${mountDir})";
        shell = true;
      }
    };
  '';
in
{
  home.packages = [
    unlockkeys
    pkgs.gocryptfs
  ];
}
