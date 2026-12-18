{
  lib,
  writers,
  expect,
  nix-output-monitor,
  nixos-rebuild-ng,
  npins,
  ...
}:
let
  inherit (builtins) readFile;
  inherit (writers) writeNuBin;
  inherit (lib) makeBinPath;
in
writeNuBin "rnkh"
  {
    makeWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      "${makeBinPath [
        expect
        nixos-rebuild-ng
        nix-output-monitor
        npins
      ]}"
    ];
  }
  (readFile ./script.nu)
