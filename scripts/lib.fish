# Shared by the numbered fish steps: `source (status dirname)/lib.fish`

set -g repo (path resolve (status dirname)/..)

# kde, gnome, or other (desktop-agnostic)
if pacman -Q plasma-workspace &>/dev/null
    set -g de kde
else if pacman -Q gnome-shell &>/dev/null
    set -g de gnome
else
    set -g de other
end

# Install packages from a list file: whitespace-separated, `#` starts a comment.
# A missing file means no packages.
function install_list
    test -f $argv[1]; or return 0
    set -l pkgs (string replace -r '#.*' '' < $argv[1] | string split -n ' ')
    test (count $pkgs) -eq 0; and return 0
    yay -S --needed --noconfirm --sudoloop $pkgs
end
