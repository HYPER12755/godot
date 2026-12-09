---
name: rust-gdextension
description: Use when working on the Rust side of this Godot 4.7.2 project: gdextension manifest, godot-rust 0.5.6 classes, cargo build, copying libgametemplate.so, cargo check/test/clippy, and deciding when a system should be Rust instead of GDScript.
---

# Rust GDExtension

Read the `godot-rust-docs` skill first for the complete official godot-rust reference ripped from https://godot-rust.github.io/ and https://godot-rust.github.io/book/index.html. Do not guess API details from memory when the local mirror has the page.

## Layout

```text
studio/packages/rust-core/
├── Cargo.toml            workspace: src/core + src/gdext
├── .cargo/config.toml    clang + mold + sccache
└── src/
    ├── core/             pure Rust helpers, no Godot dependency
    └── gdext/            godot = "0.5.6", cdylib + rlib
```

Godot loads `res://gametemplate.gdextension`, which points to `res://binaries/linux/x86_64/libgametemplate.so` and `res://binaries/android/arm64/libgametemplate.so`. The manifest entry symbol is `gdext_rust_init` and compatibility minimum is 4.7.

## Commands

```bash
cd /data/home/MoonDrive/studio/packages/rust-core
CARGO_HOME=/opt/rust/cargo cargo check --workspace
CARGO_HOME=/opt/rust/cargo cargo test --workspace
CARGO_HOME=/opt/rust/cargo cargo clippy --all-targets -- -D warnings
CARGO_HOME=/opt/rust/cargo cargo build --release
cp target/release/libgametemplate.so /data/home/MoonDrive/binaries/linux/x86_64/libgametemplate.so
```

Network operations must bypass the proxy:

```bash
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u all_proxy -u ALL_PROXY \
  git -c http.proxy= -c https.proxy= clone <url>
```

## Minimal class pattern

```rust
use godot::prelude::*;

#[derive(GodotClass)]
#[class(init, base = Node3D)]
pub struct TemplateNode {
    base: Base<Node3D>,
}

#[godot_api]
impl TemplateNode {
    #[func]
    fn smooth(&self, from: f32, to: f32, t: f32) -> f32 {
        from + (to - from) * t.clamp(0.0, 1.0)
    }
}

struct TemplateExtension;

#[gdextension(entry_symbol = gdext_rust_init)]
unsafe impl godot::init::ExtensionLibrary for TemplateExtension {}
```

Register `#[func]` methods for GDScript access. Keep exported APIs small and stable; GDScript is the glue layer.

## When to use Rust

Use Rust for: physics loops, pathfinding, large world streaming, procedural generation, save/load serialization, deterministic simulation,image-processing pipelines and anything profiled as hot. Keep in GDScript: UI, scene wiring, design-tunable values, small glue, rapid iteration.

Never move code to Rust because it "sounds faster". Profile first, then port one unit at a time through `rust-porting-gate`.

## Rules

- One file per part with `mod.rs` declarations; no single-file dumps, no stubs.
- Every public unit has tests and recorded behavior.
- No game-specific code from the previous project; this is a clean template.
- Never commit `target/`, `Cargo.lock` for libraries, or generated bindings.
- After changing exported APIs, rebuild, copy the `.so`, and reopen a windowed Godot scene to confirm the extension loads.
- Never delete `binaries/` unless you are replacing it with a rebuilt library in the same step.
