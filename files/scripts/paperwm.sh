#!/usr/bin/env bash
# PaperWM dal rilascio ufficiale su GitHub.
# Motivo: su extensions.gnome.org (usato dal modulo gnome-extensions) la versione per GNOME 51 non è ancora pubblicata.
# Aggiornamento: cambiare VERSION e SHA256 (calcolo: vedi la guida, sezione 4).
set -oue pipefail

VERSION="51.0.0"   # tag v51.0.0 = commit 2d460db8365b2dee235dde15103161e67df83247
SHA256="54f32a2e42dbed472469b13fd66ccd65d100f5330d9296775ded258d9c636a35"
UUID="paperwm@paperwm.github.com"
DEST="/usr/share/gnome-shell/extensions/${UUID}"

tmp="$(mktemp -d)"
curl -fLsS --retry 5 -o "${tmp}/paperwm.tar.gz" \
  "https://github.com/paperwm/PaperWM/archive/refs/tags/v${VERSION}.tar.gz"
echo "${SHA256}  ${tmp}/paperwm.tar.gz" | sha256sum -c -

mkdir -p "${tmp}/src"
tar -xzf "${tmp}/paperwm.tar.gz" -C "${tmp}/src" --strip-components=1
cd "${tmp}/src"

# Stessi file che il Makefile di PaperWM mette nel pacchetto di rilascio
install -d "${DEST}/resources" "${DEST}/config" "${DEST}/schemas"
install -m 0644 ./*.js ./*.ui metadata.json stylesheet.css LICENSE "${DEST}/"
install -m 0644 resources/* "${DEST}/resources/"
install -m 0644 config/user.js config/user.css "${DEST}/config/"
install -m 0644 schemas/org.gnome.shell.extensions.paperwm.gschema.xml "${DEST}/schemas/"
install -m 0644 schemas/org.gnome.shell.extensions.paperwm.gschema.xml /usr/share/glib-2.0/schemas/
glib-compile-schemas "${DEST}/schemas"

# Compatibilità con il GNOME dell'immagine: altrimenti la build fallisce
gnome_ver="$(gnome-shell --version | sed 's/[^0-9]*\([0-9]*\).*/\1/')"
grep -q "\"${gnome_ver}\"" "${DEST}/metadata.json" || {
  echo "ERRORE: PaperWM ${VERSION} non dichiara il supporto a GNOME ${gnome_ver}" >&2
  exit 1
}
echo "PaperWM ${VERSION} installata per GNOME ${gnome_ver}"

cd /
rm -rf "${tmp}"