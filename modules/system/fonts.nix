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
          (pkgs.google-fonts.override { fonts = [ "Google Sans Flex" ]; })
          googlesans-code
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
              "Google Sans Code"
              "RobotoMono Nerd Font"
              "Noto Sans Mono"
            ];
            serif = [ "Noto Serif" ];
            sansSerif = [
              "Google Sans Flex"
              "Roboto"
              "Noto Sans"
            ];
            emoji = [ "Noto Color Emoji" ];
          };
        };
      };
    };
}
