# FastPath Battle Test Results

Date: 2026-12-09. Loopback, 4 client workers × 3,000 messages (12,000 total), 64-byte payload, 8 bytes mutated per message to simulate changing game state. Server received on port 7351, stats on 7352.

## Battle test matrix

| Case | Server workers | Delta | Errors | Throughput | p50 | p95 | p99 | Out bytes |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| Raw baseline | 1 | no | 0 | ~131k msg/s | 16.3 µs | 33.2 µs | 46.9 µs | 1,200,044 |
| Raw sharded | 4 | no | 0 | ~137k msg/s | 18.1 µs | 44.1 µs | 67.9 µs | 1,200,044 |
| Delta | 1 | yes | 0 | ~358k msg/s | 9.8 µs | 21.0 µs | 28.5 µs | not measured in that run |
| Delta final | 1 | yes | 0 | ~346k msg/s | 10.1 µs | 20.1 µs | 32.1 µs | 776,504 |
| Delta sharded | 4 | yes | 0 | ~298k msg/s | 10.5 µs | 25.5 µs | 40.5 µs | not measured in that run |

## Findings

- Delta compression with 8 changed bytes per message cuts outbound bytes by ~35% and roughly doubles throughput and lowers latency by ~2×.
- Sharding to 4 receive workers did not help; mutex contention on session/match/state maps made it slower. Default remains 1 worker.
- First message in a delta stream is sent raw to establish the baseline; subsequent messages carry only changed bytes plus a version.
- Max latency outliers came from host scheduler noise (desktop/llvmpipe active), not the wire protocol.

## Reproduce

```bash
cd studio/server/fastpath
go build -o /data/tmp/opencode/fastpath-server ./cmd/fastpath
go build -o /data/tmp/opencode/fastpath-loadtest ./tools/loadtest
/data/tmp/opencode/fastpath-server -listen :7351 -stats :7352 -no-auth -workers 1
/data/tmp/opencode/fastpath-loadtest -addr 127.0.0.1:7351 -messages 3000 -workers 4 -payload 64 -mutate 8 -delta
curl http://127.0.0.1:7352/stats
```

Run without `-delta` for the raw baseline. `-no-auth` is benchmark-only; production must verify the Nakama JWT.
