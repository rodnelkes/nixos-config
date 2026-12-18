{
  lib,
  writers,
  expect,
  nix-output-monitor,
  nixos-rebuild-ng,
  npins,
  ...
}:
let
  inherit (writers) writeNuBin;
  inherit (lib) makeBinPath;
in
writeNuBin "rnkh"
  {
    makeWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      "${makeBinPath [
        expect
        nixos-rebuild-ng
        nix-output-monitor
        npins
      ]}"
    ];
  }
  # nu
  ''
    def rebuild [type: string] {
        sudo true
        sudo unbuffer nixos-rebuild $type -f $env.RNKH_PROJECT_DIR -A $env.RNKH_HOSTNAME --log-format internal-json --show-trace o+e>| nom --json
    }

    def "main boot" [] {
        rebuild "boot"
    }

    def "main test" [] {
        rebuild "test"
    }

    def "main clean" [--all (-a)] {
        sudo -u $env.SUDO_USER nix-collect-garbage -d
        sudo nix-collect-garbage -d
        rebuild "switch"

        if $all {
            sudo mkdir /mnt/btrfs
            sudo mount -o subvolid=5 /dev/mapper/crypted /mnt/btrfs

            ls /mnt/btrfs/old_roots/
            | get name
            | each { |subvolume|
                sudo btrfs subvolume delete -R $subvolume
            }

            sudo umount /mnt/btrfs
            sudo rm -rf /mnt/btrfs/
        }
    }

    def "main update" [] {
        sudo -u $env.SUDO_USER npins -d $"($env.RNKH_PROJECT_DIR)/bupkes/npins" update
        rebuild "boot"
    }

    def "main repl" [] {
        sudo -u $env.SUDO_USER nix repl -f $"($env.RNKH_PROJECT_DIR)/system.nix" --show-trace
    }

    def main [] {
        rebuild "switch"
    }

    alias "main b" = main boot
    alias "main t" = main test
    alias "main c" = main clean
    alias "main u" = main update
    alias "main r" = main repl
  ''
