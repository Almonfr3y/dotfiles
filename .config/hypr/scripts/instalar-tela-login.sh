#!/usr/bin/env bash
# Troca a tela de login do Plasma Login Manager pela do Noctalia (greetd + noctalia-greeter).
# Só vale a partir do próximo boot: a sessão atual não é afetada.
# Pra desfazer: sudo ~/.config/hypr/scripts/voltar-login-antigo.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Rode com sudo: sudo $0" >&2
  exit 1
fi

GREETER_USER=greeter
LIB=/usr/share/noctalia-greeter

# 1. Pastas do greeter (mesmo passo do setup_greeter_system.sh oficial).
#    O patch de PAM do script oficial foi pulado de propósito: o /etc/pam.d/greetd
#    já inclui system-login, que chama pam_systemd.so. O patch adicionaria uma segunda chamada.
source "$LIB/greetd_setup_lib.sh"
ensure_greeter_paths "$GREETER_USER"
systemd-tmpfiles --create noctalia-greeter.conf 2>/dev/null || true

# 2. Config do greeter (greeter.toml).
GREETER_USER="$GREETER_USER" /usr/bin/noctalia-greeter-apply-appearance --setup-system

# 3. Config do greetd, com backup da atual.
cp -a /etc/greetd/config.toml /etc/greetd/config.toml.antes-noctalia
cat > /etc/greetd/config.toml <<EOF
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "$GREETER_USER"
EOF

# 4. Troca o gerenciador de login no próximo boot (sem --now, pra não derrubar a sessão).
#    O plasmalogin só existe no CachyOS com Plasma; no Arch não há o que desativar.
if systemctl cat plasmalogin.service >/dev/null 2>&1; then
  systemctl disable plasmalogin.service
fi
systemctl enable greetd.service

echo
echo "Pronto. Gerenciador de login no próximo boot: $(readlink /etc/systemd/system/display-manager.service)"
