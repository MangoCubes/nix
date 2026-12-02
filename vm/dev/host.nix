{ secrets, ... }:
{
  imports = [ secrets.vm.host ];
  boot.kernelModules = [
    "kvm-intel"
    "kvm-amd"
  ];

}
