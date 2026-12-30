{
  flake.homeModules.xdg =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      hd = config.home.homeDirectory;
      yaziWrapper = pkgs.writeShellScript "yazi-wrapper" ''
        set -e

        multiple="$1"
        directory="$2"
        save="$3"
        path="$4"
        out="$5"

        if [ "$directory" = "1" ]; then
          exec ${lib.getExe config.programs.kitty.package} --class=file_chooser -e ${lib.getExe config.programs.yazi.package} --chooser-file="$out" --cwd-file="$out" "$path"
        else
          exec ${lib.getExe config.programs.kitty.package} --class=file_chooser -e ${lib.getExe config.programs.yazi.package} --chooser-file="$out" "$path"
        fi
      '';
    in
    {
      xdg = {
        configFile."xdg-desktop-portal-termfilechooser/config".text = ''
          [filechooser]
          cmd=${yaziWrapper}
          default_dir=$HOME
          open_mode=suggested
          save_mode=last
        '';

        userDirs = {
          enable = true;
          setSessionVariables = true;
          createDirectories = true;
          download = "${hd}/dl";
          pictures = "${hd}/pics";
          documents = "${hd}/docs";
          projects = "${hd}/projects";
          videos = "${hd}/videos";
          publicShare = "${hd}";
          templates = "${hd}";
          music = "${hd}";
          desktop = "${hd}";
        };

        desktopEntries.yazi = {
          name = "Yazi";
          genericName = "File Manager";
          comment = "Browse a directory in a floating kitty window";
          exec = "kitty --class kitty-yazi yazi %f";
          terminal = false;
          categories = [
            "System"
            "FileTools"
            "FileManager"
          ];
          mimeType = [ "inode/directory" ];
          startupNotify = false;
        };

        mimeApps = {
          enable = true;
          defaultApplications."inode/directory" = [ "yazi.desktop" ];
        };
      };
    };
}
