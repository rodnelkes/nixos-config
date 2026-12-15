{
  sources ? import ../bupkes/npins,
  pkgs ? import sources.nixpkgs { },
}:
let
  inherit (pkgs.lib) callPackageWith;

  callPackage = callPackageWith (pkgs // { inherit localPackages sources; });

  localPackages = {
    niri = callPackage ./niri.nix { };
    padctl = callPackage ./padctl/package.nix { };
    zen-twilight = callPackage ./zen-twilight.nix { };
  };
in
localPackages
