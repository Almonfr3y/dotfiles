#!/usr/bin/env bash
# Deixa o boot mais rápido (Arch + GRUB + UKI).
#   1. initramfs com systemd: não espera mais o receptor Logitech para montar o disco
#   2. menu do GRUB: 1 s em vez de 5 s
#   3. sem NetworkManager-wait-online (só o Ollama esperava por ele)
# Uso: sudo ./acelerar-boot.sh            aplica
#      sudo ./acelerar-boot.sh --desfazer volta ao que era
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo." >&2; exit 1; }

BACKUP=/var/backups/acelerar-boot
UKI=/boot/EFI/Linux/arch-linux.efi
UKI_ANTIGA=/boot/EFI/anterior/arch-linux.efi
CUSTOM=/boot/grub/custom.cfg
HOOKS_NOVOS='HOOKS=(base systemd autodetect microcode modconf kms keyboard sd-vconsole block filesystems fsck)'
HOOKS_ANTIGOS='HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems fsck)'

if [ "${1:-}" = "--desfazer" ]; then
    [ -d "$BACKUP" ] || { echo "Nada para desfazer." >&2; exit 1; }
    cp -a "$BACKUP/mkinitcpio.conf" /etc/mkinitcpio.conf
    timeout_antigo=$(grep '^GRUB_TIMEOUT=' "$BACKUP/grub")
    sed -i "s|^GRUB_TIMEOUT=.*|$timeout_antigo|" /etc/default/grub
    systemctl enable NetworkManager-wait-online.service
    mkinitcpio -P
    grub-mkconfig -o /boot/grub/grub.cfg
    echo "Desfeito. Vale a partir do próximo boot."
    exit 0
fi

# Confere tudo antes de mudar qualquer coisa
[ -f "$UKI" ] || { echo "Não achei $UKI; nada foi alterado." >&2; exit 1; }
if ! grep -qxF "$HOOKS_ANTIGOS" /etc/mkinitcpio.conf && ! grep -qxF "$HOOKS_NOVOS" /etc/mkinitcpio.conf; then
    echo "A linha HOOKS não é a esperada; nada foi alterado." >&2; exit 1
fi
if [ -e "$CUSTOM" ] && ! grep -q 'acelerar-boot' "$CUSTOM"; then
    echo "$CUSTOM já existe com outro conteúdo; nada foi alterado." >&2; exit 1
fi

# Backup só na primeira vez, para guardar sempre o estado original
if [ ! -d "$BACKUP" ]; then
    install -D -m 600 "$UKI" "$UKI_ANTIGA"
    mkdir -p "$BACKUP.tmp"
    cp -a /etc/mkinitcpio.conf "$BACKUP.tmp/mkinitcpio.conf"
    cp -a /etc/default/grub "$BACKUP.tmp/grub"
    mv "$BACKUP.tmp" "$BACKUP"
fi

# Saída de emergência no menu do GRUB
cat > "$CUSTOM" <<'FIM'
# acelerar-boot
menuentry "Arch Linux (boot anterior)" {
    search --no-floppy --file --set=root /EFI/anterior/arch-linux.efi
    chainloader /EFI/anterior/arch-linux.efi
}
FIM

sed -i "s|^HOOKS=.*|$HOOKS_NOVOS|" /etc/mkinitcpio.conf
if ! mkinitcpio -P; then
    echo "Falha ao gerar a imagem; voltando à anterior." >&2
    cp -a "$BACKUP/mkinitcpio.conf" /etc/mkinitcpio.conf
    cp "$UKI_ANTIGA" "$UKI"
    exit 1
fi

sed -i 's|^GRUB_TIMEOUT=.*|GRUB_TIMEOUT=1|' /etc/default/grub
grub-mkconfig -o /boot/grub/grub.cfg
systemctl disable NetworkManager-wait-online.service

echo
echo "Pronto. Reinicie e confira com: systemd-analyze"
