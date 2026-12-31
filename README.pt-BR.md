<p align="center"><img src="docs/icon.svg" width="96" alt=""></p>
<h1 align="center">TuxGrid</h1>
<p align="center">Divisões de tela para o KDE Plasma: arraste a janela ao topo, escolha o lugar, solte.<br>
<a href="https://ramosbiro.github.io/tuxgrid/">Site</a> · <a href="README.md">English</a></p>

![O painel com catorze divisões, um lugar aceso e a janela em miniatura sob o ponteiro](docs/img/2-painel.png)

Comece a arrastar uma janela e aparece um risco fino no topo da tela. Leve a janela perto dele e desce um painel com catorze divisões. A janela vira miniatura sob o ponteiro, o lugar embaixo dele acende e uma sombra mostra onde ela vai ficar. Soltou, ela ocupa o lugar.

- **Catorze divisões.** Duas colunas, dois terços e um, uma e duas, quatro partes, duas sobre uma, três colunas, centro largo ou estreito, duas linhas, três linhas e seis partes, com as espelhadas também.
- **Completa a tela.** Depois de soltar uma janela, cada lugar que sobra mostra as outras em miniatura. Clique em uma e ela vai para lá.
- **Bordas juntas.** Puxe a borda entre janelas encaixadas e as vizinhas acompanham.
- **Personalizável.** O programa TuxGrid, no menu iniciar, escolhe as divisões que aparecem, o tamanho delas e as cores, bordas e vidro do painel.
- **Mouse, touchpad ou dedo.** Funciona também em tela de toque.
- **Volta ao tamanho.** Arraste uma janela encaixada para fora e ela volta ao tamanho que tinha.
- **Vários monitores.** O painel abre no monitor em que você está, e a janela encaixa nele.
- **Leve.** É um script do KWin: nenhum programa fica rodando à parte. De hora em hora, uma conferência rápida procura versão nova.

![Uma janela encaixada, e as outras em miniatura para o próximo lugar](docs/img/4-completar.png)

## Instalar

Precisa do **KDE Plasma 6 no Wayland**.

```sh
git clone https://github.com/ramosbiro/tuxgrid
cd tuxgrid
./instalar.sh            # instala e liga
./instalar.sh desligar   # desliga
```

Atualização automática: verifica aqui, a cada hora, se há uma versão nova. `./instalar.sh remover` desinstala.

## O que ainda não tem

Esta é a versão 0.5. São os próximos passos, não promessas; [docs/ROTEIRO.md](docs/ROTEIRO.md) tem os detalhes.

- As divisões no botão de maximizar.
- Pacotes rpm, deb e Arch.
- Outros desktops: GNOME, X11, Hyprland e Sway.

## Tecnologia

- **Stack:** QML e JavaScript dentro do KWin; Python, GTK 3 e WebKitGTK no programa de ajustes; timer de usuário do systemd na atualização.
- **Ideia central:** as divisões são frações da tela, em `nucleo/divisoes.json`. O `gerar.sh` as passa ao script (`kwin/`) e ao programa de ajustes, e os outros desktops lerão o mesmo arquivo.
- **Bordas:** não há árvore fixa de divisões. As janelas que encostam em uma linha são encontradas quando ela é puxada.
- **Testes:** `testes/` tem mouse e dedo simulados, para uma sessão de teste do KWin. As atualizações são conferidas por SHA-256.

As decisões, os números e os limites estão em [TECNOLOGIA.md](TECNOLOGIA.md).

## Apoie
Este projeto é feito por uma pessoa só, nas horas livres, e é gratuito, sem anúncios e sem cadastro. Se ele foi útil para você, o seu apoio, de qualquer valor, ajuda a dar continuidade ao trabalho. **[Apoiar por Pix](https://ramosbiro.github.io/apoio/?lang=pt)**

## Licença

[GPL-3.0 ou posterior](LICENSE). © Leandro Ramos.
