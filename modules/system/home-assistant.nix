{
  flake.nixosModules.home-assistant =
    { pkgs, ... }:
    let
      mkServiceCheck = name: uniqueId: url: {
        binary_sensor = {
          inherit name;
          unique_id = uniqueId;
          command = "${pkgs.bash}/bin/bash -c 'code=$(${pkgs.curl}/bin/curl -s -o /dev/null -w %{http_code} --max-time 3 ${url} || echo 0); [ \"$code\" -ge 200 ] && [ \"$code\" -lt 400 ] && echo ON || echo OFF'";
          payload_on = "ON";
          payload_off = "OFF";
          device_class = "connectivity";
          scan_interval = 30;
        };
      };
    in
    {
      services.home-assistant = {
        enable = true;
        package =
          (pkgs.home-assistant.override {
            extraPackages = ps: [
              ps.isal
              ps.zlib-ng
            ];
            packageOverrides = self: super: {
              # aiopyarr 23.4.0 tests fail with pytest-asyncio 0.26.0 + newer pytest
              aiopyarr = super.aiopyarr.overridePythonAttrs { doCheck = false; };
            };
          }).overrideAttrs
            (oldAttrs: {
              doInstallCheck = false;
            });
        extraComponents = [
          "default_config"
          "pi_hole"
          "met"
          "tplink"
          "tuya"
          "luci"
          "mobile_app"
          "androidtv_remote"
          "glances"
          "tailscale"
          "jellyfin"
          "sonarr"
          "radarr"
          "qbittorrent"
          "github"
          "minecraft_server"
        ];
        themes = [
          pkgs.home-assistant-themes.material-you-theme
        ];
        customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
          material-you-utilities
          mushroom
          mini-graph-card
          bubble-card
        ];
        config = {
          homeassistant = {
            name = "mactoncino";
            latitude = 41.9028;
            longitude = 12.4964;
            unit_system = "metric";
          };
          mobile_app = { };
          recorder = { };
          history = { };
          light = [
            {
              platform = "group";
              name = "Camera Alex";
              unique_id = "camera_alex_group";
              entities = [
                "light.bedroom_camera_alex_1"
                "light.bedroom_camera_alex_2"
                "light.bedroom_camera_alex_3"
                "light.bedroom_camera_alex_4"
              ];
            }
          ];
          command_line = [
            (mkServiceCheck "Service Pi-hole" "service_pi_hole" "http://127.0.0.1:3000/")
            (mkServiceCheck "Service Navidrome" "service_navidrome" "http://127.0.0.1:4533/")
            (mkServiceCheck "Service slskd" "service_slskd" "http://127.0.0.1:5030/")
            (mkServiceCheck "Service Seerr" "service_seerr" "http://127.0.0.1:5055/")
            (mkServiceCheck "Service Radarr" "service_radarr" "http://127.0.0.1:7878/")
            (mkServiceCheck "Service qBittorrent" "service_qbittorrent" "http://127.0.0.1:8081/")
            (mkServiceCheck "Service Jellyfin" "service_jellyfin" "http://127.0.0.1:8096/")
            (mkServiceCheck "Service Vaultwarden" "service_vaultwarden" "http://127.0.0.1:8222/alive")
            (mkServiceCheck "Service DroppedNeedle" "service_droppedneedle" "http://127.0.0.1:8688/")
            (mkServiceCheck "Service Sonarr" "service_sonarr" "http://127.0.0.1:8989/")
            (mkServiceCheck "Service Prowlarr" "service_prowlarr" "http://127.0.0.1:9696/")
            (mkServiceCheck "Service Paperless" "service_paperless" "http://127.0.0.1:28981/paperless/")
            (mkServiceCheck "Service Glances" "service_glances" "http://127.0.0.1:61208/api/4/status")
          ];
          lovelace.dashboards.hq-dashboard = {
            mode = "yaml";
            title = "HQ";
            icon = "mdi:view-dashboard-variant";
            show_in_sidebar = true;
            filename = "hq.yaml";
          };
          automation = "!include automations.yaml";
          scene = "!include scenes.yaml";
          script = "!include scripts.yaml";
        };
      };

      systemd.tmpfiles.rules = [
        "f /var/lib/hass/automations.yaml 0600 hass hass - []"
        "f /var/lib/hass/scenes.yaml 0600 hass hass - []"
        "f /var/lib/hass/scripts.yaml 0600 hass hass - []"
        "L+ /var/lib/hass/hq.yaml - - - - ${./home-assistant-hq.yaml}"
      ];
    };
}
