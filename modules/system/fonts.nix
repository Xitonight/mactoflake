{
  flake.homeModules.fonts =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        nerd-fonts.roboto-mono
        noto-fonts-color-emoji
      ];

      fonts.fontconfig.enable = true;
    };

  flake.nixosModules.fonts =
    { pkgs, ... }:
    {
      fonts = {
        packages = with pkgs; [
          nerd-fonts.roboto-mono
          poppins
          roboto
          noto-fonts
          noto-fonts-color-emoji
          material-symbols
          font-awesome
          monocraft
        ];

        fontconfig = {
          enable = true;
          defaultFonts = {
            monospace = [
              "RobotoMono Nerd Font"
              "Noto Sans Mono"
            ];
            serif = [ "Noto Serif" ];
            sansSerif = [
              "Roboto"
              "Noto Sans"
            ];
            emoji = [ "Noto Color Emoji" ];
          };
        };
      };
    };
}
