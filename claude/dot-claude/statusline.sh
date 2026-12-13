#!/bin/sh
# Claude Code status line: model (grey, it rarely changes), context and rate
# limit usage as onedark boxes, like the dwm statusbar (mydotfiles/bin/sb-theme-and-helpers).
input=$(cat)

black='30;34;42'
grey='40;44;52'
gray3='84;88;98'
white='171;178;191'
blue='122;162;247'
green='126;202;156'
pink='198;120;221'
warning='235;203;139'
critical='212;125;133'

# box ICON TEXT COLOR [ICON_COLOR TEXT_COLOR]: icon in ICON_COLOR (black) on
# COLOR, then TEXT in TEXT_COLOR (COLOR) on grey.
box() {
    printf '\033[48;2;%sm\033[38;2;%sm %s \033[48;2;%sm\033[38;2;%sm %s \033[0m ' \
        "$3" "${4:-$black}" "$1" "$grey" "${5:-$3}" "$2"
}

# usage_color PERCENT COLOR: COLOR, from 60 % $warning, from 80 % $critical.
usage_color() {
    whole=${1%.*}
    if [ "$whole" -ge 80 ]; then
        echo "$critical"
    elif [ "$whole" -ge 60 ]; then
        echo "$warning"
    else
        echo "$2"
    fi
}

# One tab-separated line; "-" marks a missing field, so no field is empty.
printf '%s' "$input" | jq -r '
  def pct: if . == null then "-" else (. * 10 | round) / 10 | tostring end;
  [ (.model.display_name // "-"),
    (.effort.level // "-"),
    (.context_window.used_percentage | pct),
    (.rate_limits.five_hour.used_percentage | pct),
    (.rate_limits.five_hour.resets_at // "-" | tostring),
    (.rate_limits.seven_day.used_percentage | pct)
  ] | join("\t")' 2>/dev/null |
{
    IFS=$(printf '\t') read -r model effort ctx five five_reset seven || exit 0

    if [ "$model" != - ]; then
        text=$model
        [ "$effort" != - ] && text="$text · $effort"
        box "󰚩" "$text" "$gray3" "$white" "$white"
    fi
    [ "$ctx" != - ] && box "󰾆" "ctx $ctx%" "$(usage_color "$ctx" "$blue")"
    if [ "$five" != - ]; then
        text="5h $five%"
        [ "$five_reset" != - ] && text="$text ↻ $(date -d "@$five_reset" +%H:%M)"
        box "󰔟" "$text" "$(usage_color "$five" "$green")"
    fi
    [ "$seven" != - ] && box "󰃭" "7d $seven%" "$(usage_color "$seven" "$pink")"
    true
}
