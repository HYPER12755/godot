# MoonGodot Nakama Server Patch — moon-godot-1.0.0

Base: `heroiclabs/nakama` commit `0425901138d6e47a171dcca1350124270fd33d28` (v3.42.0-18-g04259011).
Patch version: `moon-godot-1.0.0`.

## Changes

1. `server/socket_ws.go`: when a client connects without an explicit `format` parameter, the session now defaults to `SessionFormatProtobuf` instead of `SessionFormatJson`. Explicit `format=json` and `format=protobuf` remain supported.
2. `tools/codecbench/`: added a standalone Go benchmark harness comparing protojson and protobuf marshalling/round trips on a realistic `rtapi.Envelope`.
3. `MOONGODOT_PATCHES.md` (this file): patch version and upgrade notes.

## Why

Nakama already implements binary protobuf framing. The expensive JSON path was only the default. Our game clients always speak protobuf, so making it the default removes serialization cost and allocations without inventing a new protocol.

## Upgrade procedure

1. Fetch upstream changes into the vendored directory and re-apply the `moon-godot-1.0.0` patch.
2. Re-apply the `socket_ws.go` format-default change.
3. Copy `tools/codecbench/` if it was removed.
4. Run `go test -bench . -benchtime=2s -benchmem` and compare with `studio/docs/nakama-bench-results.md`.
5. Update the base commit in this file and commit with a new `moon-godot-1.X.Y` tag.

## Not included

UDP transport, custom reliable-ordering layer, and 100× latency claims. Those are a protocol redesign, not a patch of the existing WebSocket session path.
