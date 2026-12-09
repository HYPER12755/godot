---
name: studio-addon-policy
description: Use when deciding whether to install, replace, remove or upgrade a Godot addon/plugin in this project. Covers the existing addon registry, licence and compatibility checks, plugin.cfg registration, verification and removal.
---

# Studio Addon Policy

`studio/docs/addon-manifest.json` is the curated per-category source of truth; use `tools/provision-addons.py` and the `addon-provisioner` skill to install or upgrade addons. Manual edits to `project.godot` are only for troubleshooting.

## Existing registry

| Addon | Purpose |
|-------|---------|
| godot-mcp | editor/runtime bridge for agent tooling |
| terrain_3d | large terrain rendering and authoring |
| zylann.hterrain | alternative terrain stack — do not enable alongside terrain_3d |
| proton_scatter | scatter/procedural placement |
| simplegrasstextured | grass rendering helper |
| terrabrush | terrain painting |
| nakama_godot | Nakama client SDK, vendored directory |
| mod_loader (GodotModLoader v7.0.1) | runtime ZIP mods, export hooks, profiles; source clone in `addons/godot-mod-loader/` with `.gdignore` |
| godot_agent_cli (GDLI) | terminal playtesting: inspect, click, screenshot, traces; core enabled |
| gdli_evolution | autonomous improvement proposals; installed but disabled until owner approves |
| discord_social_sdk v5.0.3 | Discord GDExtension: rich presence, lobbies, voice, DMs; source clone in `addons/discord-social-sdk/` with `.gdignore` |

Enable only what the current game uses. Disabled addons still cost nothing at runtime but can clutter the editor.

## Decision test — all must pass

1. It solves a real problem in the current game, not a hypothetical one.
2. Licence is compatible with commercial sale and recorded in `studio/docs/`.
3. Supports Godot 4.7.2 and the target platforms; no 3.x code.
4. Maintained: recent commits, open issues answered, no abandoned critical bug.
5. Runtime cost is measured: draw calls, memory, startup time, export size.
6. No duplicate addon already covers the need.
7. Source is inspectable; no obfuscated binaries without a clear licence.
8. You can remove it cleanly if the feature is cut.

If any test fails, build a small in-project solution or ask the owner.

## Install and register

```text
addons/<name>/            copy files here; this is an independent monorepo with no nested repos
project.godot             [editor_plugins] enabled=PackedStringArray("res://addons/<name>/plugin.cfg", ...)
```

After install: open the editor once, reimport, run the smoke test, open the main scene in a windowed run, check logs for new errors, then record the addon in the registry and licence doc. Never enable an addon and walk away without verification.

## Upgrade

Read the changelog first. Upgrade in a single isolated step: copy/clone new version, reopen editor, run smoke test, run one scene, compare logs. Roll back by restoring the previous folder if anything regresses.

## Remove

Disable in `project.godot`, delete the addon folder, re-run smoke test and a windowed scene. Check for leftover references in scripts, scenes and docs. Never delete vendored source the owner still wants.
