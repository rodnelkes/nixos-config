{ pkgs, lib, ... }:
let
  inherit (pkgs) dix;
  inherit (lib) getExe;
in
{
  system.activationScripts.diff.text =
    # bash
    ''
      ${getExe dix} diff --color=always /run/current-system "$systemConfig"
    '';
}
