#!/bin/sh

if [ "$1" = "back" ];then
    notify-send --expire-time=0 "Winti to Baden" "<tt>$(fahrplan from Winterthur to Baden)</tt>"
else
    notify-send --expire-time=0 "Baden to Winti" "<tt>$(fahrplan from Baden to Winterthur)</tt>"
fi
