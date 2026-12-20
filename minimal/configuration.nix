{
  imports = [
    ./nix.nix
    ./fn.nix
    ./security.nix
  ];
  zramSwap = {
    enable = true;
    priority = 200;
  };
}
