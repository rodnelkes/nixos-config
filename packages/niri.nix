{
  sources,
  niri,
  ...
}:

niri.overrideAttrs (
  _finalAttrs: _prevAttrs: {
    src = sources.niri;

    cargoHash = "sha256-al1roOd4uqpldF7vlPK9BO2KUZ7xvMpq1VMsr88cM0k=";
  }
)
