name: c: config:
let
  path = "${config.home.homeDirectory}/.podman/postgresql/${name}";
in
{
  name = "postgresql-${name}";
  dependsOn = null;
  image = c.postgresql.image;
  mounts = [
    {
      inside = "/var/lib/postgresql/data";
      outside = "${path}/data";
    }
    {
      inside = "/var/lib/postgresql/scripts";
      outside = "${path}/scripts";
    }
  ];
  environment = {
    POSTGRES_USER = name;
    POSTGRES_DB = "${name}-db";
  };
  daily = ''pg_dump --username="$POSTGRES_USER" "$POSTGRES_DB"'';
  environmentFile = [ c.postgresql.secretEnvPath ];
}
