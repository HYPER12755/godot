---
name: quality-defaults
description: Use when changing engine, gameplay or transport defaults in this template. Documents the tuned values (120 FPS/physics, snappy movement, delta compression, protobuf realtime) and the verification gate.
---

# Quality Defaults

Source of truth: `studio/docs/quality-defaults.md`. Do not tune values ad hoc; update the doc in the same change.

## Current targets

- Godot: 120 FPS cap, 120 Hz physics, MSAA 3D quality 2, compressed texture imports.
- Player: move 7.0, sprint 1.8, jump 6.0, gravity 22.0, turn 12.0 — snappy action/offroad feel.
- Realtime: Nakama protobuf by default; patched Godot client uses binary codec.
- FastPath: `delta_compression = true`, server workers = 1 (sharding was slower in the battle test).

## Rules

- Every default change needs a measured reason: smoke test, windowed play session or benchmark, with numbers recorded.
- Never trade visual or physics quality for FPS without profiling first.
- Keep `scripts/tests/TemplateSmokeTest.gd` green after any engine setting change.
- For network tuning, rerun `tools/loadtest` with `-mutate 8` and compare against `studio/docs/fastpath-bench-results.md`.
