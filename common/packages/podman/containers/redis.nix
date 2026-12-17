name: config: {
  name = "redis-${name}";
  dependsOn = null;
  image = "docker.io/library/redis:alpine";
  mounts = [
    {
      inside = "/data";
      outside = "${config.home.homeDirectory}/.podman/redis/${name}";
    }
  ];
}
