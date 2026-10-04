#!/bin/bash
set -euo pipefail

if ! command -v pacman >/dev/null 2>&1; then
    echo "error: pacman not found — this script targets Arch Linux / omarchy" >&2
    exit 1
fi

script_dir="$(cd "$(dirname "$0")" && pwd)"

sudo pacman -S --needed --noconfirm interception-tools interception-caps2esc

if [[ ! -f /etc/udevmon.yaml ]]; then
    sudo install -m 0644 "$script_dir/udevmon.yaml" /etc/udevmon.yaml
fi

sudo install -D -m 0644 "$script_dir/udevmon.service.d/override.conf" /etc/systemd/system/udevmon.service.d/override.conf
sudo rm -f /etc/systemd/system/udevmon.service
sudo systemctl daemon-reload
sudo systemctl enable --now udevmon
sudo systemctl restart udevmon

if ! id -nG "$USER" | grep -qw input; then
    sudo usermod -aG input "$USER"
    echo "Added $USER to the 'input' group. Log out and back in (or reboot) for it to take effect."
fi

status="$(systemctl is-active udevmon)"
echo "udevmon: $status"
if [[ "$status" == "active" ]]; then
    echo "caps2esc installed. CapLock is ctrl when held, esc when tapped."
else
    echo "warn: udevmon not active — check 'systemctl status udevmon'" >&2
    exit 1
fi