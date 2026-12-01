#!/usr/bin/env bash
# Libera o "noctalia msg greeter-sync" sem senha para o seu usuário (só essa ação),
# pra tela de login acompanhar o wallpaper automaticamente (ver wallpaper-mudou.sh).
# Rode: sudo ~/.config/hypr/scripts/liberar-sync-login.sh
# Pra desfazer: sudo rm /etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Rode com sudo: sudo $0" >&2
  exit 1
fi

USUARIO="${SUDO_USER:?rode via sudo, a partir do seu usuário}"

cat > /etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules <<REGRA
// Gerado por ~/.config/hypr/scripts/liberar-sync-login.sh
polkit.addRule(function(action, subject) {
    if (action.id == "org.noctalia.greeter.sync-appearance" &&
        subject.user == "$USUARIO" && subject.local && subject.active) {
        return polkit.Result.YES;
    }
});
REGRA
chmod 644 /etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules
echo "Pronto: $USUARIO pode sincronizar a tela de login sem senha."
