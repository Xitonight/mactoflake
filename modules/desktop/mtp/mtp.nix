{
  flake.nixosModules.mtp =
    { pkgs, ... }:
    {
      # provide aft-mtp-mount and aft-mtp-cli
      environment.systemPackages = [ pkgs.android-file-transfer ];

      # ensure standard MTP udev rules are loaded so the seated user
      # gets the 'uaccess' tag (allows non-root mounting)
      services.udev.packages = [ pkgs.libmtp.out ];
    };

  flake.homeModules.mtp =
    { pkgs, lib, ... }:
    {
      home.packages = [
        (pkgs.writeShellScriptBin "mtp" ''
          # mtp - mount MTP (Android) devices via aft-mtp-mount and print the path
          #
          # usage: mtp [mount|umount]
          #
          # mounts to $XDG_RUNTIME_DIR/mtp using android-file-transfer.
          # plug the phone in, unlock it and set the USB mode to "File Transfer".

          runtime="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
          mnt="$runtime/mtp"

          msg()   { printf ' \033[1;34m::\033[0m %s\n' "$@" >&2; }
          error() { printf ' \033[1;31m::\033[0m %s\n' "$@" >&2; exit 1; }

          cmd_mount() {
            mkdir -p "$mnt"
            if ${pkgs.util-linux}/bin/mountpoint -q "$mnt"; then
              printf '%s\n' "$mnt"
              return 0
            fi

            msg "mounting MTP device to $mnt ..."
            if ! out="$(${lib.getExe' pkgs.android-file-transfer "aft-mtp-mount"} "$mnt" 2>&1)"; then
              # aft-mtp-mount fails if the screen is locked or mode is wrong
              error "mount failed: $out"$'\n'"(is the phone screen unlocked and 'File Transfer' selected?)"
            fi
            
            # verify the mount succeeded
            if ! ${pkgs.util-linux}/bin/mountpoint -q "$mnt"; then
              error "mount command succeeded but directory is not a mountpoint"
            fi
            
            printf '%s\n' "$mnt"
          }

          cmd_umount() {
            if ${pkgs.util-linux}/bin/mountpoint -q "$mnt"; then
              # FUSE3 is standard on NixOS 24.05+
              fusermount3 -u "$mnt" || error "unmount failed"
              msg "unmounted $mnt"
            else
              error "no MTP device mounted at $mnt"
            fi
          }

          case "''${1:-mount}" in
            mount) cmd_mount ;;
            umount | unmount) cmd_umount ;;
            *) error "unknown command: $1 (usage: mtp [mount|umount])" ;;
          esac
        '')
      ];

      programs.yazi = {
        plugins.mtp = ./plugin;

        keymap.mgr.prepend_keymap = [
          {
            on = [ "M" ];
            run = "plugin mtp -- mount";
            desc = "Mount MTP device";
          }
          {
            on = [
              "M"
              "u"
            ];
            run = "plugin mtp -- unmount";
            desc = "Unmount MTP device";
          }
        ];
      };
    };
}
