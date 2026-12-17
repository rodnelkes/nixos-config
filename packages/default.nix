{
  sources ? import ../bupkes/npins,
  pkgs ? import sources.nixpkgs { },
}:
let
  inherit (pkgs) lib;
  inherit (lib) callPackageWith;

  callPackage = callPackageWith (pkgs // { inherit lib localPackages sources; });

  localPackages = {
    agenix = callPackage ./agenix.nix { };
    niri = callPackage ./niri.nix { };
    npins = callPackage ./npins.nix { };
    padctl = callPackage ./padctl/package.nix { };
    rnk-helper = callPackage ./rnk-helper.nix { };
    zen-twilight = callPackage ./zen-twilight.nix { };
  };
in
localPackages
