{ bupkes, ... }:
let
  inherit (bupkes.packages) npins;
in
{
  environment.systemPackages = [ npins ];
}
