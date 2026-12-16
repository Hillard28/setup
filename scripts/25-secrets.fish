#!/usr/bin/env fish
# KDE: make oo7 the Secret Service provider in place of KWallet.
# Takes effect at next boot. Existing KWallet wallets migrate on first unlock.
source (status dirname)/lib.fish; or exit 1

test $de = kde; or exit 0

# Add pam_oo7 to the display manager's PAM file, after the last auth,
# password and session lines, so the login password unlocks oo7's keyring.
# Optional (`-`) lines: if oo7 fails, login still works.
function add_pam_oo7
    set -l service (systemctl show -p Id --value display-manager.service | string replace -r '\.service$' '')
    if test -z "$service"; or test "$service" = display-manager
        echo "No display manager found; skipping PAM (oo7 will prompt to unlock)" >&2
        return 0
    end

    set -l pam /etc/pam.d/$service
    grep -q pam_oo7 $pam 2>/dev/null; and return 0

    # Packaged defaults may live only in /usr/lib/pam.d; /etc/pam.d overrides them
    set -l src $pam
    test -f $src; or set src /usr/lib/pam.d/$service
    if not test -f $src
        echo "No PAM file for $service; skipping PAM (oo7 will prompt to unlock)" >&2
        return 0
    end

    set -l tmp (mktemp)
    awk '
        { line[NR] = $0; type = $1; sub(/^-/, "", type)
          if (type == "auth" || type == "password" || type == "session") last[type] = NR }
        END { for (i = 1; i <= NR; i++) { print line[i]
                if (i == last["auth"])     print "-auth       optional    pam_oo7.so"
                if (i == last["password"]) print "-password   optional    pam_oo7.so"
                if (i == last["session"])  print "-session    optional    pam_oo7.so          auto_start" } }
    ' $src > $tmp

    if test (grep -c pam_oo7 $tmp) -ne 3; or test (count < $tmp) -ne (math (count < $src) + 3)
        echo "Unexpected layout in $src; skipping PAM (oo7 will prompt to unlock)" >&2
        rm $tmp
        return 0
    end

    # Undo: restore $pam.pre-oo7, or delete $pam if it was copied from /usr/lib/pam.d
    test -f $pam; and sudo cp -a $pam $pam.pre-oo7
    sudo install -m 644 $tmp $pam
    set -l result $status
    rm $tmp
    return $result
end

# Copy of KWallet's data from before oo7 migrates it
set -l wallets ~/.local/share/kwalletd
if test -d $wallets; and not test -e $wallets.pre-oo7
    cp -a $wallets $wallets.pre-oo7; or exit 1
end

# KWallet keeps serving apps that use its own API, but stops claiming
# org.freedesktop.secrets, which ksecretd would otherwise take first at login
kwriteconfig6 --file kwalletrc --group org.freedesktop.secrets --key apiEnabled false; or exit 1

# Enabled, not started: KWallet holds the name until the next login
systemctl --user enable oo7-daemon.service; or exit 1

add_pam_oo7; or exit 1

# A quick log out and back in keeps the user service manager running, so
# oo7-daemon wouldn't start, leaving no Secret Service at all until a reboot
echo "oo7 replaces KWallet's Secret Service after a reboot (not just logging out)."
