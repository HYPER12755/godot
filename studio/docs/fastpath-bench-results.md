# FastPath Load Results

Date: 2026-12-09. Host: this instabox sandbox (4 vCPU, llvmpipe desktop active). Loopback, no external network.

## Run

```bash
/data/tmp/opencode/fastpath-server -listen :7351 -stats :7352 -no-auth
/data/tmp/opencode/fastpath-loadtest -addr 127.0.0.1:7351 -messages 3000 -workers 4 -payload 64
```

Result:

```json
{"messages":12000,"errors":0,"msgs_per_sec":213303.6,"p50":15514,"p95":33330,"p99":45218,"max":2962007}
```

Latencies are nanoseconds. Server stats: 20,008 packets, 1,984,096 bytes, 8 sessions, 20,000 data packets.

## Comparison with Nakama's WebSocket codec path

| Path | Cost per message | Notes |
|---|---|---|
| Nakama WebSocket + JSON | ~2.7 µs marshal, 2088 B, 29 allocs | Measured in `studio/docs/nakama-bench-results.md` |
| Nakama WebSocket + protobuf | ~0.44 µs marshal, 320 B, 1 alloc | Same harness, binary patch path |
| FastPath UDP binary, full round trip | p50 ~15 µs, p95 ~33 µs, ~213k msg/s | Includes socket send, server echo, socket receive |

These are different layers: the Nakama numbers are codec-only; FastPath is an end-to-end loopback round trip. Do not present the ratio as a like-for-like 100× claim. The meaningful result is that our own transport can sustain high message rates with low latency on-loopback; production numbers require a real deployment with many clients.
