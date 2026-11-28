{
  flake.homeModules.lazygit = {
    programs.lazygit = {
      enable = true;
      settings = {
        quitOnTopLevelReturn = true;
        git.overrideGpg = true;
        gui.theme.selectedLineBgColor = [
          "bold"
          "underline"
        ];
      };
    };
  };
}
