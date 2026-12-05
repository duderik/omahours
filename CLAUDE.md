# CLAUDE.md — omahours

Omarchy bar plugin "Omahours" (Quickshell/QML). Public repository: nothing private goes in here, no paths, names or data from a personal machine. Everything is in English.

- Plugin files sit in the repository root (`manifest.json`, `Panel.qml`, `Model.js`, `i18n/`), as the Omarchy marketplace requires. No symlinks inside the folder: `omarchy plugin validate` rejects them.
- Before translating, look up Omarchy's own terms in `/usr/share/omarchy/default/i18n/<lang>/{shell,menu,cli,keybindings}.json` and use them as glossary (German: Hibernate is "Ruhezustand", Suspend is "Standby").
- All interface text goes through `i18n/en.json`; every other file in `i18n/` carries the same keys (checked by `tests/i18n.test.js`). Key names (Enter, Esc, shortcuts) and the time syntax (`h`, `m`) stay English.
- Listing and README text: pausing on lock or suspend is a setting, so it is always described as optional.
- Logic belongs in `Model.js` (no QML) and gets a case in `tests/`. Before and after every change: `node tests/model.test.js && node tests/model-extreme.test.js && node tests/i18n.test.js && omarchy plugin validate .`
- The data file must never be overwritten unless it was read completely (`Model.check`). Do not weaken this lock.
- Show any text from files or input with `textFormat: Text.PlainText`.
- No network access, no privilege escalation, no services: the marketplace security check flags even a mention of such commands in the README or code.
- On a running desktop, prefer IPC (`omarchy-shell omahours status`, `open`, `close`) and screenshots. Injected clicks or key presses and opening windows for a test are allowed, keys and focus land in whatever window is active, so open the target (e.g. the panel via IPC) first. Opening the panel also takes keyboard focus for a moment.
- After code changes run `omarchy restart shell`; a plain reload keeps the old version running.
- `todo/` holds private notes and is ignored by Git; nothing from it belongs in public files.
- Every release gets a Git tag `vX.Y.Z` matching `version` in `manifest.json` and the heading in `CHANGELOG.md`.
- After a release push, switch the open marketplace verification request (`[Verify]: Omahours …` in `omacom/omarchy-plugin-marketplace`) to the new version and full commit SHA, and close older open requests as superseded, instead of opening another one. No open request: a new one through the "Plugin verification" form, "Verify and publish a newer upstream commit". Fields: plugin ID `io.github.duderik.omahours`, repo URL, full 40-character SHA. Until a maintainer sets `approved-and-verified`, the old snapshot stays listed and the site shows "Update unverified". Find requests with `gh issue list --repo omacom/omarchy-plugin-marketplace --search omahours --state all`.

## README media (`preview.png`, `demo.gif`)

`scripts/demo-media.sh preview` and `scripts/demo-media.sh video` record both with demo data and restore the desktop afterwards. Its header lists the assumptions (display size, widget position); check the coordinates against one screenshot before a run on another setup. Both take over mouse, keyboard and screen for 1–2 minutes. The raw frames run to several GB in `/tmp` and once got in the way of an Omarchy update: the script deletes its work folder on exit unless `OMAHOURS_MEDIA_DIR` is set; after a run check that nothing is left in `/tmp`.

### Preview image

- Fonts with clearly different shapes, popular ones: coding fonts that share width and stroke (JetBrains Mono, Fira Code, Cascadia Mono, Victor Mono) look the same at bar size (Erik 2026-11-29: "die vier fonts sehen nach wie vor alle fast gleich aus").
- Themes with clearly different colors; two dark blue tiles next to each other are too similar.
- Four tiles in a 2×2 grid, each with its own font: Tokyo Night with JetBrains Mono, Everforest with Monaspace Radon, Gruvbox with IBM Plex Mono (`BlexMono Nerd Font`), Catppuccin Latte with Space Mono (at least one light theme). The panel uses the bar font, which follows the `monospace` entry in `~/.config/fontconfig/fonts.conf`; change that file and run `omarchy restart shell` instead of `omarchy font set`, which also rewrites terminal configs and can send notifications.
- Demo data, never real projects: "AI slop coding" 23m (last used, running), "Ricing Hyprland" 22h2m, "Endless Zoom Calls" 42h13m, "Doomscrolling" 40m. The timer is always running, so the bar and the first row are green, never the paused red.
- Point the `dataFile` setting at a demo file outside the repository, start it with `omarchy-shell omahours toggle`, open the panel with `omarchy-shell omahours open`.
- Empty workspace (no windows behind the panel), bar with the theme's own background (no transparent-bar override), panel opened from the bar.
- Crop: the bar section with the timer on top, about 15 logical px of space left of and below the panel; on the right the crop ends at the screen edge.
- Afterwards restore the theme, workspace and every setting changed for the shot.

### Demo GIF

- One GIF below the feature list, no MP4: GitHub plays the GIF inline and loops it. About 700 px wide, 15 fps, around 1 MB, 25–30 s.
- Same demo data and theme rules as the preview; Tokyo Night with the default font.
- Content, in this order: open the list from the bar, create "Fanboying", edit that same new row with `+22m`, start it and let the seconds run for 3 s, switch back to "AI slop coding" for 3 s, pause it, close the list. The video starts green (running) and ends on the red paused time in the bar, so both states show. Confirm with the check icon, not Enter: the cursor moves to it and waits 500 ms first, so viewers see what saves (Erik 2026-11-29). No fast-forward.
- The cursor must be visible when something is clicked. Hyprland hides it on every key press, which is fine while typing; after a key that stands for a click the script nudges the cursor by 1 px, which brings it back. Frames come from `grim -c`; `wf-recorder` leaves the cursor out and `gpu-screen-recorder` does not start on Apple Silicon. Real clicks cannot be injected; moving the cursor does not select a panel row either, so keys (`n`, `e`, `j`, `k`, Enter) do the work while the cursor shows where. Hover over the bar timer brings up a tooltip after a moment, so the cursor leaves the bar right after the last click.

