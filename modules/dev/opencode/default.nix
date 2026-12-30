{
  flake.homeModules.opencode =
    {
      config,
      pkgs,
      inputs,
      flakeDir,
      ...
    }:
    {
      programs.opencode = {
        enable = true;
        package = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
        settings = {
          model = "zai-coding-plan/glm-5.3";
          autoupdate = false;
        };

        cli = {
          leader.timeout = 2000;
          plugins = [ "./herdr-tui-session.js" ];
          keybinds = {
            leader = "ctrl+o";
            "app.exit" = "ctrl+c,<leader>q";
            "prompt.editor" = "ctrl+e";
            "session.half.page.up" = "ctrl+u";
            "session.half.page.down" = "ctrl+d";
          };
        };

        agents = ./source/agents;

        skills.herdr = "${inputs.herdr}/skills/herdr";
      };

      xdg.configFile = {
        "opencode/plugins/herdr-agent-state.js".source =
          "${inputs.herdr}/src/integration/assets/opencode/herdr-agent-state.js";
        "opencode/herdr-tui-session.js".source =
          "${inputs.herdr}/src/integration/assets/opencode/herdr-tui-session.js";
      };
    };
}
