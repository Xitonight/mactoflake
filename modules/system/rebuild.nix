{
  flake.nixosModules.rebuild =
    {
      pkgs,
      flakeDir,
      ...
    }:
    let
      tmuxConf = pkgs.writeText "nos-tmux.conf" ''
        set -g default-terminal "tmux-256color"
        set -as terminal-features ",xterm-kitty:RGB,xterm-256color:RGB"
        set -g remain-on-exit on
        set -g remain-on-exit-format ""
        set -g mouse on
        set -g history-limit 50000

        # Status bar: bottom, single line, pill caps matching main tmux colors
        set -g status-position bottom
        set -g status on
        set -g status-style "bg=default,fg=brightblack"
        set -g status-left "#[fg=colour16,bg=colour19]#[fg=colour8,bg=colour16]󱄅 nos#[fg=colour16,bg=colour19]#[bg=colour19]  "
        set -g status-left-length 30
        set -g status-right "#[fg=colour18]q#[fg=brightblack] detach  #[fg=colour18]C-y#[fg=brightblack] copy  #[fg=colour18]mouse#[fg=brightblack] scroll  "
        set -g status-right-length 50
        set -g window-status-current-style "default"
        set -g window-status-current-format "#{?pane_dead,#{?#{==:#{pane_dead_status},0},#[fg=colour2]#[bg=colour19]#[fg=colour8]#[bg=colour2]✓ #W#[fg=colour2]#[bg=colour19],#[fg=colour1]#[bg=colour19]#[fg=colour8]#[bg=colour1]✗ #W (#{pane_dead_status})#[fg=colour1]#[bg=colour19]},#[fg=colour16]#[bg=colour19]#[fg=colour8]#[bg=colour16]● #W#[fg=colour16]#[bg=colour19]}"
        set -g window-status-format ""
        set -g status-justify left
        set -g pane-border-style "fg=colour8"
        set -g pane-active-border-style "fg=colour16"

        set -g mode-keys vi
        bind-key -n q detach-client
        bind-key -n C-y copy-mode
        bind-key -T copy-mode-vi v send-keys -X begin-selection
        bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind-key -T copy-mode-vi Escape send-keys -X cancel
        bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "${pkgs.wl-clipboard}/bin/wl-copy"
        bind-key -T copy-mode-vi Enter send-keys -X copy-pipe-and-cancel "${pkgs.wl-clipboard}/bin/wl-copy"
      '';

      rebuild = pkgs.writeShellScript "mactoflake-rebuild" ''
        set -euo pipefail

        # wrapper sudo (setuid) instead of any store-path sudo; NixOS store paths can't be setuid
        export PATH="/run/wrappers/bin:/run/current-system/sw/bin:''${PATH:-}"
        export NH_OS_FLAKE="${flakeDir}"
        export NH_HOME_FLAKE="${flakeDir}"
        export NH_FLAKE="${flakeDir}"

        action="''${1:-switch}"
        nh_action="$action"
        if [ "$action" = "dry" ]; then
          nh_action="dry-activate"
        fi
        export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/tmp}"
        tmux="${pkgs.tmux}/bin/tmux"
        notify() {
          ${pkgs.libnotify}/bin/notify-send "$@" || true
        }

        SECONDS=0
        notify -t 5000 "Rebuild started" "nh os $nh_action"

        if ${pkgs.nh}/bin/nh os "$nh_action"; then
          printf '\n--- nh os %s succeeded in %ss ---\n' "$nh_action" "$SECONDS"
          notify -t 10000 "Rebuild succeeded" "nh os $nh_action finished in ''${SECONDS}s"
        else
          code=$?
          printf '\n--- nh os %s failed (exit %s) after %ss ---\n' "$nh_action" "$code" "$SECONDS"
          snippet=$("$tmux" -L nos capture-pane -t nos -p -S -20 2>/dev/null | sed '/^[[:space:]]*$/d' | tail -n 12 || true)
          if [ -z "$snippet" ]; then
            snippet="Run 'nos watch' or press SUPER+ALT+R to inspect output."
          fi
          notify -u critical -t 0 "Rebuild failed (exit $code)" "$snippet"
          exit "$code"
        fi
      '';

      nos = pkgs.writeShellScriptBin "nos" ''
        set -euo pipefail

        export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/tmp}"
        tmux="${pkgs.tmux}/bin/tmux"
        notify="${pkgs.libnotify}/bin/notify-send"
        socket="nos"
        session="nos"

        usage() {
          cat <<EOF
        Usage: nos [command|action]

        Commands:
          (default), switch   start 'nh os switch' and attach to the nos tmux session
          start [action]      start in the background, return immediately
          watch               attach to the running or last rebuild output
          status              show whether the rebuild session is active or idle
          boot|test|dry|build start 'nh os <action>' and attach
                              ('dry' maps to 'nh os dry-activate')

        The rebuild runs in a dedicated tmux server (tmux -L $socket) inside a
        transient systemd user scope so switch-to-configuration does not kill or
        deadlock it. Press 'q' (outside copy-mode) or Ctrl-b d to detach; the
        rebuild keeps running.
        EOF
        }

        validate_action() {
          case "$1" in
            switch | boot | test | dry | dry-activate | build)
              ;;
            *)
              echo "invalid action: $1" >&2
              usage
              exit 1
              ;;
          esac
        }

        has_session() {
          "$tmux" -L "$socket" has-session -t "$session" 2>/dev/null
        }

        start_rebuild() {
          local action="$1"
          if ! has_session; then
            systemd-run --user --scope --quiet --collect \
              "$tmux" -L "$socket" -f "${tmuxConf}" \
              new-session -d -s "$session" -n "$action" \
              "${rebuild}" "$action"
            return 0
          fi

          # respawn-pane without -k fails atomically if the current rebuild is still running
          if ! "$tmux" -L "$socket" respawn-pane -t "$session" "${rebuild}" "$action" 2>/dev/null; then
            return 1
          fi
          "$tmux" -L "$socket" rename-window -t "$session" "$action"
          return 0
        }

        attach() {
          exec "$tmux" -L "$socket" attach-session -t "$session"
        }

        cmd="''${1:-switch}"
        case "$cmd" in
          switch | boot | test | dry | dry-activate | build)
            if ! start_rebuild "$cmd"; then
              echo "rebuild already running, attaching..." >&2
            fi
            attach
            ;;
          start)
            action="''${2:-switch}"
            validate_action "$action"
            if ! start_rebuild "$action"; then
              echo "rebuild already running"
              "$notify" "Rebuild already running" "watch with: nos watch" || true
              exit 0
            fi
            echo "rebuild ($action) started - follow with 'nos watch', notification when done"
            ;;
          watch)
            if has_session; then
              attach
            fi
            echo "no rebuild session running (start one with 'nos' or 'nos start')"
            ;;
          status)
            if ! has_session; then
              echo "no rebuild session running"
              exit 0
            fi
            info=$("$tmux" -L "$socket" display-message -p -t "$session" '#{window_name}|#{pane_dead}|#{pane_dead_status}')
            IFS='|' read -r name dead exit_code <<< "$info"
            if [ "$dead" = "1" ]; then
              echo "idle (last: $name, exit $exit_code)"
            else
              echo "running: $name"
            fi
            ;;
          help | -h | --help)
            usage
            ;;
          *)
            echo "unknown command: $cmd" >&2
            usage
            exit 1
            ;;
        esac
      '';
    in
    {

      environment.systemPackages = [ nos ];
    };

  flake.homeModules.rebuild =
    {
      pkgs,
      ...
    }:
    {
      xdg.dataFile = {
        "vicinae/scripts/rebuild.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            # @vicinae.schemaVersion 1
            # @vicinae.title Rebuild NixOS
            # @vicinae.mode compact
            # @vicinae.icon 🔄
            # @vicinae.description Start a background NixOS rebuild (nh os) in the nos tmux session; notifies on completion
            # @vicinae.keywords ["nixos","nh","switch","deploy","rebuild"]
            # @vicinae.argument1 { "type": "text", "placeholder": "action: switch, boot, test, dry or build", "optional": true }
            exec nos start "''${1:-switch}"
          '';
        };
        "vicinae/scripts/rebuild-watch.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            # @vicinae.schemaVersion 1
            # @vicinae.title Rebuild Watch
            # @vicinae.mode fullOutput
            # @vicinae.icon 👀
            # @vicinae.description Attach to the running or last rebuild output (press q to detach)
            # @vicinae.keywords ["nixos","nh","rebuild","log","follow","tail"]
            exec nos watch
          '';
        };
        "vicinae/scripts/rebuild-status.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            # @vicinae.schemaVersion 1
            # @vicinae.title Rebuild Status
            # @vicinae.mode fullOutput
            # @vicinae.icon 🩺
            # @vicinae.description Show whether the nos rebuild session is active or idle
            # @vicinae.keywords ["nixos","nh","rebuild","systemctl","status"]
            exec nos status
          '';
        };
      };
    };
}
