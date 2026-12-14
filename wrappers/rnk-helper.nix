{ promise, ... }:

{
  inputs = {
    nixpkgs.from = { parent }: parent.nixpkgs;
    self.from = { parent }: parent.self;
  };

  mutations = {
    "/nushell".sourceFiles = promise (
      { inputs }:
      let
        inherit (inputs.nixpkgs.pkgs) writeText;
        inherit (inputs.nixpkgs.lib) getExe;
        inherit (inputs.self.packages) rnk-helper;

        config =
          writeText "starship-nushell-config"
            # nu
            ''
              alias rnkh = sudo --preserve-env=RNKH_PROJECT_DIR,RNKH_HOSTNAME ${getExe rnk-helper}
            '';
      in
      [ config ]
    );
  };
}
