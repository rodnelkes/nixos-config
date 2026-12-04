{
  sources,
  pkgs,
  ...
}:

((import sources.zen-browser) { inherit pkgs; }).twilight
