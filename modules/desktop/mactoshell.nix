{
  inputs,
  ...
}:
let
  kanataToggle = "if systemctl is-active --quiet kanata; then systemctl stop kanata && notify-send -t 2000 kanata disabled; else systemctl start kanata && notify-send -t 2000 kanata enabled; fi";

  kbdLayoutNext = ''hyprctl switchxkblayout current next && notify-send -t 1500 "Layout: $(hyprctl devices | awk '/Main: yes/{f=1} f && /Active keymap:/{sub(/.*Active keymap: /, ""); print; exit}')"'';
in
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
      whichKey.settings = {
        title = "Shortcuts";
        position = "bottom-right";
        scrim = false;
        items = [
          {
            id = "power";
            key = "p";
            desc = "Power";
            icon = "power_settings_new";
            danger = true;
            submenu = [
              {
                key = "l";
                desc = "Lock";
                icon = "lock";
                cmd = "loginctl lock-session";
              }
              {
                key = "s";
                desc = "Suspend";
                icon = "bedtime";
                cmd = "systemctl suspend";
              }
              {
                key = "r";
                desc = "Reboot";
                icon = "restart_alt";
                danger = true;
                cmd = "systemctl reboot";
              }
              {
                key = "o";
                desc = "Power off";
                icon = "power_settings_new";
                danger = true;
                cmd = "systemctl poweroff";
              }
              {
                key = "e";
                desc = "Exit Hyprland";
                icon = "logout";
                danger = true;
                cmd = "hyprctl dispatch exit";
              }
            ];
          }
          {
            id = "screenshot";
            key = "s";
            desc = "Screenshot";
            icon = "screenshot_region";
            submenu = [
              {
                key = "o";
                desc = "Output";
                icon = "desktop_windows";
                cmd = "screenshot output";
              }
              {
                key = "w";
                desc = "Window";
                icon = "select_window";
                cmd = "screenshot window";
              }
              {
                key = "r";
                desc = "Region";
                icon = "screenshot_region";
                cmd = "screenshot region";
              }
              {
                key = "e";
                desc = "Annotate region";
                icon = "draw";
                cmd = "screenshot region --edit";
              }
              {
                key = "O";
                desc = "Annotate output";
                icon = "edit_square";
                cmd = "screenshot output --edit";
              }
              {
                key = "W";
                desc = "Annotate window";
                icon = "border_color";
                cmd = "screenshot window --edit";
              }
            ];
          }
          {
            id = "record";
            key = "r";
            desc = "Record";
            icon = "screen_record";
            submenu = [
              {
                key = "o";
                desc = "Output";
                icon = "desktop_windows";
                cmd = "screenrecord output";
              }
              {
                key = "r";
                desc = "Region";
                icon = "screenshot_region";
                cmd = "screenrecord region";
              }
              {
                key = "s";
                desc = "Stop";
                icon = "stop_circle";
                danger = true;
                cmd = "screenrecord stop";
              }
            ];
          }
          {
            id = "toggles";
            key = "t";
            desc = "Toggles";
            icon = "toggle_on";
            submenu = [
              {
                key = "k";
                desc = "Kanata";
                icon = "keyboard";
                cmd = kanataToggle;
                keepOpen = true;
              }
              {
                key = "n";
                desc = "Notifications";
                icon = "notifications";
                cmd = "mactoshell notifications toggle";
                keepOpen = true;
              }
              {
                key = "f";
                desc = "Float";
                icon = "picture_in_picture_alt";
                cmd = "hyprctl dispatch togglefloating";
                keepOpen = true;
              }
              {
                key = "p";
                desc = "Pin";
                icon = "push_pin";
                cmd = "hyprctl dispatch pin";
                keepOpen = true;
              }
              {
                key = "s";
                desc = "Special workspace";
                icon = "workspaces";
                cmd = "hyprctl dispatch togglespecialworkspace";
                keepOpen = true;
              }
            ];
          }
          {
            id = "apps";
            key = "a";
            desc = "Apps";
            icon = "apps";
            submenu = [
              {
                key = "c";
                desc = "Color picker";
                icon = "colorize";
                cmd = "hyprpicker | wl-copy -n";
              }
              {
                key = "t";
                desc = "Floating terminal";
                icon = "terminal";
                cmd = "RAW_TERM=1 kitty --class kitty-floating";
              }
              {
                key = "b";
                desc = "btop";
                icon = "monitoring";
                cmd = "kitty --class kitty-btop btop";
              }
              {
                key = "v";
                desc = "Volume";
                icon = "volume_up";
                cmd = "kitty --class kitty-wiremix wiremix";
              }
              {
                key = "n";
                desc = "Network";
                icon = "wifi";
                cmd = "kitty --class kitty-gazelle --override window_padding_width=0 gazelle";
              }
              {
                key = "k";
                desc = "Keyboard layout";
                icon = "language";
                cmd = kbdLayoutNext;
              }
            ];
          }
          {
            id = "debug";
            key = "d";
            desc = "Debug";
            icon = "bug_report";
            submenu = [
              {
                key = "c";
                desc = "Dump clients";
                icon = "list_alt";
                cmd = ''hyprctl clients > $HOME/.cache/clients.txt && notify-send -t 1500 "Clients dumped"'';
              }
              {
                key = "l";
                desc = "Dump layers";
                icon = "layers";
                cmd = ''hyprctl layers > $HOME/.cache/layers.txt && notify-send -t 1500 "Layers dumped"'';
              }
            ];
          }
        ];
      };
    };
  };
}
