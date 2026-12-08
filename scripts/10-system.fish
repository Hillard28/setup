#!/usr/bin/env fish
# Packages for the detected desktop, ZRAM, toolchains, git identity.
source (status dirname)/lib.fish; or exit 1

install_list $repo/packages/common.txt; or exit 1
install_list $repo/packages/$de.txt; or exit 1
fc-cache -f

# ZRAM (applies after reboot)
# Further sysctl options to consider:
#   vm.watermark_boost_factor = 0
#   vm.watermark_scale_factor = 10
printf '%s\n' '[zram0]' 'zram-size = ram * 2' 'compression-algorithm = zstd' \
    | sudo tee /etc/systemd/zram-generator.conf >/dev/null
printf '%s\n' 'vm.swappiness = 100' 'vm.page-cluster = 0' \
    | sudo tee /etc/sysctl.d/99-vm-zram-parameters.conf >/dev/null

# Rust and Julia toolchains
if not type -q rustup; and not test -x ~/.cargo/bin/rustup
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y; or exit 1
end
if not test -x ~/.juliaup/bin/juliaup
    curl -fsSL https://install.julialang.org | sh -s -- --yes; or exit 1
end
fish_add_path ~/.cargo/bin ~/.juliaup/bin

# Git identity
git config --global user.email "ryangilland@gmail.com"
git config --global user.name "Ryan Gilland"

mkdir -p ~/.venv ~/.tmp
