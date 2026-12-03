#!/usr/bin/env bash
# Script de restauración completa a la versión anterior (Pre-Vertrag Cinema Edition)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_BKP="$SCRIPT_DIR/system_files"
REPO_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=${XDG_RUNTIME_DIR}/bus"

echo "1. Restaurando configuraciones previas de PipeWire, WirePlumber y EasyEffects..."
mkdir -p "$HOME/.config/pipewire/pipewire.conf.d" \
         "$HOME/.config/pipewire/client.conf.d" \
         "$HOME/.config/pipewire/pipewire-pulse.conf.d" \
         "$HOME/.config/wireplumber/wireplumber.conf.d" \
         "$HOME/.local/share/easyeffects/output" \
         "$HOME/.local/share/easyeffects/autoload/output"

cp -p "$SYS_BKP/pipewire/pipewire.conf.d/"* "$HOME/.config/pipewire/pipewire.conf.d/"
cp -p "$SYS_BKP/pipewire/client.conf.d/"* "$HOME/.config/pipewire/client.conf.d/"
cp -p "$SYS_BKP/pipewire/pipewire-pulse.conf.d/"* "$HOME/.config/pipewire/pipewire-pulse.conf.d/"
cp -p "$SYS_BKP/wireplumber/wireplumber.conf.d/"* "$HOME/.config/wireplumber/wireplumber.conf.d/"
cp -p "$SYS_BKP/easyeffects/output/Thonet & Vander Kumpel Hi-Res.json" "$HOME/.local/share/easyeffects/output/"
cp -p "$SYS_BKP/easyeffects/autoload/output/"* "$HOME/.local/share/easyeffects/autoload/output/"

rm -f "$HOME/.local/share/easyeffects/output/Thonet & Vander Vertrag Cinema Hi-Res.json" \
      "$HOME/.local/share/easyeffects/output/Thonet & Vander Vertrag Studio Reference.json" \
      "$HOME/.local/share/easyeffects/output/Thonet & Vander Kumpel Hi-Res (Anterior).json"

echo "2. Restaurando documentos previos en el repositorio..."
cp -p "$SCRIPT_DIR/docs/"*.md "$REPO_DIR/"

echo "3. Reiniciando PipeWire, WirePlumber y EasyEffects..."
systemctl --user restart pipewire pipewire-pulse wireplumber
sleep 2
pkill -u "$(id -u)" -x easyeffects || true
sleep 1
systemd-run --user --collect --unit=easyeffects-restore-bg easyeffects --hide-window --service-mode || true
sleep 3
easyeffects -l "Thonet & Vander Kumpel Hi-Res" || true
easyeffects -b 2 || true

echo "Restauración completada. Preset activo:"
easyeffects -s || true
