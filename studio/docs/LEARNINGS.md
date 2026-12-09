# Learnings Ledger

Canonical record of tried-vs-actual discoveries. Keep entries permanent; link to IDs from other docs.

### L-0001 — GodotModLoader requires autoload positions 1 and 2

- Date: 2026-12-09
- Area: addon
- Status: solved
- Symptom: `Expected ModLoaderStore to be the autoload in position 1, but this is currently EventBus` and the same assertion for `ModLoader` at position 2.
- Tried: appending the two autoloads after the project's existing EventBus and ServiceLocator entries.
- Root cause: the addon asserts its two autoloads are the first two entries in `[autoload]`.
- Solution: put `ModLoaderStore` then `ModLoader` before every other autoload in `project.godot`.
- Verification: windowed editor import and `res://scripts/TestRunner.tscn` produced no ModLoader assertions; smoke test PASS.
- Affects: `project.godot`, `godot-mod-loader` skill.

### L-0002 — Git clones fail through the machine proxy

- Date: 2026-12-09
- Area: tooling
- Status: solved
- Symptom: `fatal: could not read Username for 'https://github.com'` on public repos.
- Tried: plain `git clone` with the environment proxy.
- Root cause: proxy intercepts GitHub and turns the request into an auth challenge.
- Solution: `env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u all_proxy -u ALL_PROXY git -c http.proxy= -c https.proxy= clone <url>`. Use the same env unsetting for curl when requests hang.
- Verification: Nakama v3.42.0 and GodotModLoader v7.0.1 cloned successfully with exit 0.
- Affects: `studio-online-research` skill, `rust-gdextension` skill.

### L-0003 — New `class_name` scripts need one editor import

- Date: 2026-12-09
- Area: godot
- Status: solved
- Symptom: many `Parse Error: Could not find type ...` errors for addon scripts during a direct game run.
- Tried: running the game scene directly after copying an addon into `addons/`.
- Root cause: global class-name cache lives in `.godot/`; a direct run does not build it for newly added scripts.
- Solution: run the editor once with `--editor --quit` on `DISPLAY=:1`, then run the game again.
- Verification: after one windowed editor import, all addon parse errors disappeared.
- Affects: `AGENTS.md`, `studio-addon-policy` skill.

### L-0004 — Typed await and HTTP body in Godot 4.7

- Date: 2026-12-09
- Area: godot
- Status: solved
- Symptom: `Cannot infer the type of "response" variable` and `get_string_from_utf8 not found in base Array`.
- Tried: `var response := await request.request_completed` then treating `response[3]` as an Array.
- Root cause: `request_completed` returns an untyped Array whose fourth element is a `PackedByteArray`; `:=` cannot infer the await result.
- Solution: annotate `var response: Array = await ...` and `var response_body: PackedByteArray = response[3]`; avoid reusing `body` as a local name.
- Verification: editor import produced no script errors for `scripts/net/NakamaClient.gd`.
- Affects: `scripts/net/NakamaClient.gd`.

### L-0005 — Editor service regenerates `.godot`

- Date: 2026-12-09
- Area: tooling
- Status: solved
- Symptom: deleted `.godot/` reappeared after stopping the editor.
- Tried: killing the editor PID only.
- Root cause: `moondrive-godot.service` was enabled and restarted the editor automatically.
- Solution: `sudo systemctl stop moondrive-godot.service && sudo systemctl disable moondrive-godot.service`; start Godot manually when needed.
- Verification: after stop and disable, no editor respawn and `.godot` stayed absent until a deliberate import.
- Affects: `README.md`, `studio-os` skill.
