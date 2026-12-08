#!/usr/bin/env fish
# niri and noctalia v5. Their configs are copied by 20-dotfiles.fish.
source (status dirname)/lib.fish; or exit 1

# brightnessctl and playerctl are called by keybinds in niri/config.kdl
yay -S --needed --noconfirm --sudoloop \
    niri xwayland-satellite noctalia brightnessctl playerctl; or exit 1

# Terminal and file manager bound in niri/gnome.kdl (GNOME already has them)
if test $de = other
    yay -S --needed --noconfirm --sudoloop gnome-console nautilus; or exit 1
end

# Dolphin's "Open With" menu outside Plasma (alternative to XDG_MENU_PREFIX)
# yay -S --needed --noconfirm archlinux-xdg-menu
