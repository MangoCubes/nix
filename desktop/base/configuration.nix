# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ secrets, pkgs, ... }:
{
  imports = [
    secrets.desktop.base
    ./environment.nix
    ./home.nix
    ./networking.nix
    ./programs.nix
    ./security.nix
    ./services.nix
    ./boot.nix
    ./sound.nix
    ../packages/kanata.nix
    ../packages/bluetooth.nix
    ../packages/fonts.nix
    ../packages/greeter.nix
    ../packages/hibernation.nix
    ../packages/laptop.nix
    ../packages/swaylock.nix
    ../packages/android.nix
    ../packages/tablet.nix
    ./options.nix
    ../packages/kdeconnect.nix
    ../packages/kde.nix
  ];
  custom.fn.notify =
    {
      title,
      body,
      flags ? "",
      shell ? false,
    }:
    let
      arg = if shell then value: ''"${value}"'' else pkgs.lib.escapeShellArg;
    in
    "${pkgs.libnotify}/bin/notify-send ${flags} -- ${arg title} ${arg body}";
  custom.kdeconnect = {
    enable = true;
    commands = {
      "Remote Lock" = "${pkgs.systemd}/bin/loginctl lock-session";
      "Power Off" = "${pkgs.systemd}/bin/systemctl poweroff";
    };
  };
  custom.hibernation.enable = true;
  custom.traefik.enable = true;
  powerManagement.enable = true;
  programs.nix-ld.enable = true;
  boot.kernelParams = [ "mem_sleep_default=s2idle" ];
  systemd.services.NetworkManager-wait-online.enable = false;
  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];
}
