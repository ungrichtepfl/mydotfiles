# autorandr

Only for the work laptop with the DisplayLink dock. Not installed by make.

`preswitch`: when the X screen is 0x0 mm, `xrandr --fb` fails with `BadValue`
(the monitors end up mirrored). The hook runs `xrandr --dpi 96` before each
switch to fix it. Install:

```shell
ln -s ~/mydotfiles/autorandr/preswitch ~/.config/autorandr/preswitch
```

`settings.ini`: the DisplayLink outputs get different names on each plug-in.
`match-edid` makes autorandr match monitors by EDID (both monitors are the same
model, but their serials differ), so one `work` profile is enough.
`skip-options=crtc` is needed with it: each DisplayLink output can use only its
own CRTC, and the renamed profile would keep the CRTC of the other output.
Install:

```shell
ln -s ~/mydotfiles/autorandr/settings.ini ~/.config/autorandr/settings.ini
```

## DisplayLink driver on Void

Void has no package. The driver has two parts: the `evdi` kernel module
(open source, built with DKMS) and `DisplayLinkManager` (closed source, from
Synaptics). Keep the sources in `~/Software`.

1. Build tools:

   ```shell
   sudo xbps-install -S dkms linux6.18-headers
   ```

   The dkms kernel hook rebuilds evdi on kernel updates, but only when the
   headers for that kernel are installed (`linuxX.Y-headers`).

2. evdi (check https://github.com/DisplayLink/evdi/releases for the version
   that DisplayLinkManager supports):

   ```shell
   cd ~/Software
   curl -LO https://github.com/DisplayLink/evdi/archive/v1.15.1/evdi-1.15.1.tar.gz
   tar xf evdi-1.15.1.tar.gz && rm evdi-1.15.1.tar.gz
   cd evdi-1.15.1
   sudo cp -a module /usr/src/evdi-1.15.1
   sudo dkms install evdi/1.15.1
   make -C library && sudo make -C library install PREFIX=/usr
   printf 'options evdi initial_device_count=4\nsoftdep evdi pre: drm_kms_helper i915\n' | sudo tee /etc/modprobe.d/evdi.conf
   ```

3. DisplayLinkManager: download "DisplayLink USB Graphics Software for Ubuntu"
   from https://www.synaptics.com/products/displaylink-graphics and extract it
   without running the installer:

   ```shell
   unzip 'DisplayLink USB Graphics Software for Ubuntu6.4-EXE.zip'
   ./run/displaylink-driver-6.4.0-22.run --noexec --target dl --nox11 --noprogress
   sudo install -Dm755 dl/x64-ubuntu-1604/DisplayLinkManager /usr/lib/displaylink/DisplayLinkManager
   sudo install -m644 dl/*.spkg /usr/lib/displaylink/
   ```

4. runit service:

   ```shell
   sudo mkdir -p /etc/sv/displaylink
   sudo tee /etc/sv/displaylink/run >/dev/null <<'EOF'
   #!/bin/sh
   modprobe evdi || exit 1
   cd /usr/lib/displaylink || exit 1
   exec ./DisplayLinkManager 2>&1
   EOF
   sudo chmod +x /etc/sv/displaylink/run
   sudo ln -s /etc/sv/displaylink /var/service/
   ```

5. Xorg config. Without it, Xorg (21.1.26, modesetting) segfaults in
   `RRCrtcSet` when the DisplayLink outputs are turned on:

   ```shell
   sudo tee /etc/X11/xorg.conf.d/20-evdi.conf >/dev/null <<'EOF'
   Section "OutputClass"
           Identifier "DisplayLink"
           MatchDriver "evdi"
           Driver "modesetting"
           Option "AccelMethod" "none"
   EndSection
   EOF
   ```

   Log out and in again. `xrandr --listproviders` then shows the DisplayLink
   providers, and the monitors appear as `DVI-I-*` outputs.
