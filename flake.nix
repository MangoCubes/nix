{
  nixConfig = {
    # These servers hold the binaries that are built for us
    # We simply download them instead of building them ourselves
    substituters = [
      "https://nix-community.cachix.org"
      "https://cache.nixos.org/"
      "https://yazi.cachix.org"
    ];
    trusted-substituters = [ ];

    # Their public keys in case the files are swapped by attackers
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="
    ];
  };
  # Where we will get our source code
  inputs = {
    agsWidget = {
      url = "github:MangoCubes/ags-widget";
      flake = false;
    };
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    unstablePkg.url = "github:nixos/nixpkgs/nixos-unstable";
    niri-adv-rules = {
      url = "github:MangoCubes/niri-adv-rules";
      inputs.nixpkgs.follows = "unstablePkg";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    ampterm = {
      url = "github:MangoCubes/ampterm/dev";
      inputs.nixpkgs.follows = "unstablePkg";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    qagenda = {
      url = "github:MangoCubes/qagenda/dev";
      inputs.nixpkgs.follows = "unstablePkg";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    dragevac = {
      url = "github:MangoCubes/dragevac";
      inputs.nixpkgs.follows = "unstablePkg";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "unstablePkg";
    };
    ags = {
      url = "github:aylur/ags";
      inputs.nixpkgs.follows = "unstablePkg";
    };
    grub2-themes.url = "github:vinceliuice/grub2-themes";
    sops-nix.url = "github:Mic92/sops-nix";
    self.submodules = true;
    # Notice that the path starts with path:
    # This is stored in ./secrets
    secrets = {
      url = "path:./secrets";
      flake = false;
    };
    presentation = {
      url = "path:./desktop/inputs/presentation/false.nix";
      flake = false;
    };
    yazi.url = "github:sxyazi/yazi";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "unstablePkg";
    };
    steam-config-nix.url = "github:different-name/steam-config-nix";
    niri = {
      url = "git+ssh://git@git.int:2222/main/niri.git?ref=main";
      inputs.nixpkgs.follows = "unstablePkg";
    };
    niri-cursor = {
      url = "git+ssh://git@git.int:2222/main/niri-cursor?ref=glow";
      inputs.nixpkgs.follows = "unstablePkg";
    };
    imefix = {
      url = "git+ssh://git@git.int:2222/toolbox/imefix.git?ref=build";
      flake = false;
    };
  };

  # This @ sign binds inputs to the value that comes after it
  # It's basically `let inputs = { self, nixpkgs, home-manager, unstable, ... }; in`
  outputs =
    inputs@{
      self,
      # nixpkgs,
      home-manager,
      unstablePkg,
      ...
    }:
    let
      # Temp fix
      nixpkgs = unstablePkg;
      system = "x86_64-linux";
      # I build a sort of package repo from `unstablePkg`
      unstable = import unstablePkg { inherit system; };
      # Same thing, but I add additional property `config.allowUnfree = true`
      # This allows me to be explicit about pulling unfree packages without having to spam the config with `allowUnfreePredicate` stuff you get told about when you try to `nix-shell -p ...` an unfree package
      unfreeUnstable = import unstablePkg {
        inherit system;
        config = {
          allowUnfree = true;
          # What the fuck is this
          android_sdk.accept_license = true;
        };
      };
      # Similar stuff, but it uses `nixpkgs` instead of `unstablePkg`
      # Any stuff downloaded from this are from NixOS 25.05
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          (self: super: {
            xrdb = super.xorg.xrdb;
          })
        ];
      };
      insecure = import unstablePkg {
        inherit system;
        config.allowInsecurePredicate = x: true;
      };
      unfree = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          (self: super: {
            xrdb = super.xorg.xrdb;
          })
        ];
      };
      # Some personal variables
      username = "main";
      colours = (import ./common/colours.nix);
      secrets = import inputs.secrets;
    in
    # There is no real reasons to have multiple `let ... in`, but I like to add them for dividing variables into sections
    let
      sysBase =
        {
          hostname,
          extraModules,
        }:
        {
          # This particular line is equivalent to system = "x86_64-linux"
          inherit system;
          # This adds additional arguments to configuration.nix and other stuffs
          # Unstable packages can be accessed through 'unstable' and 'unfreeUnstable' argument
          specialArgs = {
            inherit
              inputs
              secrets
              unstable
              unfree
              insecure
              unfreeUnstable
              username
              ;
          };
          modules = [
            ./common/options.nix
            { networking.hostName = hostname; }
            # This includes my basic desktop environment setup
            ./common/configuration.nix
            # This includes home manager module so that I can use home manager in my config
            # Note to self: This is not a function
            (home-manager.nixosModules.home-manager)
            {
              home-manager = {
                backupFileExtension = "backup";
                sharedModules = [ secrets.homeManagerModules.sops ];
                # Anything I put in here would become available when setting home-manager options
                # home-manager.users."${username}" =
                #   {
                #     pkgs,
                #     unstable,
                #     inputs,
                #     config,
                #     lib,
                #     system,
                #     ...
                #   }:
                extraSpecialArgs = {
                  inherit
                    inputs
                    secrets
                    unfreeUnstable
                    insecure
                    unfree
                    unstable
                    colours
                    system
                    username
                    ;
                };
              };
            }
            # This allows me to use sops options within my config
            secrets.nixosModules.sops
          ]
          # ...then I add all extra modules at the end
          ++ extraModules;
        };
    in
    let
      genSystem =
        configurationRoot:
        { hostname, extraModules }:
        # And this is the value this function will return
        # I use hostname to set my device hostnames, and also specify which configuration should be loaded
        (sysBase {
          inherit hostname;
          extraModules = [
            # This includes per-machine config based on the flake name
            (configurationRoot + "/${hostname}/configuration.nix")
            (configurationRoot + "/base/configuration.nix")
            ./minimal/configuration.nix
          ]
          ++ extraModules;
        });
      genDesktopSystem =
        {
          hostname,
          extraModules ? [ ],
        }:
        (genSystem ./desktop {
          inherit hostname;
          extraModules = [ "${inputs.presentation}" ] ++ extraModules;
        });
      genServerSystem =
        {
          hostname,
          extraModules ? [ ],
        }:
        (genSystem ./server { inherit hostname extraModules; });
      genVMSystem =
        {
          hostname,
          extraModules ? [ ],
        }:
        {
          inherit system;
          specialArgs = {
            inherit
              inputs
              secrets
              unfreeUnstable
              username
              ;
          };
          modules = [
            { networking.hostName = hostname; }
            ./minimal/configuration.nix
            ./vm/${hostname}/configuration.nix
            ./vm/base/configuration.nix
          ]
          ++ extraModules;
        };
      genImage =
        { hostname }:
        (sysBase {
          inherit hostname;
          extraModules = [
            ./server/image/qcow.nix
            ./server/base/configuration.nix
            # This includes per-machine config based on the flake name
            ./server/${hostname}/configuration.nix
          ];
        });
    in
    {
      # This creates a development shell
      # With this, I can open development environment for this config folder by entering `nix develop`
      devShell.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.mkShell {
        shellHook =
          let
            initFile = pkgs.writeText ".bashrc" ''
              nvim .
            '';
          in
          ''
            bash --init-file ${initFile}; exit
          '';
      };
      # This is the definition of my device named `laptop2`
      # To load config for this device, I would type `sudo nixos-rebuild --flake path:///home/main/Sync/NixConfig#laptop2 switch` if I didn't write a script for this
      nixosConfigurations.laptop2 = nixpkgs.lib.nixosSystem (genDesktopSystem {
        hostname = "laptop2";
      });
      nixosConfigurations.main = nixpkgs.lib.nixosSystem (genDesktopSystem {
        hostname = "main";
      });
      nixosConfigurations.work = nixpkgs.lib.nixosSystem (genDesktopSystem {
        hostname = "work";
      });
      nixosConfigurations.server-main = nixpkgs.lib.nixosSystem (genServerSystem {
        hostname = "server-main";
      });
      nixosConfigurations.server-network = nixpkgs.lib.nixosSystem (genServerSystem {
        hostname = "server-network";
      });
      nixosConfigurations.server-home = nixpkgs.lib.nixosSystem (genServerSystem {
        hostname = "server-home";
        extraModules = [
          ./vm/dev/host.nix
        ];
      });
      nixosConfigurations.dev = nixpkgs.lib.nixosSystem (genVMSystem {
        hostname = "dev";
      });
      nixosConfigurations.build-qcow2 = nixpkgs.lib.nixosSystem (genImage {
        hostname = "PLACEHOLDER";
      });
      # Generate ISO file with =nix build path://$HOME/Sync/NixConfig#nixosConfigurations.installer.config.system.build.isoImage -o ~/Temp/result=
      nixosConfigurations.installer = nixpkgs.lib.nixosSystem (genServerSystem {
        extraModules = [ "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-base.nix" ];

        hostname = "server-home";
      });
      # nixiso <hostname>
      legacyPackages.${system}.iso = builtins.mapAttrs (
        _: target:
        (nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ (import ./common/iso.nix target.config) ];
        }).config.system.build.isoImage
      ) self.nixosConfigurations;
    };
}
