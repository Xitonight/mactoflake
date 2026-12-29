{
  flake.homeModules.hypridle =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    let
      isLaptop = osConfig.mactoflake.power.enable;
      lockCmd = "${lib.getExe config.programs.mactoshell.package} ipc call lockscreen lock";
    in
    {
      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = lockCmd;
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch dpms on";
            ignore_dbus_inhibit = false;
          };

          listener =
            if isLaptop then
              [
                {
                  timeout = 150;
                  on-timeout = "brightnessctl -s set 10%";
                  on-resume = "brightnessctl -r";
                }
                {
                  timeout = 300;
                  on-timeout = "loginctl lock-session";
                }
                {
                  timeout = 330;
                  on-timeout = "hyprctl dispatch dpms off";
                  on-resume = "hyprctl dispatch dpms on";
                }
                {
                  timeout = 900;
                  on-timeout = "systemctl suspend";
                }
              ]
            else
              [
                {
                  timeout = 300;
                  on-timeout = "loginctl lock-session";
                }
                {
                  timeout = 600;
                  on-timeout = "hyprctl dispatch dpms off";
                  on-resume = "hyprctl dispatch dpms on";
                }
              ];
        };
      };
    };
}
