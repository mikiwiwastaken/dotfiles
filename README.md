# Dotfiles

A Catppuccin Mocha Hyprland setup for Arch Linux.

## Overview

| Role                 | Tool                    |
| -------------------- | ----------------------- |
| Compositor           | Hyprland                |
| Shell                | Quickshell              |
| Wallpaper            | hyprpaper               |
| Lock screen / idle   | hyprlock + hypridle     |
| Terminal             | kitty                   |
| Shell / prompt       | zsh + Starship          |
| Code editor          | neovim                  |
| File manager         | yazi                    |
| System monitor       | btop                    |
| Music player         | rmpc                    |
| Image viewer         | imv                     |
| Document viewer      | zathura                 |
| Video / audio player | mpv                     |
| Screenshots          | grim + slurp            |
| Recordings           | wf-recorder             |
| Clipboard history    | cliphist + wl-clipboard |
| Polkit agent         | hyprpolkitagent         |
| Theme                | Catppuccin Mocha        |
| Icon Theme           | Papirus                 |
| Font                 | JetBrainsMono Nerd Font |

## Installation

### Automatic (recommended)

The `install.sh` script runs every step of the manual installation for you. It needs a working Arch Linux install with `sudo` and an internet connection. Do not run it as root.

Run the installer:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mikiwiwastaken/dotfiles/main/install.sh)"
```

When it finishes, reboot to apply the changes. Then start Hyprland using `start-hyprland` or by selecting it from your preferred display manager.

### Manual

#### 1. Packages

```bash
sudo pacman -Syu --needed \
  base-devel git hyprland xdg-desktop-portal-hyprland hyprpolkitagent \
  quickshell hyprpaper hyprlock hypridle hyprpicker libqalculate \
  grim slurp wf-recorder wl-clipboard cliphist libnotify \
  qt5-wayland qt6-wayland qt5ct qt6ct kvantum-qt5 kvantum papirus-icon-theme \
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji noto-fonts-cjk \
  kitty zsh zsh-autosuggestions zsh-syntax-highlighting zsh-completions \
  starship eza bat less ripgrep fd dust vivid fzf zoxide \
  neovim unzip tree-sitter-cli yazi ffmpeg 7zip jq poppler resvg \
  btop fastfetch cava mpd rmpc imv mpv zathura zathura-pdf-mupdf tesseract-data-eng
```

> [!NOTE]
> The network, audio, battery and brightness controls depend on extra packages and services. Install and enable only the ones for the controls you want to use: `networkmanager` for network controls (you probably have this), `pipewire` and `wireplumber` for audio, `upower` for battery, and `brightnessctl` for brightness controls.

AUR packages:

```bash
for pkg in catppuccin-gtk-theme-mocha catppuccin-cursors-mocha; do
  git clone "https://aur.archlinux.org/${pkg}.git" "/tmp/${pkg}"
  (cd "/tmp/${pkg}" && makepkg -si)
done
```

#### 2. GTK theme

```bash
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'catppuccin-mocha-blue-standard+default'
gsettings set org.gnome.desktop.interface cursor-theme 'catppuccin-mocha-dark-cursors'
```

#### 3. Dotfiles

Back up any existing `~/.config`, `~/.local/bin` and `~/.zshrc` files first. Clone the repo as a bare repository outside the config directory, then check its files out into your home directory:

```bash
git clone --bare https://github.com/mikiwiwastaken/dotfiles.git ~/.dotfiles
git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" checkout -f -B main main
git --git-dir="$HOME/.dotfiles" config --local status.showUntrackedFiles no
```

To update the dotfiles later:

```bash
git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" pull --ff-only origin main
```

#### 4. Start the mpd service

`mpd` runs as a systemd user service (do not use the system-wide one). Enable it so it starts on login and start it now:

```bash
systemctl --user enable --now mpd.service
```

### Hybrid Intel + NVIDIA graphics

For laptops with an Intel iGPU and an NVIDIA dGPU. This installs the open NVIDIA kernel modules, enables DRM modesetting, creates stable device names for both GPUs, and applies the matching Hyprland and mpv settings.

The installer offers this step automatically when it detects both GPUs. To set it up by hand instead:

Install the NVIDIA open kernel modules. Use `nvidia-open` with the stock `linux` kernel, or `nvidia-open-dkms` plus the matching headers for every other kernel:

```bash
sudo pacman -S --needed nvidia-open
# other kernels, for example linux-lts:
sudo pacman -S --needed nvidia-open-dkms linux-lts-headers
```

Enable DRM modesetting:

```bash
echo "options nvidia_drm modeset=1" | sudo tee /etc/modprobe.d/nvidia.conf
sudo mkinitcpio -P
```

Find the PCI addresses of both GPUs:

```bash
sudo pacman -S --needed pciutils
lspci -d ::03xx
```

Create stable device names, replacing the two addresses with yours (prefix them with `0000:`):

```bash
sudo tee /etc/udev/rules.d/gpu-dev-path.rules << 'EOF'
KERNEL=="card*", KERNELS=="0000:00:02.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/intel-igpu"

KERNEL=="card*", KERNELS=="0000:01:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
EOF

sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=drm --action=add
ls -l /dev/dri/
```

Add the Hyprland settings to `~/.config/hypr/modules/env.lua`:

```lua
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu:/dev/dri/nvidia-dgpu")
```

Switch mpv to the OpenGL API in `~/.config/mpv/mpv.conf`:

```bash
gpu-api=opengl
```

Reboot, then confirm modesetting is enabled:

```bash
cat /sys/module/nvidia_drm/parameters/modeset
```

For more information, see [NVIDIA](https://wiki.archlinux.org/title/NVIDIA), [Multi-GPU](https://wiki.hypr.land/configuring/extra/multi-gpu/) and [GPU renderer options](https://mpv.io/manual/stable/#gpu-renderer-options) (epilepsy warning).
