---
name: project-bootstrap
description: Use when starting a new game from this template: renaming the project, setting the first scene, configuring input/autoloads/export, preparing empty asset folders, wiring the Rust extension, and reaching a first verified vertical slice.
---

# Project Bootstrap

## 1. Decide before editing

Ask the owner for: game title, one-sentence hook, target platform, price range, intended length, art style, primary input, and whether networking is required. Write the answers into `studio/docs/` before code.

## 2. Rename the project identity

- `project.godot`: `config/name`, `run/main_scene`, `config/icon` once an icon exists.
- `gametemplate.gdextension` and the Rust crate names only if the game needs its own native module; keep them generic otherwise.
- `export_presets.cfg`: export filenames, Android package name, app name, version.
- `README.md`, `AGENTS.md`, `opencode.json` MCP project path if the folder is renamed.
- `.gitmodules` only if nested repos change.

Never rename the folder or remote without explicit owner confirmation.

## 3. First playable loop

1. Put one greybox level in `scenes/levels/prototype/`.
2. Use `scripts/gameplay/PlayerController.gd` as the character; set `scenes/main.tscn` as entry.
3. Wire `EventBus` events; register shared systems in `ServiceLocator` through `GameRoot`.
4. Add one interactable and one HUD element. No store, no saves, no menus yet.
5. Run windowed Godot, capture a screenshot, and confirm movement, jump, collision and HUD.
6. Only then add `scenes/ui/main_menu.tscn` navigation.

## 4. Assets

`assets/` is empty by design. Add folders only for real content and record source/licence for every file. Use `create-game-assets`, `art-bible` and `asset-spec` from `.agents/skills/`. Never put reference screenshots, temp exports or tool logs into `assets/`.

## 5. Native and server layers

- Rust stays generic until profiling proves a hot path. See `rust-gdextension`.
- Nakama stays under `studio/server/nakama/`. See `money-release` before exposing it publicly.
- Add addons one at a time under `studio-addon-policy`.

## 6. First verification gate

```bash
DISPLAY=:1 /data/home/godot/Godot_v4.7.2-stable_linux.x86_64 \
  --path /data/home/MoonDrive --rendering-driver opengl3 --audio-driver Dummy \
  res://scripts/TestRunner.tscn
```

Expect `Template smoke test: PASS` and exit 0. Then run `res://scenes/main.tscn` windowed and capture a screenshot. Do not consider bootstrap complete until both pass and the tree still matches the documented structure.
