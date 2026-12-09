---
name: fastpath-server
description: Use when working on the custom UDP realtime server: build/run, wire protocol, Godot FastPathClient, load harness, benchmark results, and Nakama compatibility. Trigger on fastpath, UDP server, custom server, low latency, realtime transport.
---

# FastPath Server

Own realtime transport in `studio/server/fastpath/`, with Godot client `addons/fastpath/FastPathClient.gd`. Nakama stays for auth/social; FastPath carries hot game state.

## Quick use

```gdscript
var fast := FastPathClient.new()
add_child(fast)
fast.connected.connect(_on_connected)
fast.data_received.connect(_on_data)
fast.connect_to_host("127.0.0.1", 7351, nakama_session.token)

func _on_data(session, match_id, op_code, seq, payload: PackedByteArray) -> void:
	pass
```

Server: `go build -o /data/tmp/opencode/fastpath-server ./cmd/fastpath` from `studio/server/fastpath`, then run with `-listen :7351 -stats :7352 -no-auth` for local tests. Load harness: `go build ./tools/loadtest` and run `-messages 3000 -workers 4 -payload 64`.

## Protocol

`magic 0x47`, `version 1`; types HELLO=1, ACK=2, DATA=3, PING=4; little-endian integers. HELLO carries a Nakama token; ACK returns a session u64. DATA carries session, op code, sequence, flags, match id and raw payload. Server echoes DATA to sender and broadcasts to other peers in the same match. PING is echoed for RTT. Flag bit 1 is reliable, bit 2 is delta. Delta payload is `[version u16][change count u16][offset u16][length u16][bytes]...`; the first message in a stream is raw, later ones carry only changed bytes. `FastPathClient.delta_compression` defaults to true.

## Performance

Battle test with 8 mutated bytes per message: raw echo ~131k msg/s, p50 ~16 µs, 1.2 MB outbound; delta echo ~346k msg/s, p50 ~10 µs, 776 KB outbound — roughly 2× throughput, 2× lower latency, 35% fewer bytes. Four receive workers were slower due to mutex contention, so the default is 1. Full matrix: `studio/docs/fastpath-bench-results.md`. Nakama codec numbers: `studio/docs/nakama-bench-results.md`.

## Rules

- Never claim 100× end-to-end; these are layer-specific measurements.
- Production must verify the Nakama JWT in HELLO before assigning a session; `-no-auth` is benchmark-only.
- Add reliable ordering, sharding and NAT/firewall support before public release.
- Keep game logic authoritative on the server; client sends input, not final state.
- Run the load harness after every protocol change and store results in `studio/docs/fastpath-bench-results.md`.
