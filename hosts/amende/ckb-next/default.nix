{
  hardware.ckb-next.enable = true;

  hj.files.".config/ckb-next/ckb-next.conf" = {
    source = ./ckb-next.conf;
    type = "copy";
    permissions = "0644";
    clobber = true;
  };
}
