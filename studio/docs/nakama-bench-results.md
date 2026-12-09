# Nakama Real-Time Benchmark

Harness: `studio/server/nakama/tools/codecbench/` (Go benchmark on a realistic `rtapi.Envelope` carrying a 256-byte stream payload). Run with:

```bash
cd studio/server/nakama/tools/codecbench
go test -bench . -benchtime=2s -benchmem -count=3 ./...
```

"Before" is the JSON WebSocket codec path (`protojson`). "After" is the binary protobuf path (`proto.Marshal`/`proto.Unmarshal`), which our patches now use by default.

| Operation | JSON (before) | Protobuf (after) | Gain |
|---|---:|---:|---:|
| Marshal | ~2.6–2.75 µs, 2088 B, 29 allocs | ~0.44–0.48 µs, 320 B, 1 alloc | ~5–6× faster, 6.5× less memory, 29× fewer allocations |
| Round trip | ~5.5–5.9 µs, 2977 B, 54 allocs | ~1.2–1.6 µs, 856 B, 8 allocs | ~3–4× faster, 3.5× less memory |

No regression was introduced by the patch; repeated runs before and after are in the same range.

## Honest conclusion

This is **not 100×**. Codec choice gives roughly 4–6× on serialization CPU and much lower garbage-collection pressure. A 100× end-to-end latency improvement cannot be delivered by swapping JSON for protobuf: the remaining cost is network transport, server tick rate, database and client rendering. WebSockets remain the transport; a true UDP/custom transport would be a new protocol and SDK, tracked as the next stage rather than claimed as done.

For FPS/action workloads, protobuf over WebSocket plus local relay placement is the pragmatic low-latency step available today.
