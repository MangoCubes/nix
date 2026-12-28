{
  config,
  dev-vm,
  lib,
  username,
  ...
}:
let
  share =
    directory:
    let
      source = "${config.users.users."${username}".home}/${directory}";
    in
    {
      inherit source;
      writable = true;
      target = source;
      cache = "never";
    };
in
{
  virtualisation.sharedDirectories = lib.mkForce (
    builtins.listToAttrs (
      lib.imap0 (index: value: {
        name = "project${toString index}";
        inherit value;
      }) (map share dev-vm.shared)
    )
    // {
      nix-store = {
        source = builtins.storeDir;
        target = "/nix/.ro-store";
        cache = "always";
      };
    }
  );
}
