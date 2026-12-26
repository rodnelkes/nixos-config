{ sources, ... }:
let
  inherit (builtins)
    readFile
    replaceStrings
    filter
    split
    ;

  theme = filter (item: item != [ ]) (
    split " " (replaceStrings [ "\n" ] [ "" ] (readFile "${sources.catppuccin-tty}/themes/mocha.txt"))
  );
in
{
  boot.kernelParams = theme;
}
