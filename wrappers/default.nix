{
  sources ? import ../bupkes/npins,
  pkgs ? import sources.nixpkgs { },
}:

let
  lladios = import sources.lladios;
  adios-wrappers = import sources.adios-wrappers { adios = lladios; };
  inherit (lladios.lib) inject importModules;

  root.modules = inject [
    adios-wrappers
    (importModules { directory = ./.; })
    {
      sources.options = {
        catppuccin-nushell.default = sources.catppuccin-nushell;
        catppuccin-fzf.default = sources.catppuccin-fzf;
        jj-diffconflicts.default = sources.jj-diffconflicts;
        kdl-rs.default = sources.kdl-rs;
        noctalia.default = sources.noctalia;
      };

      nixpkgs.options = {
        pkgs.default = pkgs;
      };
    }
  ];

  tree = lladios.eval root;
in
tree.modules
