# Changelog

## 1.2.2 (2026-12-05)

README: a keyboard shortcuts section with two global bindings (start or pause, open the list) next to the panel keys, and shorter text without upgrade and contributor notes. New demo GIF with the cursor visible on every click, ending on the paused time. No change to the plugin.

## 1.2.1 (2026-11-29)

Project notes for contributors (`CLAUDE.md`) trimmed; no change to the plugin.

## 1.2.0 (2026-11-29)

The panel follows the Omarchy language, with 19 translations besides English (keys and the time syntax stay English). The settings show the data file's path; a click opens its folder in the file manager. In the settings, a back arrow replaces the gear. New installs store their times in `~/.local/share/omahours/omahours.json`; an existing `projects.json` in that folder keeps being used. Listing and README no longer name a specific sync service. Keys in the README are shown as keys.

## 1.1.1 (2026-11-29)

Listing description with more detail: theme adaptation, fixing a forgotten timer with `+22m`, keyboard shortcuts, pause on lock as an option, the plain JSON file. Preview with four clearly different fonts and themes, and a demo GIF in the README.

## 1.1.0 (2026-11-29)

The panel list shows seconds; the bar stays at minutes. In the panel, the time shown in the bar has the bar's color. The name field of a new project shows a dimmed "Title". When editing, the time field puts the cursor behind the current time, so a change is typed next to it ("31h15m+22m"). Running green and paused red adjust to the theme so they stay readable, also on light themes. Times in the bar and the list use the digits of the Omarchy language. New README opening, preview with four themes, and a thank-you to Billing Timer. New IPC methods `open` and `close`. The default data folder and file are readable only by the user (0700/0600), also for files created by 1.0.0.

## 1.0.0 (2026-11-28)

First version: bar widget with project list, start and pause, inline editing with time input (`2h22m`, `+2h22m`, `-90m`, `0`), delete with confirmation, keyboard control, automatic pause on lock and suspend, heartbeat for power loss, configurable data file, read-only protection for unreadable data files. Settings behind a gear in the panel (`s`): pause on lock/suspend, which resumes the project afterwards if it was running, and a colored or neutral timer in the bar. The panel grows with the longest name up to the Omarchy panel width; longer names wrap. The data file uses the keys `version`, `last` and `projects` (`name`, `ms`, `since`); a file with any other field is opened read-only. The default data folder and file are readable only by the user (0700/0600), also for files created before.
