{
  pkgs,
  lib,
  bupkes,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
  };

  persist.user.directories = mkIf bupkes.host.features.impermanence [
    {
      directory = ".gnupg";
      mode = "0700";
    }
  ];
}
