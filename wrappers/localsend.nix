{ types, promise, ... }:

{
  inputs = {
    mkWrapper.from = { parent }: parent.mkWrapper;
    nixpkgs.from = { parent }: parent.nixpkgs;
  };

  options = {
    package = {
      type = types.derivation;
      default = promise ({ inputs }: inputs.nixpkgs.pkgs.localsend);
      description = "The localsend package to be wrapped.";
    };
  };

  inputs.mkWrapper.options = promise (
    { options, inputs }:
    let
      inherit (inputs.nixpkgs.pkgs) zlib;
      inherit (inputs.nixpkgs.lib) makeLibraryPath;
    in
    {
      inherit (options) package;
      binaryName = "localsend_app";
      wrapperArgs = ''
        --suffix LD_LIBRARY_PATH : ${makeLibraryPath [ zlib ]}
      '';
    }
  );

  result = promise ({ results }: results.mkWrapper);
}
