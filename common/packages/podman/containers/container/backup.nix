{
  config,
  pkgs,
  name,
  backupCmd,
  mkDiskPathsScript,
}:
let
  service = "podman-${name}-daily";
  out = "${config.custom.bookmarks.Podman.path}/shared/backups/${name}.sql";
  cmd = pkgs.writeShellScript "${name}-cmd" ''
    ${pkgs.podman}/bin/podman exec ${name} sh -c ${pkgs.lib.escapeShellArg backupCmd} > "${out}.tmp" && mv "${out}.tmp" "${out}"
  '';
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
      ExecStart = "${cmd}";
    };
  };
}
