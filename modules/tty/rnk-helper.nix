{
  bupkes,
  ...
}:
let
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
          command = "/run/current-system/sw/bin/rnkh";
          options = [
            "NOPASSWD"
            "SETENV"
          ];
        }
      ];
    }
  ];
}
