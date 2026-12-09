---
name: addon-provisioner
description: Use when installing, upgrading or auditing Godot addons from the curated per-category manifest. Covers tools/provision-addons.py, registry/release/github sources, plugin and gdextension registration, and the rule that GDLI uses this project's skills.
---

# Addon Provisioner

`studio/docs/addon-manifest.json` is the single source of truth for which addons belong in this template, grouped by category. `tools/provision-addons.py` downloads and registers them automatically.

## Categories already filtered

- Sound: no third-party addon. Godot AudioServer + `scripts/AudioManager.gd` + audio skills.
- Terrain/world: Terrain3D.
- Testing/QA: GDLI + gdUnit4.
- AI/behaviour: LimboAI.
- Dialogue/narrative: Dialogic.
- Modding: GodotModLoader.
- Network/social: Nakama Godot client + Discord Social SDK.
- Agent tooling: Godot MCP + GDLI.
- UI, save, localization, VFX, physics: built-in systems + skills; no addon.

Do not add a plugin outside this map without updating the manifest and getting owner approval for licence, size and platform support.

## Commands

```bash
python3 tools/provision-addons.py --list
python3 tools/provision-addons.py
python3 tools/provision-addons.py --only gdunit4
python3 tools/provision-addons.py --force --only dialogic
python3 tools/provision-addons.py --dry-run
```

Sources: `registry` uses the official Godot Asset Library API (`asset_id` → `download_url`), `release` uses the latest GitHub release asset matching `asset_pattern`, `github` clones a pinned ref with submodules, `local` means already provided by another path. Network calls bypass the machine proxy. Downloaded copies are vendored files, not submodules.

## Registration

The script copies only the target addon folder into `addons/`, appends missing `plugin.cfg` paths to `[editor_plugins]`, adds `.gdextension` entries to `[gdextension]`, and skips targets that already contain files unless `--force`. For GDLI it copies bundled skills into `.opencode/skills/` and removes the addon's own `skills/` folder so agents always use this project's skill set.

## Verification gate

After provisioning: run one windowed editor import (`--editor --quit`), then `res://scripts/TestRunner.tscn`; expect `Template smoke test: PASS` and no script/gdextension errors. A new plugin that breaks either check must be disabled or rolled back before the task is called done.
