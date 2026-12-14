{
  lib,
  bupkes,
  ...
}:
let
  inherit (lib) getExe;
  inherit (bupkes.host) configDirectory hostname;
  inherit (bupkes.packages) rnk-helper;
  inherit (bupkes.user) username;
in
{
  environment = {
    systemPackages = [ rnk-helper ];

    variables = {
      RNKH_PROJECT_DIR = configDirectory;
      RNKH_HOSTNAME = hostname;
    };
  };

  security.sudo.extraRules = [
    {
      users = [ username ];
      commands = [
        {
          command = getExe rnk-helper;
          options = [
            "NOPASSWD"
            "SETENV"
          ];
        }
      ];
    }
  ];
}
