---
name: nakama-realtime-fastpath
description: Use for Nakama realtime work in this project: protobuf-default server patch, patched Godot client binary codec, supported message subset, benchmark results and upgrade procedure. Trigger on nakama, realtime latency, protobuf, binary socket, match data, stream data.
---

# Nakama Realtime Fastpath

Our self-contained Nakama stack uses binary protobuf instead of JSON for realtime. Server fork version `moon-godot-1.0.0` (base v3.42.0-18), client fork version `moon-godot-1.0.0` (base v2.1.0-111). Both are vendored directories patched as `moon-godot-1.0.0`.

## What changed

- Server `server/socket_ws.go`: missing `format` now defaults to protobuf; explicit `json`/`protobuf` still honoured.
- Client `addons/nakama_godot/addons/com.heroiclabs.nakama/utils/NakamaBinaryCodec.gd`: minimal protobuf codec for `Envelope`, `MatchData`, `MatchDataSend`, `StreamData`, `Stream`, `Error`.
- Client `socket/NakamaSocket.gd`: `use_protobuf = true`, connects with `&format=protobuf`, encodes supported outbound messages in binary, decodes binary inbound envelopes; unsupported message types fall back to JSON.
- Benchmark harness: `studio/server/nakama/tools/codecbench/`.

## Measured result

JSON marshal ~2.6–2.75 µs / 2088 B / 29 allocs; protobuf ~0.44–0.48 µs / 320 B / 1 alloc — about 5–6× faster serialization. Round trip ~5.5–5.9 µs vs ~1.2–1.6 µs — about 3–4× faster. Full numbers: `studio/docs/nakama-bench-results.md`.

This is not 100×. UDP/custom transport and server tick redesign are required for that; they are not implemented. WebSockets remain the transport.

## Rules

- Use `send_match_state_raw_async` for game state; binary codec converts raw bytes to protobuf `bytes` fields.
- Do not enable binary for a new message type until its decoder is added and tested; unknown types fall back to JSON.
- Never log tokens or raw session data.
- After upgrading either vendored copy, re-apply the patch version, rerun `go test -bench . -benchmem` and Godot's `res://scripts/TestRunner.tscn`, then bump the patch version and base commit in `MOONGODOT_PATCHES.md`.
- Verify with a live Nakama+Postgres instance before calling a realtime feature done; the smoke test only proves the client loads.
