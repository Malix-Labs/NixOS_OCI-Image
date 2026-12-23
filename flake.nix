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
        {
          lib,
          pkgs,
          system,
          ...
        }:
        {
          templateNix.release.enable = true;

          # git-cliff generates CHANGELOG.md without blank lines before headings.
          pre-commit.settings.hooks.rumdl.excludes = [ "^CHANGELOG\\.md$" ];

          packages = lib.optionalAttrs (system == "x86_64-linux" || system == "aarch64-linux") {
            oci-image-raw = (mkOciHost system).config.image.repart.image;
            oci-image =
              pkgs.runCommand "nixos-oci-${system}.qcow2"
                {
                  nativeBuildInputs = [ pkgs.qemu-utils ];
                }
                ''
                  raw="$(find ${(mkOciHost system).config.image.repart.image} -maxdepth 1 -type f -name '*.raw' | head -n1)"
                  test -n "$raw"
                  mkdir -p "$out"
                  qemu-img convert -c -f raw -O qcow2 "$raw" "$out/nixos-oci.qcow2"
                '';
          };
        };
    };
}
