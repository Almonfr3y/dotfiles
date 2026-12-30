#!/usr/bin/env bash
# Volta pro Plasma Login Manager. Também funciona num TTY (Ctrl+Alt+F2) se a tela de login nova não abrir.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Rode com sudo: sudo $0" >&2
  exit 1
fi

if ! systemctl cat plasmalogin.service >/dev/null 2>&1; then
  echo "O Plasma Login Manager não está instalado. Para voltar ao login em texto: sudo systemctl disable greetd.service" >&2
  exit 1
fi

systemctl disable greetd.service
systemctl enable plasmalogin.service
if [[ -f /etc/greetd/config.toml.antes-noctalia ]]; then
  cp -a /etc/greetd/config.toml.antes-noctalia /etc/greetd/config.toml
fi

echo "Pronto. Gerenciador de login no próximo boot: $(readlink /etc/systemd/system/display-manager.service)"
echo "Reinicie pra voltar à tela de login antiga."
