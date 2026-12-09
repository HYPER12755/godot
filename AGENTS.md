# Agent Instructions

FIRST ACTION IN EVERY SESSION: call the `skill` tool with `{"name":"studio-os"}` before any other tool or response. Then follow that skill as the operating system for the whole session.

This is a general game project template: Godot 4.7.2, Rust GDExtension, Nakama server.

## Rules

- Keep GDScript statically typed where practical.
- Add new systems as separate files under `scripts/<domain>/` with a single responsibility.
- Emit cross-system events through `EventBus`; look up shared services through `ServiceLocator`.
- Keep Rust ports ultra-modular: one file per part, `mod.rs` declarations, no stubs.
- Validate Rust changes with `cargo check`, `cargo test` and `cargo clippy`.
- Never commit secrets, tokens, generated caches, or build artifacts.
- Do not edit files under `nakama/` or `addons/nakama_godot/` unless working on those upstream forks.

## Agent skills

Master operating skills live in `.opencode/skills/` (studio-os, learn, rust-gdextension, rust-porting-gate, studio-addon-policy, studio-online-research, money-release, project-bootstrap, godot-mod-loader, godot-rust-docs, gdli-setup, six gdli-* skills, discord-social-sdk). Game-dev domain skills live in `.agents/skills/`: enumerate them all, load `router` first, then load ALL relevant game-dev skills for the task. Never work from memory of a skill. Config changes require restarting opencode.

The caveman voice skills are opt-in — activate only when the user asks for caveman mode; attribution in `studio/docs/skill-attributions.md`.

Independent monorepo: all vendored source is tracked directly; never reintroduce nested git repos or submodules.

Addons are curated per category in `studio/docs/addon-manifest.json`; install or upgrade them with `python3 tools/provision-addons.py` and the `addon-provisioner` skill, not by hand.

Hard-won discoveries are permanent: use the `learn` skill and keep `studio/docs/LEARNINGS.md` synced to this file, `plan.md`, `README.md` and `studio/docs/`. See LEARNINGS.md L-0001 (ModLoader autoload order), L-0003 (editor import for new class_name scripts), L-0005 (editor service regenerates `.godot`).

## Useful commands

```bash
/data/home/godot/Godot_v4.7.2-stable_linux.x86_64 --path . res://scenes/main.tscn
DISPLAY=:1 /data/home/godot/Godot_v4.7.2-stable_linux.x86_64 --path . --editor
cd studio/packages/rust-core && cargo check && cargo test
studio/tools/dev-nakama.sh
```
