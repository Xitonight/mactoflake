{
  inputs,
  ...
}:
{
  flake.homeModules.antigravity =
    {
      config,
      flakeDir,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      antigravity = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
      sourceDir = "${flakeDir}/modules/dev/antigravity/source";
      inherit (config.lib.file) mkOutOfStoreSymlink;
    in
    {
      home.packages = [
        antigravity.google-antigravity-cli
      ]
      ++ lib.optionals (osConfig != null) [
        antigravity.google-antigravity
      ];

      home.file = {
        ".gemini/antigravity-cli/settings.json".source = mkOutOfStoreSymlink "${sourceDir}/settings.json";
        ".gemini/antigravity-cli/keybindings.json".source =
          mkOutOfStoreSymlink "${sourceDir}/keybindings.json";
        ".gemini/config/agents/committer.md".source =
          mkOutOfStoreSymlink "${sourceDir}/agents/committer.md";
      };
    };
}
