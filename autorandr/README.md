# autorandr

Only for the work laptop with the DisplayLink dock. Not installed by make.

`preswitch`: when the X screen is 0x0 mm, `xrandr --fb` fails with `BadValue`
(the monitors end up mirrored). The hook runs `xrandr --dpi 96` before each
switch to fix it. Install:

```shell
ln -s ~/mydotfiles/autorandr/preswitch ~/.config/autorandr/preswitch
```

The DisplayLink outputs can swap names between plug-ins, and profiles match by
name + EDID. So keep one profile for each order (`work`, `work-swapped`).
