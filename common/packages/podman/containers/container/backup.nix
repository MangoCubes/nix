{
  pkgs,
  name,
  daily,
  mkDiskPathsScript,
}:
let
  service = "podman-${name}-daily";
  cmd = pkgs.writeShellScriptBin "${name}-cmd" daily;
in
{
  timers."${service}" = {
    Install.WantedBy = [ "timers.target" ];
    Timer = {
      OnBootSec = "6h";
      OnUnitActiveSec = "6h";
      Unit = "${service}.service";
    };
    Unit.Description = "Timer for ${service}.service";
  };
  services."${service}" = {
    Unit.Description = "Backup preparation command for ${name}";
    Service = {
      Type = "oneshot";
      ExecStartPre = mkDiskPathsScript;
      ExecStart = "${cmd}/bin/${name}-cmd";
    };
  };
}
