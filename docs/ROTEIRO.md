# Roteiro do TuxTiles

## Feito
- 0.2.1: verificação de hora em hora; o verificador vai dentro do pacote. Versão nova: subir o número em `kwin/metadata.json`, anotar no CHANGELOG, rodar `./empacotar.py` e enviar; o GitHub lança sozinho.
- 0.2.0: ícone, atualização automática (`atualizar.py`), pacote `.kwinscript` (`empacotar.py`), nome novo, TuxTiles (era TuxSnap); o instalador retira o antigo.
- 0.1.1: arrastar com o dedo. O KWin não informa ao script a posição do toque; o ponto segue o movimento da janela (meio da barra de título) e, com o painel aberto, anda 1,6 vez o que o dedo anda.
- 0.1.0: KDE Plasma 6 (Wayland). Risco no topo, painel com 9 divisões, miniatura no cursor, destino aceso, encaixe, volta ao tamanho anterior, vários monitores.

## Testado
- Em tela virtual do KWin: mouse com 1 e 2 monitores (0.1.0), mouse e toque com 1 monitor (0.1.1).
- Falta: toque numa tela de verdade.

## Falta
1. Depois de encaixar, sugerir as outras janelas para o resto da tela.
2. Divisões ao parar no botão de maximizar; redimensionar vizinhas juntas.
3. Tela de configuração: ligar, desligar, escolher divisões.
4. Pacotes rpm, deb e Arch.
5. Adaptadores: GNOME (extensão), X11, Hyprland/Sway. Todos leem `nucleo/divisoes.json`.

## Como está montado
- `nucleo/divisoes.json`: as divisões, em frações da área útil. `gerar.sh` passa para os adaptadores.
- `kwin/`: script do KWin em QML. `instalar.sh` instala e liga; `instalar.sh desligar` desliga.
- `testes/`: mouse e dedo simulados (`compilar.sh`), só para uma sessão de teste do KWin.
