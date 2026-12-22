{
  description = "An example flake";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs =
    { self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      perSystem =
        f:
        builtins.zipAttrsWith (_: systemOutputs: lib.mergeAttrsList systemOutputs) (
          map (
            system:
            builtins.mapAttrs (_: output: { ${system} = output; }) (f {
              inherit system;
              pkgs = nixpkgs.legacyPackages.${system};
              # per-system view of the flake's own outputs
              self' = builtins.mapAttrs (_: output: output.${system}) self;
            })
          ) systems
        );
    in
    perSystem (
      {
        system,
        self',
        pkgs,
      }:
      {
        packages = {
          example = pkgs.hello;

          default = self'.packages.example;
        };

        checks = {
          inherit (self'.packages) default;
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [
            self'.packages.default
          ];
          packages = [
            pkgs.cat
          ];
        };

        apps.example = {
          type = "app";
          program = ''${lib.getExe self'.packages.default} -g "Goodbye!"'';
        };
      }
    );
}
