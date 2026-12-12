# File colors for ls, eza and zsh completion, in onedark (same colors as dwm,
# zellij and the prompt). 38;2;R;G;B is a 24-bit color; eza 0.23 accepts it
# although eza_colors(5) only documents 38;5;N.

() {
    local blue='38;2;122;162;247'
    local green='38;2;126;202;156'
    local pink='38;2;198;120;221'
    local orange='38;2;202;170;106'
    local yellow='38;2;235;203;139'
    local red='38;2;212;125;133'
    local steel='38;2;109;141;173'
    local on_green='38;2;30;34;42;48;2;126;202;156'
    local on_red='38;2;30;34;42;48;2;212;125;133'

    local -a colors=(
        "rs=0" "fi=0"
        "di=1;$blue"
        "ln=$steel" "or=$red" "mi=$red"
        "ex=1;$green"
        "pi=$yellow" "so=$pink" "do=$pink"
        "bd=1;$yellow" "cd=1;$yellow"
        "su=$on_red" "sg=$on_red"
        "tw=$on_green" "ow=$on_green" "st=1;$blue"
    )
    local ext
    for ext in tar tgz gz xz zst bz2 7z zip rar deb rpm apk; do colors+=("*.$ext=$red"); done
    for ext in png jpg jpeg gif bmp svg webp ico mp4 mkv mov avi webm mp3 flac ogg wav; do colors+=("*.$ext=$pink"); done
    for ext in pdf md txt doc docx odt xlsx csv; do colors+=("*.$ext=$orange"); done
    for ext in o a so pyc class tmp bak swp log; do colors+=("*.$ext=2"); done
    colors+=("*~=2")

    export LS_COLORS="${(j.:.)colors}"

    # eza reads LS_COLORS too, but it has its own file classes, and some codes
    # mean something else in eza (tw, su: permission bits; do: documents).
    local -a eza_colors=(
        "sc=$yellow" "bu=1;4;$yellow"
        "im=$pink" "vi=$pink" "mu=$pink" "lo=$pink"
        "do=$orange" "co=$red" "cr=$steel"
        "tm=2" "cm=2"
        "tw=$red" "su=$red"
    )
    export EZA_COLORS="${(j.:.)eza_colors}"
}
