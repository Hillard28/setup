# Install fish
yay -S fish --needed --noconfirm

# Set fish as default shell
chsh -s /usr/bin/fish

# Remove greeting
set -U fish_greeting

# Add ~/.local/bin path
fish_add_path ~/.local/bin
