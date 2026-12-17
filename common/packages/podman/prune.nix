isPodmanUsed:
{ pkgs, lib, ... }:
lib.mkIf isPodmanUsed {
  systemd.user.timers.podman-prune = {
    Unit.Description = "Prune unused Podman data";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
  systemd.user.services.podman-prune = {
    Unit.Description = "Prune unused Podman data";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.podman}/bin/podman system prune -a";
    };
  };
}
