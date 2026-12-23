{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    template-nix = {
      url = "github:Malix-Labs/Template-Nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    lint-url-literals = "warn";
    log-lines = 50;
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      template-nix,
      ...
    }:
    let
      mkOciHost =
        system:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./nix/oci-base.nix ];
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ template-nix.flakeModules.default ];

      flake = {
        nixosModules.oci-base = ./nix/oci-base.nix;

        nixosConfigurations = {
          oci-x86_64 = mkOciHost "x86_64-linux";
          oci-aarch64 = mkOciHost "aarch64-linux";
        };
      };

      perSystem =
        { lib, system, ... }:
        {
          packages = lib.optionalAttrs (system == "x86_64-linux" || system == "aarch64-linux") {
            oci-image =
              (mkOciHost system).config.system.build.OCIImage;
          };
        };
    };
}
