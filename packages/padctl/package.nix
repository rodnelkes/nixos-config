{
  sources,
  callPackage,
  stdenv,
  zig_0_15,
  ...
}:
let
  inherit (stdenv) mkDerivation;
in
mkDerivation (finalAttrs: {
  pname = "padctl";
  version = "0.1.28";
  src = sources.padctl.outPath;

  deps = callPackage ./build.zig.zon.nix {
    zig = zig_0_15;
  };

  nativeBuildInputs = [
    zig_0_15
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
