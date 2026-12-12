setopt prompt_subst

# onedark, same colors as dwm, the statusbar and zellij (from chadwm)
c_black='#1e222a'
c_grey='#282c34'
c_white='#abb2bf'
c_steel='#6d8dad'
c_green='#7eca9c'
c_blue='#7aa2f7'
c_pink='#c678dd'
c_yellow='#ebcb8b'
c_red='#d47d85'

GIT_PROMPT_AHEAD="%F{$c_red}ANUM"                 # A"NUM"         - ahead by "NUM" commits
GIT_PROMPT_BEHIND="%F{$c_blue}BNUM"               # B"NUM"         - behind by "NUM" commits
GIT_PROMPT_MERGING="%B%F{$c_pink}⚡︎%b"             # lightning bolt - merge conflict
GIT_PROMPT_UNTRACKED="%F{$c_red}●"                # red circle     - untracked files
GIT_PROMPT_MODIFIED="%F{$c_yellow}●"              # yellow circle  - tracked files modified
GIT_PROMPT_STAGED="%F{$c_green}●"                 # green circle   - staged changes present = ready for "git push"

# Exit code of the last command in a red box, only if it failed.
EXIT_CODE_BOX="%(?..%K{$c_red}%F{$c_black} %? %k%f)"

parse_git_branch() {
    if jj root &>/dev/null; then
        jj log --ignore-working-copy -r '@' --no-graph -T 'if(description.first_line(), description.first_line(), "(no description)")' 2>/dev/null
        return
    fi
    # Show Git branch/tag, or name-rev if on detached head
    ( git symbolic-ref -q HEAD || git name-rev --name-only --no-undefined --always HEAD ) 2> /dev/null
}

parse_git_state() {
    local GIT_STATE=""
    local GIT_DIR="$(git rev-parse --git-dir 2>/dev/null)"

    if jj root &>/dev/null; then
        if [ -n $GIT_DIR ] && test -r $GIT_DIR/MERGE_HEAD; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_MERGING
        fi
        if [[ -n "$(jj diff --ignore-working-copy --summary 2>/dev/null)" ]]; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_MODIFIED
        fi
    else
        local NUM_AHEAD="$(git log --oneline @{u}.. 2>/dev/null | wc -l | tr -d ' ')"
        local NUM_BEHIND="$(git log --oneline ..@{u} 2>/dev/null | wc -l | tr -d ' ')"
        if [ "$NUM_AHEAD" -gt 0 ]; then GIT_STATE=$GIT_STATE${GIT_PROMPT_AHEAD//NUM/$NUM_AHEAD}; fi
        if [ "$NUM_BEHIND" -gt 0 ]; then GIT_STATE=$GIT_STATE${GIT_PROMPT_BEHIND//NUM/$NUM_BEHIND}; fi

        if [ -n $GIT_DIR ] && test -r $GIT_DIR/MERGE_HEAD; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_MERGING
        fi
        if [[ -n $(git ls-files --other --exclude-standard 2>/dev/null) ]]; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_UNTRACKED
        fi
        if ! git diff --quiet 2>/dev/null; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_MODIFIED
        fi
        if ! git diff --cached --quiet 2>/dev/null; then
            GIT_STATE=$GIT_STATE$GIT_PROMPT_STAGED
        fi
    fi

    echo -n "$GIT_STATE"
}

# Inside a repository: "±" box, then the state dots and the branch (git) or
# the description of @ (jj) on a grey box. Always: the exit code box.
git_prompt_string() {
    local git_where="$(parse_git_branch)"

    if [ -n "$git_where" ]; then
        local state="$(parse_git_state)"
        [ -n "$state" ] && state="$state "
        echo -n "%K{$c_blue}%F{$c_black} ± %K{$c_grey}%F{$c_white} $state%F{$c_white}${git_where#(refs/heads/|tags/)} %k%f"
        echo -n "%(?.. )"
    fi
    echo -n "$EXIT_CODE_BOX"
}

# Apply different settings for different terminals
case $(basename "$(cat "/proc/$PPID/comm")") in
    login)
        # The Linux console has no 24-bit colors.
        PROMPT=$'%{$fg_bold[red]%}%n%{$fg_bold[yellow]%}@%{$fg_bold[green]%}%m %{$reset_color%}%{$fg[white]%}[%~]%{$reset_color%}%{$fg_bold[blue]%} %#%{$reset_color%} '
        RPROMPT="%{$fg[red]%} %(?..[%?])"
        ;;
    *)
        PROMPT="%F{$c_pink}%n%F{$c_steel}@%F{$c_green}%m %F{$c_white}%~ %F{$c_blue}%#%f "
        RPROMPT='$(git_prompt_string)'
        ;;
esac
