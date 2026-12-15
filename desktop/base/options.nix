{ lib, ... }:
{
  # Create a new option named `custom.networking`...
  options.custom.networking = lib.mkOption {
    # With a type of `submodule` (a set of options)
    type = lib.types.submodule {
      # Create a new option named `primary`...
      options.primary = lib.mkOption {
        # With a type of string
        type = lib.types.str;
      };
      options.secondary = lib.mkOption {
        default = null;
        type = lib.types.nullOr (
          lib.types.submodule {
            options = {
              name = lib.mkOption {
                type = lib.types.str;
              };
              mode = lib.mkOption {
                type = lib.types.enum [
                  "managed"
                  "promisc"
                  "aircrack"
                ];
                default = "managed";
              };
            };
          }
        );
      };
    };
  };
}
