{
  sources ? import ../bupkes/npins,
  pkgs ? import sources.nixpkgs { },
}:

let
  inherit (builtins) mapAttrs;

  lladios = import sources.lladios;
  adios-wrappers = import sources.adios-wrappers { adios = lladios; };
  inherit (lladios.lib) inject importModules;

  inheritOptions = mapAttrs (_: value: { default = value; });

  root.modules = inject [
    adios-wrappers
    (importModules { directory = ./.; })
    {
      sources.options = inheritOptions {
        inherit (sources)
          catppuccin-nushell
          catppuccin-fzf
          jj-diffconflicts
          kdl-rs
          noctalia
          ;
      };

      nixpkgs.options = inheritOptions {
        inherit pkgs;
      };
    }
  ];

  tree = lladios.eval root;
in
tree.modules
