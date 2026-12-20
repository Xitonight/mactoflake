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
      settingsPath = "${flakeDir}/modules/dev/antigravity/source/settings.json";
      inherit (config.lib.file) mkOutOfStoreSymlink;
    in
    {
      home.packages = [
        antigravity.google-antigravity-cli
      ]
      ++ lib.optionals (osConfig != null) [
        antigravity.google-antigravity
      ];

      home.file.".gemini/antigravity-cli/settings.json".source = mkOutOfStoreSymlink settingsPath;
    };
}
