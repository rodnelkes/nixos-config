{
  bupkes,
  ...
}:

{
  environment = {
    systemPackages = [ bupkes.wrappers.neovim.result ];

    variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
