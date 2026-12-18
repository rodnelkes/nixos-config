{ pkgs, ... }:
let
  inherit (pkgs) npins;
in
{
  environment.systemPackages = [ npins ];
}
