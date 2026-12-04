{
  sources,
  callPackage,
  stdenv,
  zig_0_15,
  ...
}:
let
  inherit (stdenv) mkDerivation;

  zig = zig_0_15;
in
mkDerivation (finalAttrs: {
  pname = "padctl";
  version = "0.1.28";

  src = sources.padctl.outPath;

  deps = callPackage ./_build.zig.zon.nix {
    inherit zig;
  };

  nativeBuildInputs = [
    zig
  ];

  zigBuildFlags = [
    "--system"
    "${finalAttrs.deps}"
    "-Doptimize=ReleaseFast"
  ];

  postInstall = ''
    cp -R ./devices $out/bin
  '';

  meta.mainProgram = "padctl";
})
