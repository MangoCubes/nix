{
  inputs,
  username,
  ...
}:
{
  users.users.${username} = {
    isNormalUser = true;
    openssh.authorizedKeys.keys = import "${inputs.secrets}/common/authorised-keys.nix";
  };
}
