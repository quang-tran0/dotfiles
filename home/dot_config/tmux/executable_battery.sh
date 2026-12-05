#!/bin/sh
# In ra một pill pin cho thanh tmux; không in gì nếu máy không có pin.
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
[ -n "$bat" ] || exit 0
cap=$(cat "$bat/capacity" 2>/dev/null) || exit 0
st=$(cat "$bat/status" 2>/dev/null)

if [ "$st" = "Charging" ] || [ "$st" = "Full" ]; then
  icon="󰂄"
else
  i=$(( (cap + 5) / 10 ))
  set -- 󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹
  shift "$i"; icon=$1
fi

if   [ "$cap" -le 15 ]; then c="#f38ba8"
elif [ "$cap" -le 30 ]; then c="#f9e2af"
else c="#a6e3a1"; fi

if [ "$1" = flat ]; then
  printf '#[fg=#11111b,bg=%s,bold] %s #[fg=#cdd6f4,bg=#313244,nobold] %s%% #[default] ' "$c" "$icon" "$cap"
  exit 0
fi
printf '#[fg=%s,bg=default]#[fg=#11111b,bg=%s,bold]%s #[fg=#cdd6f4,bg=#313244,nobold] %s%%#[fg=#313244,bg=default]#[fg=#45475a,bg=default]╌' "$c" "$c" "$icon" "$cap"
