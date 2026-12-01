{ unstable, ... }:
{
  home.packages = [ unstable.packet ];
  systemd.user.services.packet = {
    Unit = {
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Install.WantedBy = [ "graphical-session.target" ];
    Service = {
      ExecStart = "${unstable.packet}/bin/packet -b";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
