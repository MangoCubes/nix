{
  imports = [
    ./virtualisation.nix
  ];

  programs.tmux.enable = true;

  system.stateVersion = "25.11";
}
