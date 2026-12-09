{
  bupkes,
  lib,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  programs.localsend = {
    enable = true;
    package = bupkes.wrappers.localsend.result;
  };

  persist.user.directories = mkIf bupkes.host.features.impermanence [
    ".local/share/org.localsend.localsend_app"
  ];
}
