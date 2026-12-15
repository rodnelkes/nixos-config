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
    def rebuild [
        type: string,
        --project-dir: path,
        --hostname: string
    ] {
        let rnkh_project_dir = $project_dir | default $env.RNKH_PROJECT_DIR?
        let rnkh_hostname = $hostname | default $env.RNKH_HOSTNAME?

        sudo unbuffer nixos-rebuild $type -f $rnkh_project_dir -A $rnkh_hostname --log-format internal-json --show-trace o+e>| nom --json
    }

    def "main boot" [
        --project-dir: path,
        --hostname: string
    ] {
        rebuild "boot" --project-dir $project_dir --hostname $hostname
    }

    def "main clean" [] {
        sudo -u $env.SUDO_USER nix-collect-garbage -d
        sudo nix-collect-garbage -d
    }

    def "main update" [
        --project-dir: path,
        --hostname: string
    ] {
        let rnkh_project_dir = $project_dir | default $env.RNKH_PROJECT_DIR?

        # Unique to my config
        sudo -u $env.SUDO_USER npins -d $"($rnkh_project_dir)/bupkes/npins" update
        rebuild "boot" --project-dir $project_dir --hostname $hostname
    }

    def "main repl" [
        --project-dir: path
    ] {
        let rnkh_project_dir = $project_dir | default $env.RNKH_PROJECT_DIR?

        # Unique to my config
        sudo -u $env.SUDO_USER nix repl -f $"($rnkh_project_dir)/system.nix" --show-trace
    }

    def main [
        --project-dir: path,
        --hostname: string
    ] {
        rebuild "switch" --project-dir $project_dir --hostname $hostname
    }

    alias "main b" = main boot
    alias "main c" = main clean
    alias "main u" = main update
    alias "main r" = main repl
  ''
