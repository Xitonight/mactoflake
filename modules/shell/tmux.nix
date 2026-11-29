{
  flake.homeModules.tmux =
    {
      pkgs,
      lib,
      osConfig,
      limitedColors ? false,
      ...
    }:
    let
      multiplexer = if osConfig == null then "tmux" else osConfig.mactoflake.shell.multiplexer;
      fzf-zoxide-add = pkgs.writeShellApplication {
        name = "fzf-zoxide-add";
        runtimeInputs = with pkgs; [
          coreutils
          fd
          fzf
          tree
          tmux
          zoxide
        ];
        text = ''
          find_dirs() {
            fd --type d --hidden --exclude .git --exclude node_modules --exclude .cache . "$HOME"
          }

          selected_dir=$(find_dirs | fzf \
            --prompt="Add to Zoxide > " \
            --header="Select a directory to register" \
            --preview="ls -la --color=always {} 2>/dev/null || tree -C -L 1 {}" \
            --preview-window="right:50%:wrap" \
            --reverse \
            --exit-0)

          if [[ -n "$selected_dir" ]]; then
            zoxide add "$selected_dir"
            tmux display-message "Added to zoxide: $selected_dir"
          fi
        '';
      };

      c16 = if limitedColors then "colour4" else "colour16";
      c18 = if limitedColors then "colour5" else "colour18";
      c19 = if limitedColors then "default" else "colour19";
    in
    {
      home.packages = [ fzf-zoxide-add ];
      programs = lib.mkIf (multiplexer == "tmux") {
        sesh = {
          enable = true;
          icons = true;
          enableAlias = true;
          enableTmuxIntegration = false;
          settings = {
            blacklist = [ "scratch" ];
            dir_length = 2;
            default_session = {
              preview_command = "eza --all -1 --git --icons --color=always {}";
            };
          };
        };
        tmux = {
          enable = true;
          baseIndex = 1;
          keyMode = "vi";
          terminal = "xterm-256color";
          mouse = true;
          disableConfirmationPrompt = true;
          prefix = "C-Space";
          plugins = with pkgs.tmuxPlugins; [
            sensible
            vim-tmux-navigator
            {
              plugin = tmux-floax;
              extraConfig = ''
                # Floax (tmux-floax plugin)
                set -g @floax-text-color 'default'
                set -g @floax-bind '-n M-f'
              '';
            }
            {
              plugin = yank;
              extraConfig = ''
                bind -n C-y copy-mode
                bind -T copy-mode-vi v send-keys -X begin-selection
                bind -T copy-mode-vi C-v send-keys -X rectangle-toggle
                bind -T copy-mode-vi Escape send-keys -X cancel
              '';
            }
          ];

          extraConfig = ''
            # EXTRA SETTINGS

            # Extended keys for kitty
            set -s extended-keys on
            set -as terminal-features 'xterm-kitty:extkeys'

            set -g renumber-windows on
            set -g terminal-overrides ',xterm-256color:RGB' # Terminal overrides for 24-bit color
            set -g detach-on-destroy off # Don't detach other clients when destroying session

            # Popup styling
            set -g popup-style bg=default,fg=default
            set -g popup-border-style fg=colour7,bg=default
            set -g popup-border-lines rounded

            # Status bar: top, two lines, minimal right side
            set -g status-position top
            set -g status-format[1] " "
            set -g status 2
            set -g status-style bg=default,fg=brightblack
            set -g @round-separator-style-prefix fg=colour1,bg=${c19}
            set -g @round-separator-style fg=${c16},bg=${c19}
            set -g @left-text-style-prefix fg=colour8,bg=colour1
            set -g @left-text-style fg=colour8,bg=${c16}
            set-option -g status-left "#[#{?client_prefix,#{@round-separator-style-prefix},#{@round-separator-style}}]#[#{?client_prefix,#{@left-text-style-prefix},#{@left-text-style}}]󱄅 #S#[#{?client_prefix,#{@round-separator-style-prefix},#{@round-separator-style}}]#[bg=${c19}]  "
            set -g status-left-length 50
            set -g status-right "#[fg=${c18}]%H:%M  "
            set -g window-status-format "#{window_name}"
            set -g window-status-current-format "#[fg=${c16}]#{?window_zoomed_flag,*}#{window_name}"
            set -g window-status-current-style "fg=${c16}"
            set -g window-status-bell-style "fg=red,nobold"
            set -g status-justify left

            # Borders
            set -g pane-border-lines single
            set -g pane-border-style fg=colour8
            set -g pane-active-border-style fg=${c16}

            # BINDINGS

            bind r source-file ~/.config/tmux/tmux.conf \; display "Config reloaded!"

            # Window navigation (Alt+H/L)
            bind -n M-H previous-window
            bind -n M-L next-window

            # Direct resize (no prefix)
            bind -n C-H resize-pane -L 5
            bind -n C-J resize-pane -D 2
            bind -n C-K resize-pane -U 2
            bind -n C-L resize-pane -R 5

            # Split windows in current directory
            bind '"' split-window -v -c "#{pane_current_path}"
            bind % split-window -h -c "#{pane_current_path}"

            # Sesh (M-s, M-l) — disabled in scratch session
            bind -n M-s run-shell "[ \"#{session_name}\" = \"scratch\" ] &&
                { tmux display-message \"Disabled in scratch session\"; exit 0; };
                sesh connect \"$(sesh list --icons | fzf-tmux -p 80%,70% \
                --no-sort --ansi --border-label ' sesh ' \
                --prompt '⚡  ' --header '^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
                --bind 'tab:down,btab:up' \
                --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
                --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list --icons -t)' \
                --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list --icons -c)' \
                --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list --icons -z)' \
                --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
                --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
                --preview-window 'right:55%' --preview 'sesh preview {}' -- --ansi)\""

            bind -n M-l run-shell '[ "#{session_name}" = "scratch" ] && { tmux display-message "Disabled in scratch session"; exit 0; }; sesh last'

            # Lazygit popup (M-g)
            bind -n M-g popup -d '#{pane_current_path}' -w80% -h80% -E -T "lazygit" 'lazygit'
          '';
        };
      };
    };
}
