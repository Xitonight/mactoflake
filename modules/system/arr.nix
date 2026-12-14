{
  flake.nixosModules.arr =
    {
      config,
      pkgs,
      username,
      ...
    }:
    {
      users.groups.media = { };

      users.users = {
        sonarr.uid = 274;
        radarr.uid = 275;
        qbittorrent.uid = 989;
      };

      systemd.tmpfiles.rules = [
        "d /srv/media/downloads 0775 ${username} media -"
        "d /srv/media/downloads/qbittorrent 0775 qbittorrent media -"
      ];

      systemd.services.qbittorrent = {
        preStart = ''
          ${pkgs.procps}/bin/pgrep -x qbittorrent-nox || ${pkgs.coreutils}/bin/rm -f ${config.services.qbittorrent.profileDir}/qBittorrent/config/lockfile
        '';
        serviceConfig = {
          Restart = "always";
          RestartSec = 5;
        };
      };

      services = {
        sonarr = {
          enable = true;
          group = "media";
        };

        radarr = {
          enable = true;
          group = "media";
        };

        prowlarr.enable = true;

        flaresolverr.enable = true;

        qbittorrent = {
          enable = true;
          group = "media";
          webuiPort = 8081;
          torrentingPort = 6881;
          extraArgs = [ "--confirm-legal-notice" ];
          serverConfig = {
            BitTorrent.Session = {
              DefaultSavePath = "/srv/media/downloads/qbittorrent";
              GlobalUPSpeedLimit = 2500;
            };
            Preferences.WebUI = {
              Username = username;
              Password_PBKDF2 = "@ByteArray(8Eae0BwgsyPyd4LE6CVqRQ==:oV8tT5EooDyQpWV6CiXADu8Vc+3HZEIJimQP8yeX4298QDJIcpXn92Ehiqy31PA11O0hmtPkrM41SnVV/XYgIA==)";
            };
          };
        };
      };
    };
}
