{
  sources,
  bupkes,
  config,
  ...
}:
let
  inherit (bupkes.lib) mkSecret;
in
{
  age.secrets = mkSecret "access-tokens" "0400" bupkes.user.username;

  nix = {
    channel.enable = false;

    settings = {
      nix-path = [ "nixpkgs=${sources.nixpkgs.outPath}" ];

      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };

    extraOptions = ''
      !include ${config.age.secrets.access-tokens.path}
    '';
  };
}
