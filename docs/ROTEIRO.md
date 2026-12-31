# Roteiro do TuxGrid

## Feito
- 0.5.0: borda em destaque, dois cliques com Trocar lados, Dividir ao meio e Girar, borda com o dedo. O KWin nao avisa o clique na borda: uma faixa (`alcas`) fica sobre a linha so enquanto o ponteiro esta nela; com o dedo, em todas as linhas.
- 0.4.0: programa com os modelos e a aparência (`kwin/contents/programa/`, Python + WebKitGTK, vai dentro do pacote e se atualiza junto); padrões em `nucleo/aparencia.json`; ajuste em kwinrc `[Script-tuxgrid] Aparencia` (JSON só com o que mudou), relido na hora. O vidro é um retrato das janelas de trás (`WindowThumbnail` + `MultiEffect`), sem efeito extra.
- 0.3.0: 14 divisões (lista dentro do `tuxgrid.qml`, gerada), bordas juntas, modelos misturados, grade com as outras janelas para completar, troca de versão sem sair da sessão.
- 0.2.1: verificação de hora em hora; o verificador vai dentro do pacote. Versão nova: subir o número em `kwin/metadata.json`, anotar no CHANGELOG, rodar `./empacotar.py` e enviar; o GitHub lança sozinho.
- 0.2.0: ícone, atualização automática (`atualizar.py`), pacote `.kwinscript` (`empacotar.py`), nome novo, TuxTiles (era TuxSnap); o instalador retira o antigo.
- 0.1.1: arrastar com o dedo. O KWin não informa ao script a posição do toque; o ponto segue o movimento da janela (meio da barra de título) e, com o painel aberto, anda 1,6 vez o que o dedo anda.
- 0.1.0: KDE Plasma 6 (Wayland). Risco no topo, painel com 9 divisões, miniatura no cursor, destino aceso, encaixe, volta ao tamanho anterior, vários monitores.

## Testado
- Em tela virtual do KWin: mouse com 1 e 2 monitores (0.1.0), mouse e toque com 1 monitor (0.1.1).
- Em tela virtual, 1 monitor (0.3.0): os 42 lugares das 14 divisões, a grade, bordas juntas, modelos misturados.
- Falta: toque numa tela de verdade.

## Falta
1. Divisões ao parar no botão de maximizar.
2. Pacotes rpm, deb e Arch.
3. Adaptadores: GNOME (extensão), X11, Hyprland/Sway. Todos leem `nucleo/divisoes.json`.

## Como está montado
- `nucleo/divisoes.json`: as divisões, em frações da área útil. `gerar.sh` passa para os adaptadores.
- `kwin/`: script do KWin em QML. `instalar.sh` instala e liga; `instalar.sh desligar` desliga.
- `testes/`: mouse e dedo simulados (`compilar.sh`), só para uma sessão de teste do KWin.
