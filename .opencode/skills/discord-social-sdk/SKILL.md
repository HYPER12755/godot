---
name: discord-social-sdk
description: Use when adding Discord Social SDK features to the game: rich presence, lobbies, voice, friends, direct messages, game invites, authorization. Covers the installed v5.0.3 GDExtension, source build constraints, secure client-ID handling and verification.
---

# Discord Social SDK

Unofficial Godot wrapper around Discord Social SDK. Installed from release v5.0.3: `addons/discord_social_sdk/lib/discord.gdextension`, enabled in `project.godot` under `[gdextension]` as `discord`. Source clone: `addons/discord-social-sdk/` (kept with `.gdignore`, registered as a vendored directory).

Docs: https://thiagola92.github.io/discord-social-sdk-docs/, repository: https://github.com/thiagola92/discord-social-sdk.

## Supported platforms

Release libs exist for Linux x86_64 and Windows x86_64. Android, iOS and macOS folders only contain `.gitkeep` — do not promise those platforms. For other platforms, request upstream support or build your own fork.

## Build constraints

The source build needs the proprietary Discord Social SDK C++ zip, SCons, Python >=3.12, Clang, clang-format and Doxygen. The upstream generator targets Godot 4.4; building generated code against 4.7 fails because `memnew(RefCounted)` semantics changed. Build with a Godot 4.4/4.5 binary whose godot-cpp matches, then use the extension on 4.7. Use the release ZIP for normal installs.

## GDScript usage pattern

```gdscript
extends Control

var APPLICATION_ID: int = 0
var client := DiscordClient.new()
var args := DiscordAuthorizationArgs.new()
var code_verifier: DiscordAuthorizationCodeVerifier = null

func _ready() -> void:
    client.add_log_callback(_on_log, DiscordLoggingSeverity.INFO)
    client.set_status_changed_callback(_on_status)
    code_verifier = client.create_authorization_code_verifier()
    args.set_client_id(APPLICATION_ID)
    args.set_scopes(DiscordClient.get_default_presence_scopes())
    args.set_code_challenge(code_verifier.challenge())
    client.authorize(args, _on_authorized)

func _process(_delta: float) -> void:
    Discord.run_callbacks()
```

`Discord.run_callbacks()` must run every frame or callbacks never fire. On `DiscordClientStatus.READY`, set rich presence with `DiscordActivity`, `DiscordActivityTypes.PLAYING`, `client.update_rich_presence(activity, callback)`. Other APIs: `get_relationships`, lobbies, voice, direct messages, game invites, account linking. Read the docs' GDScript examples before writing a feature; do not translate C++ from memory.

## Security

- Never hardcode an application ID, token or refresh token in committed code. `.env` is tracked in this template — use an ignored local file such as `config/discord.local.json` instead.
- Run Discord only after owner approval; public Discord features are a public release decision.
- Store tokens outside the repo, never log them, never put them in telemetry.

## Verification

1. Run a windowed editor import after enabling the extension.
2. Run `res://scripts/TestRunner.tscn` and confirm smoke test PASS with no extension errors.
3. Add a small test script that prints `Discord.enum_to_string(...)` only if needed; never print tokens.
4. Test rich presence with a real Discord client before treating the feature as done.
