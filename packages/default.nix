{
  sources ? import ../.tack,
  pkgs ? import sources.nixpkgs { },
}:
let
  inherit (pkgs) lib;
  inherit (lib) callPackageWith;

  callPackage = callPackageWith (pkgs // { inherit lib localPackages sources; });

  localPackages = {
    rnk-helper = callPackage ./rnk-helper/package.nix { };
  };
in
localPackages
