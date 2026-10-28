{
  sources,
  lib,
  bupkes,
  ...
}:

let
  inherit (builtins) concatMap;
  inherit (lib) mkAliasOptionModule mkIf readFile;

  persistentDevice = "/persistent";
in
{
  imports = [
    (import "${sources.preservation}/module.nix")
  ]
  ++
    concatMap
      (entryType: [
        (mkAliasOptionModule
          [ "persist" "system" entryType ]
          [ "preservation" "preserveAt" persistentDevice entryType ]
        )
        (mkAliasOptionModule
          [ "persist" "user" entryType ]
          [ "preservation" "preserveAt" persistentDevice "users" bupkes.user.username entryType ]
        )
      ])
      [
        "directories"
        "files"
      ];

  config = mkIf bupkes.host.features.impermanence {
    preservation = {
      enable = true;
      preserveAt.${persistentDevice}.commonMountOptions = [ "x-gvfs-hide" ];
    };

    fileSystems.${persistentDevice}.neededForBoot = true;

    boot.initrd.systemd = {
      services.btrfs-wipe = {
        description = "Wipes BTRFS root subvolume";

        after = [ "systemd-cryptsetup@crypted.service" ];
        before = [ "sysroot.mount" ];
        wantedBy = [ "initrd.target" ];

        unitConfig.DefaultDependencies = "no";
        serviceConfig.Type = "oneshot";

        script = readFile ./btrfs-wipe.sh;
      };

      tmpfiles.settings.preservation."/sysroot/state/etc/machine-id".f = {
        argument = "uninitialized";
      };
    };

    systemd.services.systemd-machine-id-commit = {
      unitConfig.ConditionPathIsMountPoint = [
        ""
        "${persistentDevice}/etc/machine-id"
      ];

      serviceConfig.ExecStart = [
        ""
        "systemd-machine-id-setup --commit --root ${persistentDevice}"
      ];
    };

    persist = {
      system = {
        directories = [
          "/var/log"
          {
            directory = "/var/lib/nixos";
            inInitrd = true;
          }
          "/var/lib/systemd"
        ];
        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ];
      };

      user.directories = [ "Projects" ];
    };
  };
}
