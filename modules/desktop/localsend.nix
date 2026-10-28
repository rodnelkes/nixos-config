{ bupkes, ... }:

{
  programs.localsend = {
    enable = true;
    package = bupkes.wrappers.localsend.result;
  };
}
