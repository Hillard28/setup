#!/usr/bin/env fish
# Copy home/userprofile into ~, overwriting files that already exist there.
source (status dirname)/lib.fish; or exit 1

set -l excludes
if test $de != kde
    # KDE-specific. Without the portal override, niri's packaged
    # defaults (gnome;gtk, gnome-keyring) apply.
    set excludes \
        --exclude=/.config/systemd/user/niri.service.d/kde-env.conf \
        --exclude=/.config/systemd/user/oo7-daemon.service.d/ \
        --exclude=/.config/xdg-desktop-portal/ \
        --exclude=/.local/share/color-schemes/ \
        --exclude=/.local/share/plasma/
end

rsync -a $excludes $repo/home/userprofile/ ~/; or exit 1
systemctl --user daemon-reload

# niri's desktop-specific config: KDE apps on KDE, GNOME apps everywhere else
set -l niri_desktop gnome
test $de = kde; and set niri_desktop kde
ln -sfn $niri_desktop.kdl ~/.config/niri/desktop.kdl
if set -q NIRI_SOCKET
    niri msg action load-config-file
end

# Point absolute home paths in these copies at this user's home
set -l home_paths \
    ~/.config/noctalia/config.toml \
    ~/.local/share/plasma/look-and-feel/infinityDark/contents/layouts/org.kde.plasma.desktop-layout.js
for f in $home_paths
    if test -f $f
        sed -i -E "s|/home/[^/\"]+/|$HOME/|g" $f
    end
end

# Apply the global theme, which needs a running Plasma session. Skipped when
# it's already active, so re-runs keep any look changes made since.
if test $de = kde
    if test "$XDG_CURRENT_DESKTOP" = KDE; and pgrep -u $USER -x plasmashell >/dev/null
        if test "$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage)" != infinityDark
            # --resetLayout: also the theme's desktop and panel layout (replaces
            # the current one, so only on this first apply)
            plasma-apply-lookandfeel --resetLayout -a infinityDark
            # Set the color scheme explicitly: it replaces any colors written
            # straight into kdeglobals (e.g. by noctalia's KDE template)
            plasma-apply-colorscheme infinityDark
        end
        # Applying the theme leaves the icon theme only in ~/.config/kdedefaults,
        # which the login screen's settings sync doesn't copy
        kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme infinity
    else
        echo "Not in a Plasma session: log into Plasma and apply the infinityDark global theme,"
        echo "then run: kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme infinity"
    end
end

# Rebuild GTK icon caches: git checkouts leave the committed caches looking
# older than their folders, so GTK would ignore them
for theme in ~/.local/share/icons/infinity*/
    gtk-update-icon-cache --force --quiet $theme
end

# The Plasma login screen runs as its own user and can't see ~/.local/share,
# so it needs a system-wide copy of the icon themes
if test $de = kde
    sudo mkdir -p /usr/local/share/icons; or exit 1
    for theme in $repo/home/userprofile/.local/share/icons/infinity*/
        set -l dest /usr/local/share/icons/(path basename $theme)
        sudo rsync -a --delete --chown=root:root $theme $dest/; or exit 1
        sudo gtk-update-icon-cache --force --quiet $dest
    end
end
