# MoonGodot Nakama Godot Client Patch — moon-godot-1.0.0

Base: `heroiclabs/nakama-godot` commit `6dc7b3951d98cc3807cafb3f1dbc9b44d9b98d21` (v2.1.0-111-g6dc7b39).
Patch version: `moon-godot-1.0.0`.

## Changes

1. `addons/com.heroiclabs.nakama/utils/NakamaBinaryCodec.gd`: minimal protobuf wire codec for `rtapi.Envelope`, `MatchData`, `MatchDataSend`, `StreamData`, `Stream` and `Error`. Encodes client `match_data_send` and `stream_data`; decodes server `match_data`, `stream_data` and `error` into the same dictionaries the upstream SDK expects.
2. `addons/com.heroiclabs.nakama/socket/NakamaSocket.gd`:
   - `use_protobuf` toggle (default `true`).
   - connects with `&format=protobuf`.
   - `_send_async` emits binary frames for supported message keys and falls back to JSON for unsupported ones.
   - `_received` decodes binary envelopes through `NakamaBinaryCodec`.

## Limits

- Binary path currently supports realtime match data, stream data and errors. Matchmaker, parties, status and chat still use JSON fallback.
- WebSocket transport is unchanged. `bytes` fields are converted to base64 strings to stay compatible with the upstream SDK's JSON-shaped API.
- The codec intentionally implements only the subset needed by our game; extend it per message type before enabling binary for that type.

## Verification

`res://scripts/TestRunner.tscn` passes in the client project: `Template smoke test: PASS`. A live server round trip is the next gate once a Nakama instance with Postgres is running.

## Upgrade procedure

1. Pull upstream, rebase `moon-godot-1.0.0`.
2. Re-apply the three socket changes and copy `NakamaBinaryCodec.gd`.
3. Run one editor import and the smoke test.
4. Bump the patch version and base commit here.
