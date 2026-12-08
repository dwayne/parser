{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    elm2nix.url = "github:dwayne/elm2nix";
  };

  outputs = { self, nixpkgs, elm2nix }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          (final: prev: {
            elmPackages = prev.elmPackages.overrideScope (elmFinal: elmPrev: {
              elm = final.haskell.lib.compose.appendPatch ./nix/patches/allow-dwayne-kernel.patch elmPrev.elm;
            });
          })
        ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        name = "parser";

        packages = [
          elm2nix.packages.${system}.default
          pkgs.elmPackages.elm
          pkgs.elmPackages.elm-doc-preview
          pkgs.elmPackages.elm-format
          pkgs.elmPackages.elm-json
          pkgs.elmPackages.elm-test
        ];

        shellHook = ''
          export PROJECT_ROOT="$PWD"
          export ELM_HOME="$PROJECT_ROOT/.elm"
          export PATH="$PROJECT_ROOT/bin:$PATH"
        '';
      };
    };
}
