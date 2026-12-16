{
  pkgs,
  lib,
  bupkes,
  config,
  ...
}:
let
  inherit (pkgs) writeShellScript;
  inherit (lib) foldl getExe recursiveUpdate;
  inherit (bupkes.lib) mkSecret;
  inherit (bupkes.user) homeDirectory;

  githubPubPath = "${homeDirectory}/.ssh/github.pub";

  git = bupkes.wrappers.git {
    settings = {
      user = {
        name = bupkes.user.fullName;
        email = bupkes.user.email;
        signingKey = githubPubPath;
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
        key = githubPubPath;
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

  systemd.user.services."deploy-github-keys" = {
    description = "deploy github keys to ~/.ssh for gcr-ssh-agent";
    before = [ "gcr-ssh-agent.service" ];
    wantedBy = [ "gcr-ssh-agent.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = writeShellScript "deploy-github-keys" ''
        install -m 0600 ${config.age.secrets.github.path} ${homeDirectory}/.ssh/github
        echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILqxrMN82PCCWWmn2Z5p6qSADlE116WgC9SdzdT4cgQ6 rodnelkes@gmail.com" > ${homeDirectory}/.ssh/github.pub
        chmod 644 ${homeDirectory}/.ssh/github.pub
      '';
    };
  };
}
