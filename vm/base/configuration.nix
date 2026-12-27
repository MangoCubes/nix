{ inputs, secrets, ... }:
{
  imports = [
    secrets.vm.base
    "${inputs.unstablePkg}/nixos/modules/virtualisation/qemu-vm.nix"
    ./fonts.nix
    ./networking.nix
    ./shares.nix
    ./users.nix
    ./virtualisation.nix
  ];
}
