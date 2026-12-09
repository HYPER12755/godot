# MoonGodot FastPath UDP Server

Custom realtime transport that lives in this project: `studio/server/fastpath/`. It is a small Go UDP server with a binary wire protocol, designed for low-latency action/offroad state. Nakama remains the auth/social layer; FastPath carries hot realtime data.

## Run

```bash
cd studio/server/fastpath
go build -o /data/tmp/opencode/fastpath-server ./cmd/fastpath
/data/tmp/opencode/fastpath-server -listen :7351 -stats :7352 -no-auth
```

Stats: `curl http://127.0.0.1:7352/stats`.

## Load harness

```bash
go build -o /data/tmp/opencode/fastpath-loadtest ./tools/loadtest
/data/tmp/opencode/fastpath-loadtest -addr 127.0.0.1:7351 -messages 3000 -workers 4 -payload 64
```

Measured on this machine, loopback, 64-byte payload, 4 workers, 12,000 messages: 0 errors, ~213,000 messages/s, p50 ~15 µs, p95 ~33 µs, p99 ~45 µs. One max outlier (~3 s) came from host scheduler noise, not the protocol. See `studio/docs/fastpath-bench-results.md`.

## Wire protocol

Magic `0x47`, version `1`. Types: `1` HELLO (token length u16 + token), `2` ACK (session u64), `3` DATA (session u64, op u32, seq u32, flags u8, match id length u8, match id, payload length u16, payload), `4` PING (timestamp u64, echoed back). All integers are little-endian. The Godot client is `addons/fastpath/FastPathClient.gd`.

## Compatibility and limits

- HELLO accepts a Nakama session token; `-no-auth` skips verification for local benchmarks. Production must verify the JWT against the Nakama secret before assigning a session.
- Server echoes DATA to the sender (implicit ACK) and broadcasts to other sessions in the same match.
- No reliable-ordering, congestion control or NAT traversal yet. Deploy on a LAN/local relay or with a public UDP port and proper firewall rules.
- Single-goroutine receive loop; scale with SO_REUSEPORT shards before claiming large player counts.
- This is the transport layer. Game logic, anti-cheat and authoritative simulation still belong in the server application.
