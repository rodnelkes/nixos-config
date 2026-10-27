{ types, promise, ... }:

{
  inputs = {
    mkWrapper.from = { parent }: parent.mkWrapper;
    nixpkgs.from = { parent }: parent.nixpkgs;
  };

  options = {
    package = {
      type = types.derivation;
      default = promise ({ inputs }: inputs.nixpkgs.pkgs.vesktop);
      description = "The vesktop package to be wrapped.";
    };
  };

  inputs.mkWrapper.options = promise (
    { options }:
    {
      inherit (options) package;
    }
  );

  result = promise ({ results }: results.mkWrapper);
}
