bindkey -e # Select emacs keybindings to be compatible with bash
autoload edit-command-line
zle -N edit-command-line
bindkey  "^X^E"   edit-command-line
bindkey  "^[[H"   beginning-of-line # HOME
bindkey  "^[[F"   end-of-line       # END
bindkey  "^[[3~"  delete-char       # DELETE
bindkey  "^[z"    undo              # Nicer for swiss keyboard than C-_
bindkey  "^[Z"    redo

yazicd () {
    tmp="$(mktemp)"
    yazi --cwd-file="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir="$(cat "$tmp")"
        rm -f "$tmp" >/dev/null
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}
bindkey -s '^[o' 'yazicd\n'
bindkey -s '^o' 'cd "$(fd --one-file-system . ~ -t d | fzf)"\n'

rclonecd () {
    local mounts=(${(f)"$(findmnt -ln -t fuse.rclone -o TARGET | sort -u)"})
    if (( ${#mounts} == 0 )); then
        echo "no rclone mounts" >&2
        return 1
    fi
    local dir
    # -j48: the threads wait for Drive, not the CPU; 48 reached rclone's request limit.
    # Not a pipe: zsh would wait for bfs to end after a folder is picked.
    dir="$(fzf < <(bfs -j48 "${mounts[@]}" -type d))" && cd "$dir"
}
bindkey -s '^[g' 'rclonecd\n'
