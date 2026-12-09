---
name: rust-porting-gate
description: Use when porting an existing system into Rust with rust-anything: analyze, bridge, record behavior, implement modularly, build, diff, shadow, bench, gate, enable. Never mark a port done before the gate passes.
---

# Rust Porting Gate

## Loop

1. `analyze` the source unit; pick the outermost hot function or a complete unit.
2. `rules` — read the repository port rules before writing any port.
3. `bridge` — scaffold the crate; choose napi/wasm/PyO3/other bridge per source language; ask before choosing bindings end state.
4. `record` — save generated and edge-case inputs: non-ASCII, emoji, -0, NaN, overflow, float extremes, empty collections, key order.
5. Implement `src/port.rs` as small modules with `mod.rs`; no stubs, no hardcoded recorded outputs, no calls to the original, no reading cases.jsonl at runtime.
6. `build`, `diff`, `shadow`, `bench`, then `gate`.
7. `enable` only when diff matches, gate passes and bench is not slower as callers call it. Use `partial` if only some functions match.
8. Log every enable/disable; keep `rust/audit.jsonl`.

## Gate definition of done

- `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test` pass.
- Unsafe code has SAFETY comments and real justification.
- No `unimplemented!`, `todo!`, stub bodies or removed tests.
- Build succeeds; API is present; recorded cases match; held-out inputs match the original.
- Port does not run the original, start programs, read recordings or hardcode expected values.
- Recording is the one `record` wrote: fingerprint present, original unchanged, no edited or dropped cases.
- Known differences are explicit and accepted by the owner, never hidden.

## Modularity rule

```text
unit/
├── Cargo.toml
├── src/
│   ├── lib.rs          exports only
│   ├── mod.rs          module tree
│   ├── api/            public surface
│   ├── state/          per-step logic
│   ├── model/          types
│   └── tests/          fixtures and cases
└── cases.jsonl         recorded behavior
```

## Failure handling

- Mismatch: replay one case, fix one cause, re-run diff. Never edit recorded cases to make them pass.
- Stale recording: re-record after the source genuinely changed, then diff and gate again.
- Slower port: keep the slow functions in the original or batch calls; do not ship a regression.
- Gate refusal: read the exact blocker; do not bypass with `force` without owner approval.
