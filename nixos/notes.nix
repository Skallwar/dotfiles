{ config, pkgs, lib, ... }:

{
  services.silverbullet = {
    enable = true;
    openFirewall = true;
    listenAddress = "0.0.0.0";
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts."silverbullet.skallwar.fr" = {
      forceSSL = true;
      enableACME = true;
      locations."/" = {
        proxyPass = "http://localhost:${toString config.services.silverbullet.listenPort}";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
