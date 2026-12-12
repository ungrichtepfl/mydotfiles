# adw-gtk3-onedark

GTK3 only. Built from:

- adw-gtk3 v6.5, `adw-gtk3-dark` (https://github.com/lassekongo83/adw-gtk3, LGPL-2.1)
- adwaita-one-dark v0.48.0, `colors/gtk-dark.css` (https://github.com/lonr/adwaita-one-dark, AGPL-3.0)

`gtk-3.0/gtk.css` is adw-gtk3-dark's `gtk.css` with the `@define-color` lines of
adwaita-one-dark appended (later definitions replace earlier ones). Lines GTK3
cannot parse are left out (`:root`, `oklab(from …)`), and `RGB(r g b/a%)` is
written as `rgba(r,g,b,a)`. The accent is the blue of the dwm bar.

It is a full theme instead of a user `~/.config/gtk-3.0/gtk.css`, so that the
LightDM greeter, which runs as another user, gets the colors too.
