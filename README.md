<p align="center"><img src="docs/icon.svg" width="96" alt=""></p>
<h1 align="center">TuxGrid</h1>
<p align="center">Snap layouts for KDE Plasma: drag a window to the top, pick a place, let go.<br>
<a href="https://ramosbiro.github.io/tuxgrid/">Website</a> · <a href="README.pt-BR.md">Português</a></p>

![The panel of fourteen layouts, with one place lit and the window as a thumbnail under the pointer](docs/img/2-painel.png)

Start dragging a window and a thin line appears at the top of the screen. Take the window near it and a panel with fourteen layouts comes down. The window shrinks to a thumbnail under the pointer, the place under it lights up, and a shadow shows where it will go. Let go, and it fills that place.

- **Fourteen layouts.** Two columns, two thirds and one, one and two, quarters, two over one, three columns, a wide or a narrow center, two rows, three rows and six parts, with the mirrored ones too.
- **Fills the rest.** After you drop a window, each place left shows your other windows as thumbnails. Click one and it goes there.
- **Shared borders.** Drag the border between snapped windows and the neighbors follow.
- **Yours.** The TuxGrid program, in the start menu, chooses which layouts show up, their size and the colors, borders and glass of the panel.
- **Mouse, touchpad or finger.** It works on a touch screen too.
- **Back to its size.** Drag a snapped window out and it gets back the size it had before.
- **Several monitors.** The panel opens on the monitor you are on, and the window snaps to that one.
- **Light.** It is a KWin script: no other program stays running. Every hour a short check looks for a new version.

![A snapped window, and the others offered as thumbnails for the next place](docs/img/4-completar.png)

## Install

You need **KDE Plasma 6 on Wayland**.

```sh
git clone https://github.com/ramosbiro/tuxgrid
cd tuxgrid
./instalar.sh            # installs and turns it on
./instalar.sh desligar   # turns it off
```

Updates are automatic: it checks here for a new version every hour. `./instalar.sh remover` uninstalls it.

## Not there yet

This is version 0.4. These are the next steps, not promises; [docs/ROTEIRO.md](docs/ROTEIRO.md) has the details.

- The layouts on the maximize button.
- Highlighted border: the line between the windows lights up under the pointer and shows three dots; drag it to resize, click the dots to swap, split or rotate.
- Packages for rpm, deb and Arch.
- Other desktops: GNOME, X11, Hyprland and Sway.

## How it is built

- `nucleo/divisoes.json`: the layouts, as fractions of the usable area of the screen. Every desktop reads them from here; `gerar.sh` passes them on.
- `kwin/`: the KWin script, in QML.
- `testes/`: a simulated mouse and finger, for a test session of KWin.

## License

[GPL-3.0-or-later](LICENSE). © Leandro Ramos.
