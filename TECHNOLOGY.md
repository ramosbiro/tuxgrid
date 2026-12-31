# TuxGrid: technology

[Em português](TECNOLOGIA.md) · [README](README.md)

TuxGrid brings snap layouts to KDE Plasma 6 on Wayland: drag a window to the top of the screen, pick a place and let go. The hard part is that it runs entirely inside KWin, the window manager, as a script. It has to follow the drag, draw over the screen, keep several windows joined by their borders and work with a finger, using only what KWin tells a script, and that leaves out some of what it needs.

## Stack

| Layer | Technology | Why |
|---|---|---|
| Snapping, panel and borders | QML and JavaScript, as a KWin script | The window manager already knows every window and monitor. No other program stays running. |
| Drawing over the screen | Qt Quick, `WindowThumbnail`, `MultiEffect` | Live thumbnails and blur, without a compiled effect. |
| Layouts and default look | JSON, in `nucleo/` | One source for the script, the settings program and future desktops. |
| Settings program | Python, GTK 3 and WebKitGTK | Opens only when it is called, with a live preview of the panel. |
| Settings | `kwinrc`, the settings file of KWin | KWin tells the script when they change. |
| Installation and updates | Shell, Python (standard library) and a systemd user timer | Everything stays in the home folder, without root. |
| Input tests | C, with the `fake-input` protocol of KWin | A simulated mouse and finger, for a test session. |

## Architecture

```mermaid
flowchart TD
  core["nucleo: layouts and look"] --> gen["gerar.sh"]
  gen --> script["tuxgrid.qml: the KWin script"]
  gen --> prog["Settings program"]
  main["main.qml: entry"] --> script
  kwin["KWin: windows, monitors, pointer"] <--> script
  script --> panel["Panel, destination and thumbnails"]
  script --> borders["Shared borders and actions"]
  prog --> conf["kwinrc"]
  conf --> script
  look["TuxStyle mode, if in use"] --> script
  timer["Hourly timer"] --> upd["atualizar.py"]
  upd --> script
```

Each layout is a list of cells in fractions of the usable area of the screen. [gerar.sh](gerar.sh) copies the list and the default look into the script and into the settings program, so the two never disagree. [tuxgrid.qml](kwin/contents/ui/tuxgrid.qml) listens to the start, the steps and the end of each move or resize that KWin reports, and works out from there the lit cell, the destination and the neighbors that must follow.

The settings program is separate. It writes only what differs from the defaults and asks KWin to read its settings again.

## Engineering decisions

1. **Following a finger that KWin does not report.** On a touch screen the position of the pointer stays still, and scripts are not told where the finger is. The script notices that the window moves while the pointer does not, and finds the finger by a side effect: KWin keeps a moving window at "finger minus a fixed fraction of its size". When the panel opens the script halves the window, already hidden behind its thumbnail, and the jump reveals the fraction, so from there on it knows the exact point. Small tremors are ignored. All this is in `segue()`, in [tuxgrid.qml](kwin/contents/ui/tuxgrid.qml).
2. **Borders that move together, without a tree of tiles.** Tiling managers keep a fixed structure, and here the person can mix layouts and move windows freely. When a border is grabbed, `agarra()` looks for the windows that touch that line at that moment, one leading to the next, and works out how far each one can shrink. Any arrangement of windows works, and the line stops at the smallest size of a window.
3. **Clicks on a border, which KWin does not announce.** To show a handle and receive the click, the script places a narrow transparent strip over the line, only while the pointer is on it. With a finger there is no hovering, so the strips are kept ready. At a crossing of four windows the area that takes clicks has the shape of a cross, so that it does not cover the window buttons in the corners.
4. **Glass without a compiled effect.** A KWin effect in C++ would have to be built for each version of KWin. The `Vidro` component draws live thumbnails of the windows behind, blurs them and cuts them to the round corners. It is made only of parts that KWin and Qt Quick already offer to scripts.
5. **An update that takes effect at once.** KWin keeps in memory the QML files it has read until the session ends. The entry file, [main.qml](kwin/contents/ui/main.qml), never changes, and loads the real program by an address that is new each time. There is no need to sign out.
6. **A package with the same hash on any machine.** [empacotar.py](empacotar.py) writes the files in order, with a fixed date and without compression. The release job builds the package again and stops if the result differs from the hash in the repository, which is the one the installed copies check.
7. **Matching the windows without depending on another program.** When [TuxStyle](https://github.com/ramosbiro/tuxstyle) is in use, the panels of the borders follow its colors, opacity and corners. The function that translates the mode is a single file, [segue.js](nucleo/segue.js), used by the script and by the preview. Without TuxStyle, or with Qt older than 6.7, the look chosen in TuxGrid is used.

## Numbers

Counted in this repository, version 0.5.3.

| What | Count |
|---|---|
| QML of the script | 1,096 lines in 3 files |
| Python installed (settings program and updater) | 272 lines in 2 files |
| JavaScript of the settings page (`app.js`) | 133 lines |
| Layouts / places in them | 14 / 42 |
| Languages | 18 |
| Input scenarios, in `testes/casos` | 9 scripts |

## Quality and releases

- [confere.py](testes/confere.py) checks what the settings accept, whether the script uses only settings that exist and whether the 18 languages are complete.
- [mouse.c](testes/mouse.c) simulates mouse and touch in a test session of KWin, and the scenarios in [testes/casos](testes/casos) go through swapping, splitting, rotating, dragging and touching.
- According to the [roadmap](docs/ROTEIRO.md), the 42 places were tested on a virtual screen in version 0.3.0.
- [The GitHub workflow](.github/workflows/lancar.yml) publishes a release when `main` receives a new version number, with the `.kwinscript` package and the notes of the changelog.
- Every hour, [atualizar.py](kwin/contents/atualizar.py) reads the current version. If there is a newer one, it checks the SHA-256 and the version inside the package, and only then replaces the folder. If something does not match, nothing changes.

## Privacy and security

- There is no account, telemetry or usage data in the code.
- **What goes to the network:** the hourly read of a small file on GitHub Pages, and the download of the package from GitHub when there is a new version. `./instalar.sh desligar` turns off the script and the timer.
- **Where it writes:** the home folder (`~/.local/share`, `~/.config`). It never asks for root.
- The thumbnails are drawn by KWin on the screen. The script does not save or send them.
- The page of the settings program is served only inside its window, with a content policy, and does not open other addresses. The values it saves are checked one by one.

## Known limits

- It works only on KDE Plasma 6 on Wayland. GNOME, X11, Hyprland and Sway are in the roadmap.
- There are no rpm, deb or Arch packages yet. The installation is by `git clone`.
- The settings program needs GTK 3 and WebKitGTK. Without them it shows a warning, and the snapping goes on working.
- The keyboard is not used: KWin does not deliver it to the windows of a script, so the grid of thumbnails closes by the X or by a click outside.
- The input scenarios are run by hand, and part of the support files they use is not in the repository. The release workflow does not run tests.
- The roadmap still lists touch on a real screen as something to be tested.

## License and credits

- TuxGrid: [GPL-3.0-or-later](LICENSE), © Leandro Ramos.
- Used from the system, not distributed here: KWin, Qt, Kirigami, Python, PyGObject, GTK and WebKitGTK.
- Font of the website: Overpass, [SIL Open Font License 1.1](docs/fontes).
