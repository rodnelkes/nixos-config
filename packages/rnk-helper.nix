{
  lib,
  writers,
  expect,
  nix-output-monitor,
  nixos-rebuild-ng,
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
      ]}"
    ];
  }
  # nu
  ''
    def "main switch" [
        --project-dir: path,
        --hostname: string
    ] {
        let rnkh_project_dir = $project_dir | default $env.RNKH_PROJECT_DIR?
        let rnkh_hostname = $hostname | default $env.RNKH_HOSTNAME?

        sudo unbuffer nixos-rebuild switch -f $rnkh_project_dir -A $rnkh_hostname --log-format internal-json --show-trace o+e>| nom --json
    }

    def "main boot" [
        --project-dir: path,
        --hostname: string
    ] {
        let rnkh_project_dir = $project_dir | default $env.RNKH_PROJECT_DIR?
        let rnkh_hostname = $hostname | default $env.RNKH_HOSTNAME?

        sudo unbuffer nixos-rebuild boot -f $rnkh_project_dir -A $rnkh_hostname --log-format internal-json --show-trace o+e>| nom --json
    }

    def "main clean" [] {
        sudo -u $env.SUDO_USER nix-collect-garbage -d
        sudo nix-collect-garbage -d
    }

    def main [] {
        nu $env.CURRENT_FILE --help
    }
  ''
