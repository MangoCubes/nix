{ username, ... }:
{
  home-manager.users."${username}" =
    {
      inputs,
      lib,
      pkgs,
      unfreeUnstable,
      unstable,
      ...
    }:
    {
      imports = [
        ../packages/home/windows.nix
        ../packages/home/ghidra.nix
        ../packages/home/obs.nix
      ];
      custom.microsoftTeams.enable = true;
      programs.ghostty.package =
        lib.mkForce
          inputs.ghosttyPkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.ghostty;
      home.packages = [
        pkgs.iw
        unfreeUnstable.osu-lazer-bin
      ]
      ++ (with unstable; [
        ungoogled-chromium
        libpcap
        pwntools
        jadx
        mitmproxy
      ]);
    };
}
