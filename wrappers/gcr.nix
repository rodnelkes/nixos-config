{ promise, ... }:

{
  inputs = {
    nixpkgs.from = { parent }: parent.nixpkgs;
  };

  mutations = {
    "/nushell".sourceFiles = promise (
      { inputs }:
      let
        inherit (inputs.nixpkgs.pkgs) writeText;

        config =
          writeText "gcr-nushell-config.nu"
            # nu
            ''
              $env.SSH_AUTH_SOCK = $"($env.XDG_RUNTIME_DIR)/gcr/ssh"
            '';
      in
      [ config ]
    );
  };
}
