# Changelog

This project follows [semantic versioning](https://semver.org).

## 0.5.4 (2027-01-01)

- **Only the layout right under the pointer, or the finger, lights up.** Past the cards, upward included, the window is free again: it goes back to its size while you still hold it, and stays where you let go, such as at the very top, to be resized. The panel stays in sight in the meantime.
- The panel comes down a little lower, so there is room above it to leave a window at the top of the screen.

## 0.5.3 (2026-12-31)

- A heart in the program opens the page to support the project, for whoever wishes to. After two weeks of use it asks once, and never again.

## 0.5.2 (2026-12-31)

- **With the finger, the layout that lights up is the one under the finger**, wherever the window was held. Before, the panel followed the middle of the title bar.

## 0.5.1 (2026-12-31)

- With the finger, the small window that follows it in the panel stays still when the finger stops.

## 0.5.0 (2026-12-31)

- **The border shows a handle.** With the pointer on it, a thin line lights up between two windows and opens in the middle around three dots, on the color of the windows. Hold and drag anywhere on it, the dots too, to resize. Click the dots for the actions, in a panel that follows the border: on an upright one it stands up, with **Swap sides**, **Split in half** and **Rotate**; on a lying one it lies down, and the swap is between top and bottom.
- **Where four windows meet** the handle is a star, with a dot for each point, shows up with the borders that reach it, and swaps the sides, top and bottom, or diagonally, all four at once. Dragging that point resizes them all.
- **The panels of the borders dress as the windows**: color, opacity, border, corners and glass follow the mode in use in TuxStyle, live. The cards in them stay whole, in the two colors of the icons. In the program, **Borders** turns this off and gives them a look of their own.
- **Borders with the finger.** On a touch screen the line between two windows is now easy to grab, and the dots stay there, faint, to be found.

## 0.4.0 (2026-12-30)

- **New name: TuxGrid** (it was TuxTiles). The installer takes the old one away and keeps what you adjusted.
- **A program of its own**, in the start menu: every layout at a glance, and a live preview of the panel.
- **Choose the layouts** that show up in the panel, and the size of the cards.
- **Your colors.** Ground, border, opacity, thickness and curve of the panel, the cards, the inner cards, the selected one, the destination and the window that fills what is left. Changes take effect right away, with undo.
- **Glass.** What is behind the panel, the destination and the filling window can be softly blurred, each with its own strength.
- In 18 languages, following the system.

## 0.3.0 (2026-12-30)

- **Shared borders.** Snapped windows stick together: drag the border of one and every window on that line follows, sideways, up and down, or both from the corner. Side by side windows that end on the same line move that edge together too. Grab the border **near its ends** to resize only that window. It stops when a window reaches its smallest size.
- **Fills what is left.** With the left window at 60%, the next one snapped on the right takes the remaining 40%.
- **Five more layouts:** one third and two, two and one, wide sides with a narrow center, two over one and one over two. The panel is a little more compact.
- **Mixing layouts works.** Snap a window from another layout and the ones already there shrink to make room, instead of ending up underneath.
- **Fills the layout with you.** After you drop a window, each place left shows your other windows as thumbnails. Click one and it goes there, then the next place opens, until the layout is full. A click outside the thumbnails, or the X, stops it.
- An edge dropped close to the line of a neighbour sticks to it.
- An update now takes effect right away, without signing out (from this version on).

## 0.2.1 (2026-12-29)

- Looks for a new version **every hour** instead of once a day.
- The updater now comes inside the package, so it gets updated too.

## 0.2.0 (2026-12-29)

- **New name: TuxTiles** (it was TuxSnap while in development). The installer takes the old one away.
- **New icon:** windows laid out as the letter T.
- **Updates itself.** Once a day it looks for a new version on GitHub, checks the file (SHA-256) and installs it.
- A `.kwinscript` package, made by `empacotar.py`; `./instalar.sh remover` uninstalls.

## 0.1.1 (2026-12-29)

- **Works with a finger.** KWin does not tell scripts where a touch is, so the point follows the window itself (the middle of its title bar); with the panel open it moves 1.6 times what the finger moves, to reach both ends.
- The installer no longer needs `qdbus`: it talks to KWin through `busctl`.

## 0.1.0 (2026-12-29)

First version, for KDE Plasma 6 on Wayland.

- Drag a window and a line shows up at the top of the screen. Near it, a panel with nine layouts comes down.
- The window turns into a thumbnail under the pointer, the place under it lights up and a shadow shows where the window will go. Let go and it snaps there.
- Drag a snapped window out and it gets back the size it had before.
- Several monitors: the panel opens on the monitor under the pointer.
- The layouts live in `nucleo/divisoes.json`, one file for every desktop to come.
