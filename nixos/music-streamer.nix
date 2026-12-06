{ config, pkgs, lib, ... }:

{
  services.minidlna = {
    enable = false;
    openFirewall = true;
    settings = {
      media_dir = [
        "/data/minidlna"
      ];
      wide_links = "yes";
      friendly_name = "nixpi-dlna";
      inotify = "yes";
      notify_interval = 10;
      album_art_names = "Cover.jpg/cover.jpg/AlbumArtSmall.jpg/albumartsmall.jpg";
      log_level = "info";
      # Boost pour grosses bibliothèques :
      strict_dlna = "no";             # plus permissif avec les fichiers
      # inotify_queue_size = "8192";    # augmente la taille de la queue inotify
      # max_connections = "100";        # nombre max de connexions simultanées
      root_container = ".";           # utile pour certains clients UPnP
      presentation_url = "/";         # URL de la page web DLNA
    };
  };

  services.samba = {
    enable = true;
    securityType = "user";
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "nixpi-samba";
        "netbios name" = "nixpi";
        "security" = "user";
        #"use sendfile" = "yes";
        #"max protocol" = "smb2";
        # note: localhost is the ipv6 localhost ::1
        "hosts allow" = "192.168.1. 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
        "guest account" = "pi";
        "log level" = "3";
        # "map to guest" = "bad user";
      };
      "minidlna" = {
        "path" = "/data/minidlna";
        "browseable" = "yes";
        "writable" = "yes";
        "read only" = "no";
        "guest ok" = "yes";
        "create mask" = "0644";
        "directory mask" = "0755";
        # "force user" = "pi";
        # "force group" = "pi";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    discovery = true;
    openFirewall = true;
  };

  services.jellyfin = {
    enable = false;
    openFirewall = true;
    user = "pi";
  };

  services.music-assistant = {
    enable = true;
    openFirewall = true;
    # package = pkgs.unstable.music-assistant;
    providers = [
      "sendspin"
      "dlna"
      "chromecast"
      "hass"
      "hass_players"
    ];
  };

  # networking.firewall.enable = true;
  networking.firewall.allowPing = true;
}
