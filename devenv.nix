{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  packages = with pkgs; [
    sops
    deploy-rs
  ];

  git-hooks.hooks = {
    statix.enable = true;
    nixfmt.enable = true;
  };
}
