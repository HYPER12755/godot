# Game Template

Production-ready monorepo template for building games with Godot 4.7.2, a Rust GDExtension, and a Nakama game server.

## Stack

- Godot 4.7.2 stable (Forward Plus desktop, Compatibility mobile)
- Rust GDExtension workspace with modular crates
- Nakama server source in `studio/server/nakama/` (customizable fork)
- Nakama Godot client in `addons/nakama_godot/`
- Godot MCP plugin, Terrain3D, and other editor addons in `addons/`
- Agent skills in `.agents/skills/` and `.agents/opencode/skills/`

## Layout

- `scenes/` — main scene and UI scenes
- `scripts/core/` — EventBus, ServiceLocator, GameRoot
- `scripts/gameplay/` — player controller and gameplay systems
- `scripts/ui/` — HUD, menus
- `scripts/net/` — Nakama HTTP client
- `assets/` — empty typed asset folders
- `studio/packages/rust-core/` — Rust workspace
- `studio/server/nakama/` — Nakama server source (standalone git repo)
- `addons/` — Godot plugins including the Nakama Godot client
- `studio/docs/` — architecture, design, multiplayer, physics, API docs
- `tools/`, `infra/`, `.github/workflows/` — build, deploy and CI

## Run

```bash
DISPLAY=:1 /data/home/godot/Godot_v4.7.2-stable_linux.x86_64 --path . --editor
/data/home/godot/Godot_v4.7.2-stable_linux.x86_64 --path . res://scenes/main.tscn
```

## Build Rust

The compiled `binaries/**/*.so` files are generated and gitignored. Run the build script once after cloning, before opening the project:

```bash
tools/build-gdextension.sh
```

Manual equivalent:

```bash
cd studio/packages/rust-core
cargo check
cargo build --release
cp target/release/libgametemplate.so /data/home/MoonDrive/binaries/linux/x86_64/
```

## Start Nakama

```bash
studio/tools/dev-nakama.sh
```

## Agent skills

`.opencode/skills/` holds the operating system for solo studio work: `studio-os` (load first), `learn`, `rust-gdextension`, `rust-porting-gate`, `studio-addon-policy`, `studio-online-research`, `money-release`, `project-bootstrap`, `godot-mod-loader`, `godot-rust-docs` (full markdown rip of https://godot-rust.github.io/ and its book at https://godot-rust.github.io/book/index.html), `gdli-setup` plus six `gdli-*` workflow skills, `discord-social-sdk`. GDLI is installed globally and in-project (`gdli status`, `gdli inspect --ui`, `gdli screenshot`); Evolution stays disabled until approved. Discord Social SDK v5.0.3 was installed from its release zip because the source build needs the proprietary Discord SDK. `.agents/skills/` holds 159 engine, genre, art, audio, level, QA and production skills; agents must load all relevant ones via `router`, not rely on memory. `.opencode/agents/studio.md` is the default primary agent and force-loads `studio-os`. Discoveries are preserved in `studio/docs/LEARNINGS.md`. This is an independent monorepo: vendored server/client source is tracked directly, with no git submodules.

Addons are curated per category in `studio/docs/addon-manifest.json` and installed by `python3 tools/provision-addons.py` (see the `addon-provisioner` skill). Our own low-latency UDP stack is `studio/server/fastpath/` with the Godot client `addons/fastpath/FastPathClient.gd` (see `fastpath-server`). Restart opencode after config changes. The opt-in caveman skill set (22 skills from JuliusBrussee/caveman, Apache 2.0) is in `.opencode/skills/`; see `studio/docs/skill-attributions.md`.

## Tests

Open `scripts/TestRunner.tscn` in Godot and run it. CI checks are in `.github/workflows/ci.yml`.
