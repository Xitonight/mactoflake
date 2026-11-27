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
        # TODO: drop override once upstream fixes their nix packaging:
        # nix/hashes.json is chronically stale (deps merge before the hash bot
        # re-pins; upstream #59882); to recompute after moving the input pin:
        # build once, read the got: hash from the mismatch error, paste it here
        package = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.opencode.override {
          node_modules =
            inputs.opencode.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.callPackage
              "${inputs.opencode}/nix/node_modules.nix"
              {
                rev = inputs.opencode.shortRev or "dirty";
                hash = "sha256-1XC9ohZg6TT/e4j3j0SYBThXuaCwGrAO3tWb1n50Nx4=";
              };
        };
        settings = {
          model = "zai-coding-plan/glm-5.3";
          autoupdate = false;
        };

        tui = {
          leader_timeout = 2000;
          plugin = [ "./herdr-tui-session.js" ];
          keybinds = {
            leader = "ctrl+o";
            app_exit = "ctrl+c,<leader>q";
            editor_open = "ctrl+e";
            messages_half_page_up = "ctrl+u";
            messages_half_page_down = "ctrl+d";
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
