#!/bin/sh
# Open a folder of a gdrive-mount.sh mount in Google Drive in the browser.
#
# Usage: gdrive-open.sh [directory]    (default: current directory)

remote="gdrive:"
config="${XDG_CONFIG_HOME:-$HOME/.config}/gdrive-mount/folders"

die() {
    echo "gdrive-open: $1" >&2
    exit 1
}

dir="$(realpath "${1:-.}")" || die "no such directory: ${1:-.}"
[ -d "$dir" ] || die "not a directory: $dir"

mount_root="$(findmnt --noheadings --first-only --types fuse.rclone --output TARGET --target "$dir")"
[ -n "$mount_root" ] || die "$dir is not in a Google Drive mount"

root_id="$(while read -r id mdir; do
    case "$id" in "" | "#"*) continue ;; esac
    case "$mdir" in /*) ;; *) mdir="$HOME/$mdir" ;; esac
    [ "$mdir" = "$mount_root" ] && echo "$id"
done < "$config")"
[ -n "$root_id" ] || die "no folder ID for $mount_root in $config"

if [ "$dir" = "$mount_root" ]; then
    id="$root_id"
else
    rel="${dir#"$mount_root"/}"
    parent="$(dirname "$rel")"
    [ "$parent" = "." ] && parent=""
    # A shortcut has the ID "<shortcut ID>\t<target ID>": keep the target.
    id="$(rclone lsjson --dirs-only --drive-root-folder-id "$root_id" "$remote$parent" |
        jq -r --arg name "$(basename "$rel")" '.[] | select(.Name == $name) | .ID | split("\t") | last')" ||
        die "rclone could not list $parent"
    [ -n "$id" ] || die "no Drive ID found for $rel"
fi

xdg-open "https://drive.google.com/drive/folders/$id"
