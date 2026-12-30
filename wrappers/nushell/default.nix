_:

{
  options = {
    sourceFiles.mutators = [
      "/catppuccin"
      "/starship"
      "/nushell"
      "/gcr"
      "/direnv"
      "/rnk-helper"
      "/neovim"
    ];
  };

  mutations = {
    "/nushell".sourceFiles = [ ./config.nu ];
  };
}
