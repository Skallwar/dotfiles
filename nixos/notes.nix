{ config, pkgs, lib, ... }:

{
  services.silverbullet = {
    enable = true;
    openFirewall = true;
    listenAddress = "0.0.0.0";
  };

  services.trilium-server = {
    enable = true;
    port = 3001;
  };

  # Enable Docker as the OCI container backend
  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  # Ensure persistent host directories exist with the proper ownership
  systemd.tmpfiles.rules = [
    "d /mnt/toto 0750 1000 1000 -"
    "d /var/lib/ignis 0750 1000 1000 -"
    "d /var/lib/ignis/data 0750 1000 1000 -"
  ];

  # Define the Ignis container service
  virtualisation.oci-containers.containers.ignis = {
    image = "nobbe/ignis:0.9.1";
    autoStart = true;

    ports = [
      "3002:8080" # Bound to localhost; use a reverse proxy for remote access
    ];

    environment = {
      PUID = "1000";
      PGID = "1000";
    };

    volumes = [
      "/obsidian_lib:/vaults"
      "/var/lib/ignis/data:/app/data"
      "ignis-obsidian-app:/app/obsidian-app"
    ];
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
    virtualHosts."trilium.skallwar.fr" = {
      forceSSL = true;
      enableACME = true;
      locations."/" = {
        proxyPass = "http://localhost:${toString config.services.trilium-server.port}";
        proxyWebsockets = true;
      };
    };
    virtualHosts."ignis.skallwar.fr" = {
      forceSSL = true;
      enableACME = true;
      locations."/" = {
        proxyPass = "http://localhost:3002";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
