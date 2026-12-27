{ self, ... }:

{
  flake = {
    homeModules.base =
      { username, ... }:
      {
        home = {
          inherit username;
          homeDirectory = "/home/${username}";
          stateVersion = "26.05";
        };

        programs.home-manager.enable = true;
      };

    homeImports = [
      self.homeModules.base
      self.homeModules.antigravity
      self.homeModules.bat
      self.homeModules.btop
      self.homeModules.devenv
      self.homeModules.element
      self.homeModules.eza
      self.homeModules.fzf
      self.homeModules.fsh
      self.homeModules.gazelle
      self.homeModules.gh
      self.homeModules.git
      self.homeModules.gtk
      self.homeModules.hyprland
      self.homeModules.kitty
      self.homeModules.lazygit
      self.homeModules.matugen
      self.homeModules.mpv
      self.homeModules.mtp
      self.homeModules.nix
      self.homeModules.nvim
      self.homeModules.oh-my-posh
      self.homeModules.opencode
      self.homeModules.pay-respects
      self.homeModules.prismlauncher
      self.homeModules.qt
      self.homeModules.rebuild
      self.homeModules.scripts
      self.homeModules.secretspec
      self.homeModules.ssh
      self.homeModules.starship
      self.homeModules.mactoshell
      self.homeModules.tmux
      self.homeModules.herdr
      self.homeModules.vesktop
      self.homeModules.vicinae
      self.homeModules.walker
      self.homeModules.wlr-which-key
      self.homeModules.xdg
      self.homeModules.yazi
      self.homeModules.zathura
      self.homeModules.zen
      self.homeModules.zoxide
      self.homeModules.zsh
    ];

    homeImportsServer = [
      self.homeModules.base
      self.homeModules.bat
      self.homeModules.btop
      self.homeModules.eza
      self.homeModules.fzf
      self.homeModules.fsh
      self.homeModules.gh
      self.homeModules.git
      self.homeModules.lazygit
      self.homeModules.nvim
      self.homeModules.oh-my-posh
      self.homeModules.opencode
      self.homeModules.pay-respects
      self.homeModules.secretspec
      self.homeModules.ssh
      self.homeModules.tmux
      self.homeModules.herdr
      self.homeModules.yazi
      self.homeModules.zoxide
      self.homeModules.zsh
    ];
  };
}
