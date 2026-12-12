#!/bin/sh

if [ "$1" = "week" ];then 
  notify-send --expire-time=0 "This Week" "<tt>$(gcalcli --nocolor --lineart unicode calw)</tt>"
else
  notify-send --expire-time=0 "Today" "<tt>$(gcalcli --nocolor --lineart ascii agenda)</tt>"
fi
