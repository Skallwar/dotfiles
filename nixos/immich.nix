{ config, pkgs, lib, nixpkgs_unstable, ... }:

{
  services.immich = {
    enable = true;
    # package = nixpkgs_unstable.legacyPackages.aarch64-linux.pkgs.immich;

    host = "0.0.0.0";
    openFirewall = true;
    mediaLocation = "/data/immich";
    machine-learning.enable = false;
    # redis.enable = false;
  };


  # services.nginx.virtualHosts."immich.skallwar.fr" = {
  #   # enableACME = true;
  #   # forceSSL = true;
  #   locations."/" = {
  #     proxyPass = "http://${toString config.services.immich.host}:${toString config.services.immich.port}";
  #     proxyWebsockets = true;
  #     recommendedProxySettings = true;
  #     extraConfig = ''
  #       client_max_body_size 50000M;
  #       proxy_read_timeout   600s;
  #       proxy_send_timeout   600s;
  #       send_timeout         600s;
  #     '';
  #   };
  # };

  users.users.immich.extraGroups = [ "syncthing" ];
}
