#!/usr/bin/bash
# Instala (ou atualiza) e liga o TuxSnap no KDE do usuario. "./instalar.sh desligar" desliga.
set -e; cd "$(dirname "$0")"; D="${XDG_DATA_HOME:-$HOME/.local/share}/kwin/scripts/tuxsnap"
kwin() { busctl --user call org.kde.KWin "$@"; }
kwin /Scripting org.kde.kwin.Scripting unloadScript s tuxsnap >/dev/null || true
if [ "$1" = desligar ]; then kwriteconfig6 --file kwinrc --group Plugins --key tuxsnapEnabled false; kwin /KWin org.kde.KWin reconfigure; echo desligado; exit; fi
./gerar.sh; mkdir -p "$D"; cp -r kwin/. "$D/"
kwriteconfig6 --file kwinrc --group Plugins --key tuxsnapEnabled true; kwin /KWin org.kde.KWin reconfigure; sleep 1
echo "ligado: $(kwin /Scripting org.kde.kwin.Scripting isScriptLoaded s tuxsnap)"
