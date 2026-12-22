#!/bin/sh
# Avviato da xrdp-sesman (UserWindowManager=startwm.sh nella home dell'utente)
[ -r /etc/profile ] && . /etc/profile
[ -r "$HOME/.profile" ] && . "$HOME/.profile"

export XDG_SESSION_TYPE=x11
export XDG_CURRENT_DESKTOP=i3
export DESKTOP_SESSION=i3

exec i3