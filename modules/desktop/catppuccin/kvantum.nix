{ pkgs, ... }:
let
  theme = "catppuccin-mocha-mauve";

  catppuccin-kvantum = pkgs.catppuccin-kvantum.override {
    accent = "mauve";
    variant = "mocha";
  };
in
{
  hj.files = {
    ".config/Kvantum/${theme}".source = "${catppuccin-kvantum}/share/Kvantum/${theme}";
    ".config/Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=${theme}
    '';
  };
}
