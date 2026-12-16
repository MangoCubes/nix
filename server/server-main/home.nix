{ username, ... }:
{
  home-manager.users."${username}" =
    { ... }:
    {
      imports = [
        ../packages/home/podman/mariadb.nix
        ../packages/home/podman/navidrome.nix
        ../packages/home/podman/nextcloud.nix
        ../packages/home/podman/matrix.nix
        ../packages/home/podman/redlib.nix
        ../packages/home/podman/searxng.nix
        ../packages/home/podman/phpmyadmin.nix
        ../packages/home/podman/atuin.nix
        ../packages/home/podman/gitea.nix
        ../packages/home/podman/website.nix
        ../packages/home/podman/immich.nix
        ../packages/home/podman/calibre.nix
      ];
    };
}
