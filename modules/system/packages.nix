{
  flake.nixosModules.packages =
    { pkgs, inputs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # --- CLI ---
        fd
        ripgrep
        killall
        fastfetch
        tmuxinator
        rsync
        wl-clipboard
        unzip
        zip
        wtype
        wget
        usbutils
        inetutils
        secretspec
        bitwarden-cli
        tldr
        jq
        inputs.deploy-rs.packages.${pkgs.stdenv.hostPlatform.system}.default

        # --- Editor ---
        neovim
        gcc
        tree-sitter
        rustc
        cargo

        # --- Desktop / Hyprland ---
        hyprpolkitagent
        udiskie
        hyprshot
        hyprpicker
        grim
        slurp
        playerctl
        brightnessctl
        wiremix

        # --- Theming ---
        matugen
        awww
        pywal

        # --- Notifications ---
        swaynotificationcenter
        libnotify

        # --- Desktop apps ---
        bitwarden-desktop
        obsidian
        telegram-desktop
        cava
        obs-studio
        scrcpy
        vial
        qbittorrent
        picard
      ];
    };
}
