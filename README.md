# Omahours

Time tracking that takes as little room as possible in your [Omarchy](https://omarchy.org) bar ($\color{#4ade80}\texttt{4h37m}$) and is super easy to use.

Right-click starts or pauses, left-click switches projects. If you like, the clock stops while the screen is locked. Your times stay in one small file on your machine: no account, no cloud, nothing sent anywhere.

![Omahours panel](preview.png)

## Features

- The bar shows your last project's time in whole minutes: `40m`, `22h2m`.
- One project runs at a time; starting another pauses the current one.
- Optional: locking the screen or suspending pauses it, and it continues when you're back.
- Green while running, red while paused, readable on every theme, or plain like your other bar icons.
- Every action has a keyboard shortcut.
- Translated into 19 languages; the panel follows your Omarchy language.
- The file is plain JSON. Keep it in any folder you sync, and your times follow you to your other machines.

![Omahours demo: add a project, add time, start, switch, pause](demo.gif)

## Install

```sh
omarchy plugin add https://github.com/duderik/omahours --enable
```

Nothing else to install: Omahours only needs Omarchy.

The widget appears on the right of the bar. To move it:

```sh
omarchy bar move io.github.duderik.omahours --section <section>
```

## Remove

```sh
omarchy plugin remove io.github.duderik.omahours
```

Your projects stay (see Data).

## Panel

Each row: project, time, buttons to start or pause, edit, delete. `+ New` adds a project, the gear opens the settings.

The time field starts with the current time and the cursor behind it. Type `+22m` to get `31h15m+22m`, or clear the field to set a new time. The field accepts:

| Input | Effect |
|---|---|
| `31h15m+22m` | adds 22 minutes |
| `31h15m-90m` | subtracts 90 minutes, not below zero |
| `2h22m`, `1h30`, `90m` in an empty field | sets a new time |
| `0` in an empty field | resets |

Invalid input turns the field red and saves nothing: an empty or duplicate name, an unreadable time, more than 99999h. Names are case-sensitive: `abc` and `ABC` are two projects.

## Keyboard shortcuts

From anywhere, after adding these lines to `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + ALT + P", "Omahours: start or pause", "omarchy-shell omahours toggle")
o.bind("SUPER + ALT + O", "Omahours: project list", "omarchy-shell omahours open")
```

In the panel:

| Key | Action |
|---|---|
| <kbd>j</kbd> <kbd>k</kbd> or <kbd>↑</kbd> <kbd>↓</kbd> | select |
| <kbd>Enter</kbd> <kbd>Space</kbd> | start or pause |
| <kbd>e</kbd> | edit |
| <kbd>d</kbd> <kbd>x</kbd> <kbd>Del</kbd> | delete |
| <kbd>n</kbd> | new project |
| <kbd>s</kbd> | settings |
| <kbd>Esc</kbd> | back or close |

## Settings

Two switches behind the gear, both on by default:

- Pause on lock/suspend: off keeps the timer running. A project you paused yourself never restarts.
- Colored timer: off uses the bar icon color, dimmed while paused.

Below them, the data file's path. Click it to open its folder in your file manager.

The data file is set in the widget's entry in `~/.config/omarchy/shell.json`:

```json
{ "id": "io.github.duderik.omahours", "dataFile": "~/.local/share/omahours/omahours.json" }
```

This is the default; any other path works, for example a folder you sync.

## Data

The file changes only when you start, pause, add, edit or delete, so a synced folder works. Don't track on two machines in the same file at once.

Power loss or a shell crash while a project runs: on the next start, Omahours counts up to the last heartbeat (written every minute to `~/.local/state/omahours/heartbeat`) and pauses the project.

An unreadable data file, after a broken edit or a sync conflict, shows `!` in the bar and the file name in the panel. Omahours won't write to it until it's fixed, so nothing in it is lost.

## Thanks

Omahours is inspired by Billing Timer by Alexander Bialiauski, a wonderfully simple project timer for the macOS menu bar.

## License

MIT, see [LICENSE](LICENSE).
