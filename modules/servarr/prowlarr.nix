{
  lib,
  bupkes,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  services = {
    prowlarr = {
      enable = true;
      openFirewall = true;

      settings.server.urlbase = "/prowlarr";
    };

    nginx.virtualHosts."rod.nelk.es".locations."/prowlarr/".proxyPass =
      "http://192.168.99.2:9696/prowlarr/";
  };

  systemd.services.prowlarr = {
    bindsTo = [ "netns-vpn.service" ];
    after = [ "netns-vpn.service" ];

    serviceConfig.NetworkNamespacePath = "/var/run/netns/vpn";
  };

  persist.system.directories = mkIf bupkes.host.features.impermanence [
    {
      directory = "/var/lib/private/prowlarr";
      configureParent = true;
      parent.mode = "0700";
    }
  ];
}
