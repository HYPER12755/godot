---
name: studio-online-research
description: Use when a task needs current external facts: Godot 4.7 API changes, rust-godot versions, Nakama releases, store policies, licences, addon maintenance or engine bugs. Defines when to search and how to use results without guessing.
---

# Studio Online Research

## When to search online

Search when the answer depends on facts that change:

- Engine API details for Godot 4.7.2, especially deprecations and GDExtension behavior.
- godot-rust crate versions, feature flags and breaking changes.
- Nakama server/client releases, RPC contracts and auth flows.
- Store rules: Steam, itch.io, Google Play, App Store, age ratings, taxes, refunds.
- Licences and rights for fonts, music, textures, models and code.
- Whether an addon is still maintained, or whether a bug is known and fixed.
- Platform hardware requirements and current market/pricing norms.

Do not search for: local file contents, this project's structure, user preferences already stated, or things you can verify by running the code. Do not guess a URL. Use a URL provided by the user, found in project files, or returned by websearch.

## Proxy bypass

This machine's network proxy breaks some git/API calls. Bypass it with:

```bash
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u all_proxy -u ALL_PROXY \
  git -c http.proxy= -c https.proxy= <command>
```

Apply the same env unsetting to curl/wget when a request hangs or returns proxy errors.

## Source priority

1. Official documentation for the exact version in use. For Rust, the ripped local mirror in `godot-rust-docs` comes from https://godot-rust.github.io/ and https://godot-rust.github.io/book/index.html — read it locally before searching.
2. Official repository releases, changelogs and issues.
3. Maintainer-written docs and source code.
4. Community posts only as a lead, then verify against source.
5. Never trust undated snippets, blog guesses or old forum answers for version-specific APIs.

## Using results

- State the version and date the fact applies to.
- Convert the finding into a concrete decision: add, skip, upgrade, pin version, or ask owner.
- Record important findings in `studio/docs/` with the source URL and access date.
- If the finding changes code, verify with a windowed Godot run or cargo check — never ship docs-only confidence.
- Never paste tokens, private URLs, licence keys or credentials into docs, logs or chat.
- If two sources conflict, ask the owner rather than choosing silently.
