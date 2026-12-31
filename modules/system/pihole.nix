{
  flake.nixosModules.pihole =
    { config, ... }:
    {
      services.pihole-ftl = {
        enable = true;

        lists = [
          {
            url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
            description = "HaGeZi blocklist";
          }
          {
            url = "https://raw.githubusercontent.com/easylist/easylist/master/easyprivacy/easyprivacy_thirdparty_international.txt";
            description = "Italian blocklist";
          }
        ];

        settings = {
          dns = {
            upstreams = [
              "8.8.8.8"
              "8.8.4.4"
            ];
          };
        };
      };

      services.pihole-web = {
        enable = true;
        ports = [ 3000 ];
      };

      systemd.services.pihole-ftl.serviceConfig.EnvironmentFile = config.sops.templates.pihole-env.path;

      sops = {
        secrets = {
          pihole-pwhash = {
            sopsFile = ../../secrets/pihole.yaml;
            key = "pwhash";
          };
          pihole-app-pwhash = {
            sopsFile = ../../secrets/pihole.yaml;
            key = "app_pwhash";
          };
        };
        templates.pihole-env = {
          owner = "pihole";
          restartUnits = [ "pihole-ftl.service" ];
          content = ''
            FTLCONF_webserver_api_pwhash=${config.sops.placeholder.pihole-pwhash}
            FTLCONF_webserver_api_app_pwhash=${config.sops.placeholder.pihole-app-pwhash}
          '';
        };
      };
    };
}
