{
  config,
  secrets,
  ...
}:
{
  # UID: 999
  imports = [ secrets.server.packages.home.podman.other ];
  custom.podman.containers.mariadb = {
    daily = ''mariadb-dump --user=root --password="$MYSQL_ROOT_PASSWORD" --single-transaction --all-databases'';
    image = "mariadb:lts";
    backup = [ "shared/backups/mariadb" ];
    mounts = [
      {
        inside = "/var/lib/mysql";
        outside = "mariadb";
      }
      {
        inside = "/var/lib/backups";
        outside = "shared/backups/mariadb";
      }
    ];
    ports = [
      "3306:3306"
    ];
    environmentFile = [ config.sops.secrets.mariadb.path ];
  };
}
