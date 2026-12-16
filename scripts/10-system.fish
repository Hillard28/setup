#!/usr/bin/env fish
# Packages for the detected desktop, memory settings, toolchains, git identity.
source (status dirname)/lib.fish; or exit 1

install_list $repo/packages/common.txt; or exit 1
install_list $repo/packages/$de.txt; or exit 1
fc-cache -f

# Memory. Everything applies now except the ZRAM size, which needs a reboot.

# Compressed swap in RAM, sized to RAM so memory runs short (and systemd-oomd
# reacts) before compressed data crowds out the programs in use
printf '%s\n' '[zram0]' 'zram-size = ram' 'compression-algorithm = zstd' \
    | sudo tee /etc/systemd/zram-generator.conf >/dev/null

# Swapping idle data to ZRAM is cheaper than evicting program code and
# re-reading it from disk, so prefer it (above 100). No swap read-ahead,
# which only helps disks. min_free_kbytes and watermarks: kernel defaults.
printf '%s\n' 'vm.swappiness = 180' 'vm.page-cluster = 0' \
    | sudo tee /etc/sysctl.d/99-vm-zram-parameters.conf >/dev/null
sudo sysctl -q -p /etc/sysctl.d/99-vm-zram-parameters.conf

# Arch kernels enable zswap by default; in front of ZRAM it would compress
# pages twice. Disabled at every boot, independent of the bootloader, and now.
printf '%s\n' 'w /sys/module/zswap/parameters/enabled - - - - 0' \
    | sudo tee /etc/tmpfiles.d/disable-zswap.conf >/dev/null
sudo systemd-tmpfiles --create /etc/tmpfiles.d/disable-zswap.conf

# systemd-oomd with Fedora's defaults: when memory pressure in the user
# session stays above 50% for 20s, close the app causing it, rather than
# freezing until the kernel's last-resort OOM killer acts
sudo mkdir -p /etc/systemd/system/user@.service.d /etc/systemd/oomd.conf.d
printf '%s\n' '[Service]' 'ManagedOOMMemoryPressure=kill' 'ManagedOOMMemoryPressureLimit=50%' \
    | sudo tee /etc/systemd/system/user@.service.d/oomd.conf >/dev/null
printf '%s\n' '[OOM]' 'DefaultMemoryPressureDurationSec=20s' \
    | sudo tee /etc/systemd/oomd.conf.d/pressure-duration.conf >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable systemd-oomd.service; or exit 1
sudo systemctl restart systemd-oomd.service; or exit 1

# Rust and Julia toolchains
if not type -q rustup; and not test -x ~/.cargo/bin/rustup
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y; or exit 1
end
if not test -x ~/.juliaup/bin/juliaup
    curl -fsSL https://install.julialang.org | sh -s -- --yes; or exit 1
end
fish_add_path -U ~/.cargo/bin ~/.juliaup/bin

# Git identity
git config --global user.email "ryangilland@gmail.com"
git config --global user.name "Ryan Gilland"
git config --global init.defaultBranch main

mkdir -p ~/.venv ~/.tmp
