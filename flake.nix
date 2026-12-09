{
  description = "Rust devShell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      rust-overlay,
      ...
    }:
    let
      eachSupportedSystem = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    {
      packages = eachSupportedSystem (
        system:
        let
          overlays = [ (import rust-overlay) ];

          pkgs = import nixpkgs {
            inherit system overlays;
          };
        in
        {
          default = pkgs.rustPlatform.buildRustPackage {
            pname = "melba";
            version = "0.1.0";
            src = pkgs.lib.cleanSource ./.;
            cargoLock.lockFile = ./Cargo.lock;

            buildInputs = [
              pkgs.openssl
            ];

            nativeBuildInputs = [
              pkgs.pkg-config
            ];
          };
        }
      );

      devShells = eachSupportedSystem (
        system:
        let
          overlays = [ (import rust-overlay) ];

          pkgs = import nixpkgs {
            inherit system overlays;
          };
        in
        {
          default =
            with pkgs;
            mkShell {
              buildInputs = [
                openssl
                pkg-config

                postgresql # Required for pg_isready

                # CI / Linting tools
                cargo-mutants
                cargo-hack
                cargo-msrv
                cargo-audit
                cargo-machete

                (rust-bin.stable.latest.default.override {
                  extensions = [
                    "cargo"
                    "clippy"
                    "rust-src"
                    "rust-analyzer"
                  ];
                })
              ];
            };
        }
      );
    };
}
