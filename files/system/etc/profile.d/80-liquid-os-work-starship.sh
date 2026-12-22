# shellcheck shell=sh
# Configurazione starship dell'immagine, salvo una personale in ~/.config/starship.toml.
if [ -z "$STARSHIP_CONFIG" ] && [ ! -f "$HOME/.config/starship.toml" ]; then
    export STARSHIP_CONFIG=/usr/share/liquid-os-work/starship.toml
fi