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

def "main clean" [--all(-a)] {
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
    do --env {
        cd $env.RNKH_PROJECT_DIR
        sudo -u $env.SUDO_USER tack update
    }
    rebuild "boot"
}

def "main repl" [] {
    sudo -u $env.SUDO_USER nix repl -f $"($env.RNKH_PROJECT_DIR)/system.nix" --show-trace
}

def create_ssh_key [hostname: string, key_path: path] {
    sudo -u $env.SUDO_USER install -d -m 755 (dirname $key_path)

    sudo -u $env.SUDO_USER ssh-keygen -t ed25519 -a 100 -N "" -C $"root@($hostname)" -f $key_path

    sudo -u $env.SUDO_USER chmod 600 $key_path
    sudo -u $env.SUDO_USER chmod 644 $"($key_path).pub"
}

def update_keys_repository [hostname: string, extra_files: path] {
    let ssh_host_key_path = $"($extra_files)/persistent/etc/ssh/ssh_host_ed25519_key"

    create_ssh_key $hostname $ssh_host_key_path

    open --raw $"($env.RNKH_PROJECT_DIR)/bupkes/secrets/agenix-rules.nix"
    | str replace -r (['(\s*)' $hostname ' = ".*";'] | str join) (['${1}' $hostname ' = "' (open --raw $"($ssh_host_key_path).pub" | str trim --right --char "\n") '";'] | str join)
    | save -f $"($env.RNKH_PROJECT_DIR)/bupkes/secrets/agenix-rules.nix"

    do {
        cd $"($env.RNKH_PROJECT_DIR)/bupkes/secrets/"
        sudo -u $env.SUDO_USER agenix --rekey
    }
}

def "main install" [hostname: string, ip: string] {
    let extra_files = mktemp -d
    chown -R $env.SUDO_USER $extra_files

    try {
        update_keys_repository $hostname $extra_files
        rebuild "switch"

        let host_drv = sudo -u $env.SUDO_USER nom-build $"($env.RNKH_PROJECT_DIR)/system.nix" -A $"($hostname).config.system.build.diskoScript" -A $"($hostname).config.system.build.toplevel" --no-out-link | lines
        sudo -u $env.SUDO_USER nixos-anywhere --extra-files $extra_files --store-paths ...$host_drv $"root@($ip)"
    }

    rm -rf $extra_files
}

def main [] {
    rebuild "switch"
}

alias "main b" = main boot
alias "main t" = main test
alias "main c" = main clean
alias "main u" = main update
alias "main r" = main repl
alias "main i" = main install
