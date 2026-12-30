#!/usr/bin/bash
# Instala (ou atualiza) e liga o TuxTiles no KDE do usuario. "./instalar.sh desligar" desliga; "./instalar.sh remover" tira tudo.
set -e; cd "$(dirname "$0")"; B="${XDG_DATA_HOME:-$HOME/.local/share}"; D="$B/kwin/scripts/tuxtiles"; U="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
kwin() { busctl --user call org.kde.KWin "$@"; }
sai() { kwin /Scripting org.kde.kwin.Scripting unloadScript s "$1" >/dev/null || true; }
relogio() { systemctl --user "$@" tuxtiles-atualiza.timer 2>/dev/null || true; }
sai tuxtiles
# ate a 0.1.1 o nome era TuxSnap: sai o antigo, para nao ficarem dois ligados
if [ -d "$B/kwin/scripts/tuxsnap" ]; then sai tuxsnap; kwriteconfig6 --file kwinrc --group Plugins --key tuxsnapEnabled --delete; rm -r "$B/kwin/scripts/tuxsnap"; fi
if [ "$1" = desligar ] || [ "$1" = remover ]; then
  kwriteconfig6 --file kwinrc --group Plugins --key tuxtilesEnabled false; kwin /KWin org.kde.KWin reconfigure; relogio disable --now
  [ "$1" = desligar ] || rm -rf "$D" "$B/tuxtiles" "$B/applications/io.github.ramosbiro.TuxTiles.desktop" "$B/icons/hicolor/scalable/apps/io.github.ramosbiro.TuxTiles.svg" "$U"/tuxtiles-atualiza.{service,timer}
  echo "$1: pronto"; exit
fi
./gerar.sh; rm -rf "$D/contents/ui" "$D/contents/programa"; mkdir -p "$D" "$B/icons/hicolor/scalable/apps" "$U"; cp -r kwin/. "$D/"
cp kwin/contents/icone/tuxtiles.svg "$B/icons/hicolor/scalable/apps/io.github.ramosbiro.TuxTiles.svg"; rm -rf "$B/tuxtiles"  # o verificador vai dentro do script: assim ele tambem se atualiza
printf '[Unit]\nDescription=TuxTiles: confere se ha versao nova\n[Service]\nType=oneshot\nExecStart=/usr/bin/python3 "%s"\n' "$D/contents/atualizar.py" > "$U/tuxtiles-atualiza.service"
printf '[Unit]\nDescription=TuxTiles: confere se ha versao nova, de hora em hora\n[Timer]\nOnCalendar=hourly\nRandomizedDelaySec=10min\nPersistent=true\n[Install]\nWantedBy=timers.target\n' > "$U/tuxtiles-atualiza.timer"
python3 "$D/contents/atualizar.py" atalho
systemctl --user daemon-reload || true; relogio enable; relogio restart
kwriteconfig6 --file kwinrc --group Plugins --key tuxtilesEnabled true; kwin /KWin org.kde.KWin reconfigure; sleep 1
echo "ligado: $(kwin /Scripting org.kde.kwin.Scripting isScriptLoaded s tuxtiles)"
