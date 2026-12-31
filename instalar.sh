#!/usr/bin/bash
# Instala (ou atualiza) e liga o TuxGrid no KDE do usuario. "./instalar.sh desligar" desliga; "./instalar.sh remover" tira tudo.
set -e; cd "$(dirname "$0")"; B="${XDG_DATA_HOME:-$HOME/.local/share}"; D="$B/kwin/scripts/tuxgrid"; U="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
kwin() { busctl --user call org.kde.KWin "$@"; }
sai() { kwin /Scripting org.kde.kwin.Scripting unloadScript s "$1" >/dev/null || true; }
relogio() { systemctl --user "$@" tuxgrid-atualiza.timer 2>/dev/null || true; }
sai tuxgrid
# nomes antigos: sai o que houver, para nao ficarem dois ligados; o que a pessoa ajustou vem junto
for velho in tuxsnap tuxtiles; do
  [ -d "$B/kwin/scripts/$velho" ] || continue
  sai $velho; systemctl --user disable --now $velho-atualiza.timer 2>/dev/null || true
  era="$(kreadconfig6 --file kwinrc --group Script-$velho --key Aparencia)"
  if [ -n "$era" ] && [ -z "$(kreadconfig6 --file kwinrc --group Script-tuxgrid --key Aparencia)" ]; then kwriteconfig6 --file kwinrc --group Script-tuxgrid --key Aparencia "$era"; fi
  kwriteconfig6 --file kwinrc --group Script-$velho --key Aparencia --delete ""; kwriteconfig6 --file kwinrc --group Plugins --key ${velho}Enabled --delete ""
  rm -rf "$B/kwin/scripts/$velho" "$B/applications/io.github.ramosbiro.TuxTiles.desktop" "$B/icons/hicolor/scalable/apps/io.github.ramosbiro.TuxTiles.svg" "$U"/$velho-atualiza.{service,timer}
done
if [ "$1" = desligar ] || [ "$1" = remover ]; then
  kwriteconfig6 --file kwinrc --group Plugins --key tuxgridEnabled false; kwin /KWin org.kde.KWin reconfigure; relogio disable --now
  [ "$1" = desligar ] || rm -rf "$D" "$B/tuxgrid" "$B/applications/io.github.ramosbiro.TuxGrid.desktop" "$B/icons/hicolor/scalable/apps/io.github.ramosbiro.TuxGrid.svg" "$U"/tuxgrid-atualiza.{service,timer}
  echo "$1: pronto"; exit
fi
./gerar.sh; rm -rf "$D/contents/ui" "$D/contents/programa"; mkdir -p "$D" "$B/icons/hicolor/scalable/apps" "$U"; cp -r kwin/. "$D/"
cp kwin/contents/icone/tuxgrid.svg "$B/icons/hicolor/scalable/apps/io.github.ramosbiro.TuxGrid.svg"; rm -rf "$B/tuxgrid"  # o verificador vai dentro do script: assim ele tambem se atualiza
printf '[Unit]\nDescription=TuxGrid: confere se ha versao nova\n[Service]\nType=oneshot\nExecStart=/usr/bin/python3 "%s"\n' "$D/contents/atualizar.py" > "$U/tuxgrid-atualiza.service"
printf '[Unit]\nDescription=TuxGrid: confere se ha versao nova, de hora em hora\n[Timer]\nOnCalendar=hourly\nRandomizedDelaySec=10min\nPersistent=true\n[Install]\nWantedBy=timers.target\n' > "$U/tuxgrid-atualiza.timer"
python3 "$D/contents/atualizar.py" atalho
systemctl --user daemon-reload || true; relogio enable; relogio restart
kwriteconfig6 --file kwinrc --group Plugins --key tuxgridEnabled true; kwin /KWin org.kde.KWin reconfigure; sleep 1
echo "ligado: $(kwin /Scripting org.kde.kwin.Scripting isScriptLoaded s tuxgrid)"
