{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  packages = with pkgs; [
    deploy-rs
  ];

  git-hooks.hooks = {
    statix.enable = true;
    nixfmt.enable = true;
  };
}
