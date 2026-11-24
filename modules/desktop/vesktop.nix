{
  flake.homeModules.vesktop = {
    programs.vesktop = {
      enable = true;
      mutableSettings = true;
      settings = {
        appBadge = false;
        arRPC = true;
        checkUpdates = false;
        customTitleBar = false;
        disableMinSize = true;
        minimizeToTray = false;
        tray = false;
        splashTheming = true;
        staticTitle = true;
        hardwareAcceleration = true;
        discordBranch = "stable";
      };
      vencord = {
        mutableSettings = true;
        settings = {
          autoUpdate = true;
          autoUpdateNotification = false;
          notifyAboutUpdates = false;
          plugins = {
            FakeNitro = {
              enabled = true;
            };
          };
        };
      };
    };

    home.sessionVariables = {
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };
  };
}
