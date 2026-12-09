# Quality Defaults

Defaults changed to match a low-latency action/offroad target. Values live in `project.godot`, gameplay scripts and the FastPath client/server.

| Setting | Old | New | Reason |
|---|---:|---:|---|
| `application/run/max_fps` | unlimited | 120 | Stable frame pacing, avoids llvmpipe spikes and wasted CPU |
| `physics/common/physics_ticks_per_second` | 60 | 120 | Input/movement fidelity for action driving and FPS-style control |
| `PlayerController.move_speed` | 6.0 | 7.0 | Snappier on-foot movement |
| `PlayerController.sprint_multiplier` | 1.6 | 1.8 | Meaningful sprint |
| `PlayerController.jump_velocity` | 5.0 | 6.0 | Higher, more readable jump |
| `PlayerController.gravity` | 9.8 | 22.0 | Faster fall, less floaty feel |
| `PlayerController.rotation_speed` | 10.0 hardcoded | 12.0 exported | Tunable turn response |
| `FastPathClient.delta_compression` | n/a | true | Sends only changed bytes after baseline |
| FastPath server workers | 1 | 1 | 4 workers were slower in the battle test due to map contention |
| Nakama realtime format | JSON | protobuf | Server default and patched Godot client both use binary |

## Render quality

`project.godot` retains MSAA 3D quality 2, S3TC/BPTC and ETC2/ASTC import compression, and mobile Compatibility rendering. Do not lower these without a measured FPS gain.

## Verification gate

After changing any default, run `res://scripts/TestRunner.tscn` and one windowed play session. For network defaults, rerun the FastPath battle test and record numbers in `studio/docs/fastpath-bench-results.md`.
