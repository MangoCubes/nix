{
  config,
  dev-vm,
  lib,
  username,
  ...
}:
let
  share =
    writable:
    map (directory: rec {
      inherit writable;
      source = "${config.users.users."${username}".home}/${directory}";
      target = source;
      cache = "never";
    });
in
{
  virtualisation.sharedDirectories = lib.mkForce (
    builtins.listToAttrs (
      lib.imap0 (index: value: {
        name = "project${toString index}";
        inherit value;
      }) (share false dev-vm.readOnly ++ share true dev-vm.readWrite)
    )
  );
}
