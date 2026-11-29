# CLAUDE.md — omahours

Omarchy bar plugin "Omahours" (Quickshell/QML). Public repository: nothing private goes in here, no paths, names or data from a personal machine. Everything is in English.

- Plugin files sit in the repository root (`manifest.json`, `Panel.qml`, `Model.js`, `i18n/`), as the Omarchy marketplace requires. No symlinks inside the folder: `omarchy plugin validate` rejects them.
- All interface text goes through `i18n/en.json`.
- Logic belongs in `Model.js` (no QML) and gets a case in `tests/`. Before and after every change: `node tests/model.test.js && node tests/model-extreme.test.js && omarchy plugin validate .`
- The data file must never be overwritten unless it was read completely (`Model.check`). Do not weaken this lock.
- Show any text from files or input with `textFormat: Text.PlainText`.
- No network access, no privilege escalation, no services: the marketplace security check flags even a mention of such commands in the README or code.
- On a running desktop, prefer IPC (`omarchy-shell omahours status`, `open`, `close`) and screenshots. Injected clicks or key presses and opening windows for a test are allowed, keys and focus land in whatever window is active, so open the target (e.g. the panel via IPC) first. Opening the panel also takes keyboard focus for a moment.
- After code changes run `omarchy restart shell`; a plain reload keeps the old version running.
- `todo/` holds private notes and is ignored by Git; nothing from it belongs in public files.
- Every release gets a Git tag `vX.Y.Z` matching `version` in `manifest.json` and the heading in `CHANGELOG.md`.

## Preview image (`preview.png`)

- Four tiles in a 2×2 grid: Tokyo Night, Catppuccin, Gruvbox, Catppuccin Latte (at least one light theme).
- Demo data, never real projects: "AI slop coding" 23m (last used, running), "Ricing Hyprland" 22h2m, "Endless Zoom Calls" 42h13m, "Doomscrolling" 40m. The timer is always running, so the bar and the first row are green, never the paused red.
- Point the `dataFile` setting at a demo file outside the repository, start it with `omarchy-shell omahours toggle`, open the panel with `omarchy-shell omahours open`.
- Empty workspace (no windows behind the panel), bar with the theme's own background (no transparent-bar override), panel opened from the bar.
- Crop: the bar section with the timer on top, about 15 logical px of space left, right and below the panel.
- Afterwards restore the theme, workspace and every setting changed for the shot.

