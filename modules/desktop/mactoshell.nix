{
  inputs,
  ...
}:
{
  flake.homeModules.mactoshell = {
    imports = [ inputs.mactoshell.homeManagerModules.default ];

    programs.mactoshell = {
      enable = true;
      systemd.enable = true;
      # roboto & material-symbols are already installed in modules/system/fonts.nix
      installFonts = false;
      osd = {
        volumeUp = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
        volumeBoostUp = "wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+";
        volumeDown = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
      };
    };
  };
}
