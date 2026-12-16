{
  lib,
  bupkes,
  config,
  ...
}:
let
  inherit (lib) foldl getExe recursiveUpdate;
  inherit (bupkes.lib) mkSecret;

  git = bupkes.wrappers.git {
    settings = {
      user = {
        name = bupkes.user.fullName;
        email = bupkes.user.email;
        signingKey = config.age.secrets.github.path;
      };

      gpg."ssh".allowedSignersFile = config.age.secrets.allowed-signers.path;
    };
  };

  jujutsu = bupkes.wrappers.jujutsu {
    inherit git;

    settings = {
      user = {
        name = bupkes.user.fullName;
        email = bupkes.user.email;
      };

      signing = {
        key = config.age.secrets.github.path;
        backends.ssh.allowed-signers = config.age.secrets.allowed-signers.path;
      };

      git.executable-path = getExe git;
    };
  };
in
{
  age.secrets = foldl recursiveUpdate { } [
    (mkSecret "github" "0400" bupkes.user.username)
    (mkSecret "allowed-signers" "0400" bupkes.user.username)
  ];

  environment.systemPackages = [
    git
    jujutsu
  ];
}
