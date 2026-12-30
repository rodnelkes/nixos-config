{
  pkgs,
  bupkes,
  ...
}:
{
  environment = {
    systemPackages = [ pkgs.starship ];
    sessionVariables.STARSHIP_CONFIG = "${bupkes.user.homeDirectory}/.config/starship.toml";
  };

  hj.files.".config/starship.toml" = {
    source = ./starship.toml;
    type = "copy";
    permissions = "0644";
    clobber = true;
  };
}
