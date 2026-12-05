{
  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/*.tar.gz";
    rust-overlay = {
      url = "https://flakehub.com/f/oxalica/rust-overlay/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    rust-overlay,
    ...
  }: let
    allSystems = [
      "aarch64-linux"
      "x86_64-linux"
    ];

    forEachSystem = f:
      nixpkgs.lib.genAttrs allSystems (system:
        f {
          inherit system;
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              rust-overlay.overlays.default
            ];
          };
        });
  in {
    devShells = forEachSystem ({
      pkgs,
      system,
    }: let
      toolchain = pkgs.rust-bin.stable.latest.default.override {
        extensions = [
          "rust-src"
          "rust-analyzer"
        ];
      };
    in {
      default = pkgs.mkShell {
        # Tools that run at build time (cargo, build scripts' helpers).
        nativeBuildInputs = [
          toolchain
          pkgs.pkg-config
        ];

        # Libraries that -sys crates link against; pkg-config's setup hook
        # puts their .pc files on PKG_CONFIG_PATH.
        buildInputs = with pkgs; [
          SDL2
        ];

        # Lets rust-analyzer find the std sources for this exact toolchain.
        RUST_SRC_PATH = "${toolchain}/lib/rustlib/src/rust/library";
      };
    });
  };
}
