{ secrets, ... }:
{
  imports = [
    secrets.desktop.main
    ./boot.nix
    ./home.nix
    ./security.nix
    ../packages/wireshark.nix
    ../packages/nvidia.nix
    ../packages/games.nix
    ./networking.nix
  ];
  custom = {
    android = {
      enable = true;
      # androidStudio = true;
    };
    tablet.enable = true;
    device = {
      type = "laptop";
      keyboard = "/dev/input/by-id/usb-GIGABYTE_USB-HID_Keyboard_AP0000000003-event-kbd";
      monitors = [
        {
          x = 1920;
          y = 1080;
        }
      ];
    };
  };
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandlePowerKey = "poweroff";
  };
  custom.dev-vm = {
    enable = true;
    cores = 20;
    disk = 100;
  };
}
