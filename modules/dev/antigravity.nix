{
  inputs,
  ...
}:
{
  flake.homeModules.antigravity =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      antigravity = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = [
        antigravity.google-antigravity-cli
      ]
      ++ lib.optionals (osConfig != null) [
        antigravity.google-antigravity
      ];
    };
}
