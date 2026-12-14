_:

{
  options = {
    sourceFiles.mutators = [
      "/catppuccin"
      "/starship"
      "/nushell"
      "/direnv"
      "/rnk-helper"
    ];
  };

  mutations = {
    "/nushell".sourceFiles = [ ./config.nu ];
  };
}
