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

        config =
          writeText "starship-nushell-config.nu"
            # nu
            ''
              alias rnkh = sudo --preserve-env=RNKH_PROJECT_DIR,RNKH_HOSTNAME /run/current-system/sw/bin/rnkh
            '';
      in
      [ config ]
    );
  };
}
