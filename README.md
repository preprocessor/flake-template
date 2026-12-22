# flake-template

A tiny Nix flake template. It sets up a `perSystem` helper so you can write your
outputs once and have them built for each system of a provided list.
Basically abstracting the system attribute out of the output path.

## Using it

```sh
nix flake init -t github:preprocessor/flake-template
```
This will create a `flake.nix` in the current directory with an example of how to use this function.

## `perSystem`

`perSystem` is a small helper defined in the template's `flake.nix`.
You give it a function, and it calls that function once per system in a `systems` list,
then merges the results so you only describe each output once

Your function receives:

- `system` — the current system string, e.g. `"x86_64-linux"`
- `pkgs` — `nixpkgs`
- `self'` — the flake's own outputs for that system, so you can reference them
  directly, e.g. `self'.packages.example` instead of `self.packages.${system}.example`.

It should return an attribute set of outputs (`packages`, `checks`,
`devShells`, `apps`, ...). `perSystem` wraps each one under the system name and
merges across systems, so `packages.example = ...` becomes
`packages.<system>.example`.

```nix
perSystem (
  { system, self', pkgs }:
  {
    packages.example = pkgs.hello;
    packages.default = self'.packages.example;
    devShells.default = pkgs.mkShell { packages = [ pkgs.cat ]; };
  }
)
```

To target a different set of systems, edit the `systems` list in the
template's `flake.nix`.
