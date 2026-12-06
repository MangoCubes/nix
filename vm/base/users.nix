{
  inputs,
  username,
  ...
}:
{
  users.users.${username} = {
    isNormalUser = true;
    linger = true;
    openssh.authorizedKeys.keys = import "${inputs.secrets}/common/authorised-keys.nix";
  };
}
