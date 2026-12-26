{
  lib,
  writers,
  expect,
  nix-output-monitor,
  nixos-anywhere,
  nixos-rebuild-ng,
  tack,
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
        nixos-anywhere
        nixos-rebuild-ng
        nix-output-monitor
        tack
      ]}"
    ];
  }
  (readFile ./script.nu)
