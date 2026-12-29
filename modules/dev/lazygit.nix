{
  flake.homeModules.lazygit = {
    programs.lazygit = {
      enable = true;
      settings = {
        quitOnTopLevelReturn = true;
        git = {
          overrideGpg = true;
          diffRenderers = [
            { type = "rawGit"; }
          ];
        };
        gui = {
          separateStagedAndUnstagedFiles = false;
          theme.selectedLineBgColor = [
            "bold"
            "underline"
          ];
        };
      };
    };
  };
}
