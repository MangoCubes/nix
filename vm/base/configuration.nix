{ inputs, secrets, ... }:
{
  imports = [
    secrets.vm.base
    "${inputs.unstablePkg}/nixos/modules/virtualisation/qemu-vm.nix"
    ./networking.nix
    ./users.nix
    ./virtualisation.nix
  ];
}
