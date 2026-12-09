#!/bin/sh
# lightdm runs this as root when the X server starts. Monitors that are already
# connected then send no hotplug event, so the udev rule of autorandr does not
# run. Use the profiles of chrigi, because root has none.
setxkbmap -layout ch -variant de_nodeadkeys
XDG_CONFIG_HOME=/home/chrigi/.config autorandr --change ||
    echo "display-setup: autorandr failed" >&2
# The greeter must start even if autorandr fails.
exit 0
