#!/usr/bin/env bash
# Eseguito durante la build dell'immagine.
set -oue pipefail

# 1. Nessuna chiave nell'immagine (è pubblica): le genera il primo avvio di ogni macchina
rm -f /etc/xrdp/cert.pem /etc/xrdp/key.pem /etc/xrdp/rsakeys.ini
chmod 0755 /usr/libexec/xrdp-firstboot-keys /etc/skel/startwm.sh

# 2. xrdp.ini: solo TLS, certificato della macchina,
#    accesso diretto alla sessione Xorg se mstsc invia le credenziali
ini=/etc/xrdp/xrdp.ini
sed -i \
  -e 's|^security_layer=.*|security_layer=tls|' \
  -e 's|^certificate=.*|certificate=/etc/xrdp/cert.pem|' \
  -e 's|^key_file=.*|key_file=/etc/xrdp/key.pem|' \
  -e 's|^autorun=.*|autorun=Xorg|' \
  "$ini"

# 3. sesman.ini: Xorg non-suid di Fedora
sed -i 's|^param=Xorg$|param=/usr/libexec/Xorg|' /etc/xrdp/sesman.ini

# 4. Verifiche: se il pacchetto cambia formato, la build fallisce invece di produrre un'immagine rotta
grep -q '^\[Xorg\]' "$ini"
grep -q '^security_layer=tls$' "$ini"
grep -q '^certificate=/etc/xrdp/cert.pem$' "$ini"
grep -q '^key_file=/etc/xrdp/key.pem$' "$ini"
grep -q '^autorun=Xorg$' "$ini"
grep -q '^allow_multimon=true' "$ini"
grep -q '^param=/usr/libexec/Xorg$' /etc/xrdp/sesman.ini