<p align="center"><img src="docs/icon.svg" width="96" alt=""></p>
<h1 align="center">TuxTiles</h1>
<p align="center">Divisões de tela para o KDE Plasma: arraste a janela ao topo, escolha o lugar, solte.<br>
<a href="https://ramosbiro.github.io/tuxtiles/">Site</a> · <a href="README.md">English</a></p>

![O painel com nove divisões, um lugar aceso e a janela em miniatura sob o ponteiro](docs/img/2-painel.png)

Comece a arrastar uma janela e aparece um risco fino no topo da tela. Leve a janela perto dele e desce um painel com nove divisões. A janela vira miniatura sob o ponteiro, o lugar embaixo dele acende e uma sombra mostra onde ela vai ficar. Soltou, ela ocupa o lugar.

- **Nove divisões.** Duas colunas, dois terços e um, uma e duas, quatro partes, três colunas, centro largo, duas linhas, três linhas e seis partes.
- **Mouse, touchpad ou dedo.** Funciona também em tela de toque.
- **Volta ao tamanho.** Arraste uma janela encaixada para fora e ela volta ao tamanho que tinha.
- **Vários monitores.** O painel abre no monitor em que você está, e a janela encaixa nele.
- **Leve.** É um script do KWin: nenhum programa fica rodando à parte. Uma vez por dia, uma conferência rápida procura versão nova.

## Instalar

Precisa do **KDE Plasma 6 no Wayland**.

```sh
git clone https://github.com/ramosbiro/tuxtiles
cd tuxtiles
./instalar.sh            # instala e liga
./instalar.sh desligar   # desliga
```

Ele se atualiza sozinho: uma vez por dia procura uma versão nova aqui. `./instalar.sh remover` desinstala.

## O que ainda não tem

Esta é a versão 0.2. São os próximos passos, não promessas; [docs/ROTEIRO.md](docs/ROTEIRO.md) tem os detalhes.

- Depois de encaixar uma janela, sugerir as outras para o espaço que sobrou.
- As divisões no botão de maximizar, e vizinhas que mudam de tamanho juntas.
- Configurações: ligar, desligar e escolher as divisões sem terminal.
- Pacotes rpm, deb e Arch.
- Outros desktops: GNOME, X11, Hyprland e Sway.

## Como é feito

- `nucleo/divisoes.json`: as divisões, em frações da área útil da tela. Todos os desktops leem daqui; `gerar.sh` repassa.
- `kwin/`: o script do KWin, em QML.
- `testes/`: mouse e dedo simulados, para uma sessão de teste do KWin.

## Licença

[GPL-3.0 ou posterior](LICENSE). © Leandro Ramos.
