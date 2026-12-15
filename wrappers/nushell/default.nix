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
    ];
  };

  mutations = {
    "/nushell".sourceFiles = [ ./config.nu ];
  };
}
