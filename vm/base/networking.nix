{ username, ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      AllowUsers = [ username ];
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
}
