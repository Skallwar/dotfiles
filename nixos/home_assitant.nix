{ config, pkgs, lib, ... }:

{
  services.home-assistant = {
    enable = true;
    config.recorder.db_url = "postgresql://@/hass";
    extraComponents = [
      "isal"
      # Components required to complete the onboarding
      "system_log"
      "systemmonitor"
      "syncthing"
      "meteo_france"
      "ffmpeg"
      "androidtv"
      "androidtv_remote"
      "freebox"
      "upnp"
      "mqtt"
      "roborock"
      "cast"
      "backup"
      "cpuspeed"
      "music_assistant"
      "yamaha"
    ];
    customComponents = [
      (pkgs.buildHomeAssistantComponent rec {
        owner = "joeShuff";
        domain = "vikunja";
        version = "0.12";

        src = pkgs.fetchFromGitHub {
          inherit owner;
          repo = "vikunja-homeassistant";
          rev = version;
          hash = "sha256-GLHSP6YRu7O5pKDhmQ3V18UJJD9oOwITY4eG/yhrowg=";
        };

        propagatedBuildInputs = [
          (pkgs.python314.pkgs.buildPythonPackage rec {
            pname = "pyvikunja";
            version = "0.22";
            format = "pyproject";

            src = pkgs.fetchPypi {
              inherit pname version;
              hash = "sha256-Yn7EBQkM0y+4bkoiqJLL8ov/DOvmbdTIrW1oLLBmWio=";
            };

            propagatedBuildInputs = with pkgs.python314Packages; [
              setuptools
              httpx
            ];

            meta = with lib; {
              description = "A python library for interfacing with a Vikunja instance";
              homepage = "https://github.com/joeShuff/pyvikunja";
              changelog = "https://github.com/joeShuff/pyvikunja/releases/tag/${version}";
              maintainers = with maintainers; [ joeShuff ];
              license = licenses.gpl3;
            };
          })
        ];

        meta = with lib; {
          description = "Vikunja Home Assistant Integration";
          homepage = "https://github.com/joeShuff/vikunja-homeassistant";
          changelog = "https://github.com/joeShuff/vikunja-homeassistant/releases/tag/${version}";
          maintainers = with maintainers; [ joeShuff ];
          license = licenses.gpl3;
        };
      })
      (pkgs.buildHomeAssistantComponent rec {
        owner = "hekmon";
        domain = "rtetempo";
        version = "v1.3.2";

        src = pkgs.fetchFromGitHub {
          inherit owner;
          repo = "rtetempo";
          rev = version;
          hash = "sha256-MLZeX6WNUSgVEv8zapAkkBKY5R1l5ykCcWTleYF0H5o=";
        };

        propagatedBuildInputs = [ pkgs.python314Packages.requests-oauthlib ];

        meta = with lib; {
          description = "RTE Tempo";
          homepage = "https://github.com/hekmon/rtetempo";
          changelog = "https://github.com/hekmon/rtetempo/releases/tag/${version}";
          maintainers = with maintainers; [ k900 ];
          license = licenses.mit;
        };
      })
      (pkgs.buildHomeAssistantComponent rec {
        owner = "mvdwetering";
        domain = "yamaha_ynca";
        version = "v9.7.0";

        src = pkgs.fetchFromGitHub {
          inherit owner;
          repo = "yamaha_ynca";
          rev = version;
          hash = "sha256-yql9TIRJtiLq3EkB77dEIxEnY+Chiid/UbwRwm5eC9M=";
        };

        propagatedBuildInputs = [ pkgs.python314Packages.requests-oauthlib
          (pkgs.python314.pkgs.buildPythonPackage rec {
            pname = "ynca";
            version = "6.2.1";
            format = "pyproject";

            src = pkgs.fetchPypi {
              inherit pname version;
              hash = "sha256-i1TuyfqmSq4mV9uGBnNJwVISbW22rnovg6zoIlnVR5E=";
            };

            propagatedBuildInputs = with pkgs.python314Packages; [ setuptools pyserial ];

            meta = with lib; {
              description = "Package to control Yamaha receivers that support the YNCA protocol.";
              homepage = "https://github.com/mvdwetering/ynca";
              changelog = "https://github.com/mvdwetering/ynca/releases/tag/${version}";
              maintainers = with maintainers; [ skallwar ];
              license = licenses.mit;
            };
          })
        ];

        meta = with lib; {
          description = "Home Assistant to support Yamaha AV receivers with the YNCA protocol";
          homepage = "https://github.com/mvdwetering/yamaha_ynca";
          changelog = "https://github.com/mvdwetering/yamaha_ynca/releases/tag/${version}";
          maintainers = with maintainers; [ skallwar ];
          license = licenses.asl20;
        };
      })
    ];
    customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
      mushroom
      universal-remote-card
    ];
    extraPackages = python3Packages: with python3Packages; [
      gtts
      psycopg2
    ];
    config = {
      # Includes dependencies for a basic setup
      # https://www.home-assistant.io/integrations/default_config/
      default_config = {};
      "automation ui" = "!include automations.yaml";
      # "scene ui" = "!include scenes.yaml";
      # "script ui" = "!include scripts.yaml";
    };
    configDir = "/data/hass";
  };

  # virtualisation.oci-containers = {
  #   backend = "podman";
  #   containers.homeassistant = {
  #     volumes = [ "home-assistant:/config" ];
  #     environment.TZ = "Europe/Paris";
  #     image = "docker.io/library/zigbee2mqtt/zigbee2mqtt-aarch64:1.33.2-1"; # Warning: if the tag does not change, the image will not be updated
  #     extraOptions = [ 
  #       "--network=host" 
  #       # "--device=/dev/ttyACM0:/dev/ttyACM0"  # Example, change this to match your own hardware
  #     ];
  #   };
  # };

  services.mosquitto = {
    enable = true;
    listeners = [{
      users.zigbee2mqtt = {
        acl = [ "readwrite #" ];
        passwordFile = config.sops.secrets."mosquitto/users/zigbee2mqtt/password".path;
      };
    }];
  };

  services.zigbee2mqtt = {
    enable = true;
    dataDir = "/data/zigbee2mqtt/data";
    settings = {
      homeassistant.enabled = config.services.home-assistant.enable;
      serial = {
        port = "/dev/serial/by-id/usb-1a86_USB_Serial-if00-port0";
	      adapter = "zstack";
        # disable_led = false;
      };
      advanced = {
        transmit_power = 20;
      };
      mqtt = {
        server = "mqtt://localhost:1883";
        user = "zigbee2mqtt";
        password = "!secret.yaml password";
      };
      frontend = {
        port = 8842;
        host = "0.0.0.0";
      };
    };
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    ensureDatabases = [ "hass" ];
    ensureUsers = [{
      name = "hass";
      ensureDBOwnership = true;
    }];
  };

  services.postgresqlBackup = {
    enable = true;
    location = "/data/postgresql/backup";
    compression = "zstd";
    compressionLevel = 19;
    databases = [ "hass" ];
  };

  # services.nginx = {
  #   enable = true;
  #   recommendedGzipSettings = true;
  #   recommendedOptimisation = true;
  #   virtualHosts."hass.skallwar.fr" = {
  #     # forceSSL = true;
  #     # enableACME = true;
  #     locations."/" = {
  #       proxyPass = "http://localhost:8123";
  #       proxyWebsockets = true;
  #     };
  #   };
  #
  #   virtualHosts."zigbeemqtt.skallwar.fr" = {
  #     forceSSL = true;
  #     # enableACME = true;
  #     locations."/" = {
  #       proxyPass = "http://localhost:8842";
  #       proxyWebsockets = true;
  #     };
  #   };
  # };

  networking.firewall.allowedTCPPorts = [
    80
    81
    443
    8080
    8123
    8842
    1883
  ];
}
