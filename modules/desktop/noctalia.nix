{
  sources,
  pkgs,
  lib,
  bupkes,
  config,
  ...
}:
let
  inherit (builtins) readFile split;
  inherit (pkgs.writers) writeTOML;
  inherit (lib)
    last
    genAttrs'
    nameValuePair
    mkForce
    mkIf
    recursiveUpdate
    ;
  inherit (bupkes.lib) mkSecret;
  inherit (bupkes.wrappers.noctalia.options) wallpapers facePath;

  noctalia = import sources.noctalia { inherit pkgs; };

  getWallpaperName = filePath: last (split "/" (toString filePath));
  wallpaperSources = genAttrs' wallpapers (
    wallpaper:
    nameValuePair "Pictures/Wallpapers/${getWallpaperName wallpaper}" { source = toString wallpaper; }
  );

  noctaliaConfig = fromTOML (readFile bupkes.wrappers.noctalia.options.configFile);
  newNoctaliaConfigFile = writeTOML "settings.toml" (
    recursiveUpdate noctaliaConfig { storage.key_file = config.age.secrets.noctalia-storage-key.path; }
  );
in
{
  imports = [ noctalia.nixosModule ];

  age.secrets = mkSecret "noctalia-storage-key" "0600" bupkes.user.username;

  environment.systemPackages = [ pkgs.xwayland-satellite ];

  qt.enable = true;

  systemd.user.services.noctalia.serviceConfig.Type = mkForce "simple";

  programs = {
    noctalia = {
      enable = true;
      package = bupkes.wrappers.noctalia { configFile = newNoctaliaConfigFile; };

      systemd.enable = true;
      recommendedServices.enable = false;
    };

    niri.settings = {
      window-rule =
        # kdl
        ''
          window-rule {
              geometry-corner-radius 20
              clip-to-geometry true
          }

          window-rule {
            match app-id="dev.noctalia.Noctalia"
            open-floating true
            default-column-width { fixed 1080; }
            default-window-height { fixed 920; }
          }
        '';
      layer-rule =
        # kdl
        ''
          layer-rule {
            match namespace="^noctalia-backdrop"
            place-within-backdrop true
          }
        '';
      debug =
        # kdl
        ''
          debug {
            honor-xdg-activation-with-invalid-serial
          }
        '';
      include.noctalia-launcher-keybind =
        # kdl
        ''
          binds {
            Mod hotkey-overlay-title="Spawn the noctalia launcher" {
                release { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
            }
          }
        '';
    };
  };

  hj.files = wallpaperSources // {
    ".face".source = facePath;
  };

  persist.user.directories = mkIf bupkes.host.features.impermanence [
    ".cache/noctalia"
    ".local/state/noctalia"
  ];
}
