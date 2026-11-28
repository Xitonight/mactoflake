{
  flake.nixosModules.mtp =
    { pkgs, ... }:
    {
      services.gvfs.enable = true;

      # upstream gvfs rule: keep systemd-tmpfiles from wiping the fuse mount
      systemd.tmpfiles.rules = [ "x /run/user/*/gvfs" ];

      # gio CLI (mount/umount/list); GIO_EXTRA_MODULES is set by services.gvfs
      environment.systemPackages = [ pkgs.glib.bin ];

      # exposes every gvfs mount (mtp://) as a plain directory under
      # $XDG_RUNTIME_DIR/gvfs/, browsable with yazi/ls/cp/mv
      systemd.user.services.gvfsd-fuse = {
        description = "gvfs FUSE bridge at $XDG_RUNTIME_DIR/gvfs";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          RuntimeDirectory = "gvfs";
          ExecStart = "${pkgs.gnome.gvfs}/libexec/gvfsd-fuse -f \${XDG_RUNTIME_DIR}/gvfs";
          Restart = "on-failure";
          RestartSec = 1;
        };
      };
    };

  flake.homeModules.mtp =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      enabled = osConfig != null && osConfig.services.gvfs.enable or false;
    in
    {
      config = lib.mkIf enabled {
        home.packages = [
          (pkgs.writeShellScriptBin "mtp" ''
            # mtp - mount MTP (Android) devices via gvfs and print the gvfsd-fuse path
            #
            # usage: mtp [list|mount|umount|path] [device]
            #
            #   list         show visible MTP devices and their state (default)
            #   mount [n]    mount device n (default: the only visible one), print its path
            #   umount [n]   unmount device n (default: the only mounted one)
            #   path         print the FUSE path(s) of mounted device(s)
            #
            # once mounted, the phone is a plain directory (yazi, ls, cp, mv, fd all
            # work) under $XDG_RUNTIME_DIR/gvfs/mtp:*. plug the phone in, unlock it
            # and set the USB mode to "File Transfer" before running this.

            gio="${pkgs.glib.bin}/bin/gio"
            export GIO_EXTRA_MODULES="${pkgs.gnome.gvfs}/lib/gio/modules"
            runtime="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
            gvfsdir="$runtime/gvfs"

            msg()   { printf ' \033[1;34m::\033[0m %s\n' "$@" >&2; }
            error() { printf ' \033[1;31m::\033[0m %s\n' "$@" >&2; exit 1; }

            # MTP volumes visible to the gvfs volume monitor: "<name>\t<uri>" per line
            volumes() {
              "$gio" mount -li 2>/dev/null | awk '
                /^Volume\(/ { name = $0; sub(/^Volume\([0-9]+\): /, "", name) }
                /^ *activation_root=mtp:/ {
                  uri = $0; sub(/^ *activation_root=/, "", uri)
                  print name "\t" uri
                }
              '
            }

            # currently mounted MTP devices: "<name>\t<uri>" per line
            mounted() {
              "$gio" mount -li 2>/dev/null | awk '
                /^Mount\([0-9]+\): .* -> mtp:/ {
                  line = $0; sub(/^Mount\([0-9]+\): /, "", line)
                  split(line, f, " -> ")
                  print f[1] "\t" f[2]
                }
              '
            }

            # FUSE paths of mounted MTP devices, newest first
            fuse_paths() {
              [ -d "$gvfsdir" ] || return 0
              ls -1dt "$gvfsdir"/mtp:* 2>/dev/null
            }

            pick_volume() {
              local n="''${1:-}" vols
              vols="$(volumes)"
              [ -z "$vols" ] && error "no MTP devices visible — unlock the phone and set its USB mode to \"File Transfer\""
              if [ -z "$n" ]; then
                [ "$(printf '%s\n' "$vols" | wc -l)" -gt 1 ] \
                  && error "multiple devices, run 'mtp list' and pass an index"$'\n'"$vols"
                printf '%s\n' "$vols"
              else
                printf '%s\n' "$vols" | sed -n "''${n}p"
              fi
            }

            cmd_list() {
              local i=0 name uri state path
              while IFS=$'\t' read -r name uri; do
                i=$((i + 1))
                state="not mounted"
                path=""
                if mounted | cut -f2 | grep -qxF -- "$uri"; then
                  state="mounted"
                  path="$(fuse_paths | head -n 1)"
                fi
                printf '%d  %s  %s' "$i" "$name" "$state"
                [ -n "$path" ] && printf '  %s' "$path"
                printf '\n'
              done < <(volumes)
              if [ "$i" -eq 0 ]; then
                msg "no MTP devices visible — unlock the phone and set its USB mode to \"File Transfer\""
              fi
              return 0
            }

            cmd_mount() {
              local n="''${1:-}" vol name uri path out
              if [ -z "$(volumes)" ] && [ -n "$(mounted)" ]; then
                path="$(fuse_paths | head -n 1)"
                [ -n "$path" ] && { printf '%s\n' "$path"; return 0; }
                error "device is mounted but no $gvfsdir/mtp:* entry exists — is the gvfsd-fuse user service running?"
              fi
              vol="$(pick_volume "''${n:+$n}")" || exit 1
              name="''${vol%%$'\t'*}"
              uri="''${vol#*$'\t'}"

              if mounted | cut -f2 | grep -qxF -- "$uri"; then
                path="$(fuse_paths | head -n 1)"
                [ -n "$path" ] && { printf '%s\n' "$path"; return 0; }
                error "device is mounted but no $gvfsdir/mtp:* entry exists — is the gvfsd-fuse user service running?"
              fi

              msg "mounting $name ..."
              out="$("$gio" mount "$uri" 2>&1 >/dev/null)" || error "gio mount failed: $out"

              for _ in $(seq 1 30); do
                path="$(fuse_paths | head -n 1)"
                [ -n "$path" ] && break
                sleep 0.1
              done
              [ -n "$path" ] || error "mounted but no fuse path appeared under $gvfsdir — is the gvfsd-fuse user service running?"
              printf '%s\n' "$path"
            }

            cmd_umount() {
              local n="''${1:-}" uri out
              if [ -n "$n" ]; then
                uri="$(mounted | cut -f2 | sed -n "''${n}p")"
              else
                uri="$(mounted | cut -f2 | head -n 1)"
              fi
              [ -z "$uri" ] && error "no mounted MTP devices"
              out="$("$gio" mount -u "$uri" 2>&1 >/dev/null)" || error "gio unmount failed: $out"
              msg "unmounted $uri"
            }

            main() {
              case "''${1:-mount}" in
                list) shift; cmd_list "$@" ;;
                mount) shift; cmd_mount "$@" ;;
                umount | unmount) shift; cmd_umount "$@" ;;
                path) shift; fuse_paths ;;
                *) error "unknown command: $1 (usage: mtp [list|mount|umount|path] [device])" ;;
              esac
            }

            main "$@"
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
    };
}
