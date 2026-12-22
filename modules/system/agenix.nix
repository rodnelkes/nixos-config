{
  sources,
  lib,
  bupkes,
  ...
}:

let
  inherit (lib) mkIf;
  inherit (bupkes.packages) agenix;
  inherit (bupkes.host) configDirectory;

  persistentDevice = "/persistent";
in
{
  imports = [
    (import "${sources.agenix}/modules/age.nix")
  ];

  environment = {
    systemPackages = [ agenix ];
    variables.AGENIX_RULES = "${configDirectory}/bupkes/secrets/agenix-rules.nix";
  };

  age = {
    identityPaths = mkIf bupkes.host.features.impermanence [
      "${persistentDevice}/etc/ssh/ssh_host_ed25519_key"
    ];
    secretsDir = mkIf bupkes.host.features.impermanence "${persistentDevice}/run/agenix";
    secretsMountPoint = mkIf bupkes.host.features.impermanence "${persistentDevice}/run/agenix.d";
  };

  persist.system.directories = mkIf bupkes.host.features.impermanence [
    {
      directory = "/run/agenix";
      group = "keys";
      mode = "0751";
    }
    {
      directory = "/run/agenix.d";
      group = "keys";
      mode = "0751";
    }
  ];
}
