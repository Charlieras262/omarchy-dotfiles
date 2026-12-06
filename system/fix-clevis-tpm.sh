#!/usr/bin/env bash
# Adds the tpm2 tools that clevis 24 needs to the initramfs, rebuilds it,
# and checks the result. Run as root. Does not change the LUKS header.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo"; exit 1; }

NEED=(tpm2_startauthsession tpm2_policypcr)
for b in "${NEED[@]}"; do command -v "$b" >/dev/null || { echo "$b missing: pacman -S tpm2-tools"; exit 1; }; done

echo "== Before: tpm2/clevis binaries in the current UKI(s)"
mapfile -t UKIS < <(find /boot -name '*.efi' -path '*inux*' 2>/dev/null)
printf '%s\n' "${UKIS[@]}"
for u in "${UKIS[@]}"; do
  echo "-- $u"; lsinitcpio "$u" 2>/dev/null | grep -E 'tpm2_(startauthsession|policypcr|unseal)|clevis-decrypt-tpm2' || echo "(none found / not readable as initramfs)"
done

DROP=/etc/mkinitcpio.conf.d/zz-clevis-tpm2.conf
cat > "$DROP" <<'EOF'
# clevis 24 needs these in addition to what mkinitcpio-clevis-hook adds.
BINARIES+=(tpm2_startauthsession tpm2_policypcr)
EOF
echo "== Wrote $DROP"

echo "== Rebuilding"
limine-mkinitcpio

echo "== After"
mapfile -t UKIS < <(find /boot -name '*.efi' -path '*inux*' 2>/dev/null)
for u in "${UKIS[@]}"; do
  echo "-- $u"; lsinitcpio "$u" 2>/dev/null | grep -E 'tpm2_(startauthsession|policypcr|unseal)|clevis-decrypt-tpm2' || echo "(not found)"
done
echo "Done. Reboot to test; your passphrase still works as fallback."
