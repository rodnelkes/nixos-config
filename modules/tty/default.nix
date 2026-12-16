{
  pkgs,
  bupkes,
  ...
}:
let
  gh = bupkes.wrappers.gh {
    hosts."github.com" = {
      users.${bupkes.user.username} = null;
      user = bupkes.user.username;
    };
  };

  wrappers = [
    # CLI
    gh
  ];
in
{
  environment.systemPackages =
    with pkgs;
    [
      # CLI
      fzf
      fastfetch
    ]
    ++ wrappers;
}
