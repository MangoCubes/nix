{
  programs.tmux.enable = true;
  system.stateVersion = "25.11";
  virtualisation.qemu.options = [
    "-device virtio-balloon-pci,free-page-reporting=on"
  ];
}
