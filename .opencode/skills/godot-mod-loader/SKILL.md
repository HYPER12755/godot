---
name: godot-mod-loader
description: Use when working with the GodotModLoader addon in this project: autoload order, export hooks, mod manifest fields, load order, mod sources, profiles, testing and troubleshooting. Trigger on mod, mod loader, workshop, thunderstore or gml.
---

# Godot Mod Loader

Upstream: https://github.com/GodotModding/godot-mod-loader (v7.0.1-14-g2fbf7b0, CC0). Wiki linked from the repo: https://wiki.godotmodding.com/. The cloned source lives in `addons/godot-mod-loader/` with a `.gdignore` so Godot does not import its own demo project; the installed plugin is `addons/mod_loader/` plus its `JSON_Schema_Validator` dependency.

## Installed configuration

`project.godot` must contain, in this exact order:

```text
[autoload]
ModLoaderStore="*res://addons/mod_loader/mod_loader_store.gd"
ModLoader="*res://addons/mod_loader/mod_loader.gd"
EventBus="*res://scripts/core/EventBus.gd"
ServiceLocator="*res://scripts/core/ServiceLocator.gd"
godot_mcp_runtime="res://addons/godot-mcp/runtime_bridge.gd"

[editor_plugins]
enabled=PackedStringArray("res://addons/godot-mcp/plugin.cfg", "res://addons/terrain_3d/plugin.cfg", "res://addons/mod_loader/_export_plugin/plugin.cfg")
```

The addon asserts autoload positions 1 and 2 (see `LEARNINGS.md L-0001`). After adding or upgrading it, run one windowed editor import to rebuild the class-name cache (`LEARNINGS.md L-0003`), then run the smoke test.

## What it does

- Loads ZIP mods at runtime without shipping vanilla files.
- Patches existing scripts, scenes and resources through hooks inserted by the export plugin.
- Supports mod metadata, compatibility checks, dependencies, incompatibilities, and `load_before`/`load_after` ordering.
- Provides per-mod configs, profiles, unified logging and options.
- Sources: Steam Workshop, Thunderstore, and a local `mods/` folder.
- Supports Windows, macOS, Linux, Android and iOS.

## Mod manifest essentials

Each mod is a zip with a root folder whose name equals `mod_id`. `addons/mod_loader/resources/mod_manifest.gd` parses and validates the manifest. Key fields: `mod_id`, `name`, `version_number`, `description`, `author`, `dependencies`, `optional_dependency`, `incompatibility`, `load_before`, `load_after`, `compatible_mod_loader_version`, and game version compatibility. Versions are semver. Validate every field with the JSON schema validator before shipping a mod.

## Making the game moddable

1. Enable `_export_plugin/plugin.cfg`; it inserts static hooks into scripts at export time.
2. Expose stable script/resource paths; renaming them breaks existing mods.
3. Define a game version string and keep it in mod compatibility checks.
4. Add `ModLoader.get_mod_log()`/`ModLoaderLog` usage for mod diagnostics rather than ad-hoc prints.
5. Test with a trivial local ZIP mod that changes one string in a script and one scene node.
6. Test disabled mods leave no trace, then test load order with two mods that share a hook.

## Troubleshooting

- Autoload assertion: fix positions 1 and 2, never reorder EventBus ahead of them.
- `Could not find type Mod...` in a direct run: run the editor once with `--editor --quit`.
- Hooks not applying in export: confirm the export plugin is enabled and re-export from a clean `.godot`.
- Mod not discovered: folder name must equal `mod_id`; check zip root layout and semver.
- Logging: read ModLoaderStore/ModLoader signals and the unified log, not raw stdout.

## Rules

- Never commit mod ZIPs with third-party art unless the licence is recorded.
- Never let mods touch secrets, save files outside their own folder, or the extension binary.
- Upgrade the upstream source in one isolated step; run editor import, smoke test and a windowed scene afterwards.
- Use `studio-online-research` for wiki details; do not guess manifest fields from memory.
