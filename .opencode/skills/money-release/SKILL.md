---
name: money-release
description: Use when planning a commercial release, store page, pricing, telemetry, patches or live operations for a game built from this template. Turns a playable build into a sellable, supportable product.
---

# Money Release

## Principle

A product earns money when a stranger understands it in five seconds, trusts it, buys it, finishes it without a crash, and tells someone else. Every release task must serve one of those steps.

## Platform choice

- Steam: premium PC game; requires store page, capsule art, trailer, wishlist campaign, refund policy, age rating, tax forms.
- itch.io: fast experiments, jams, small paid or pay-what-you-want releases; lower production cost, lower discoverability.
- Mobile: only with user acquisition economics, ad/IAP design, privacy policy and device testing. Do not ship mobile by default.

Pick one primary platform. A second platform is a separate project with its own budget.

## Pre-launch checklist

- One-sentence hook, three pillars, target audience and price recorded in `studio/docs/`.
- Store capsule, five screenshots, 20-40 s trailer, short description, accurate tags.
- Demo or first 15 minutes free if it improves conversion.
- Localization of store copy and core UI for at least the primary market.
- Legal: asset licences, music rights, font licences, privacy policy, terms, age rating, platform tax forms.
- Builds: deterministic export from clean checkout; Linux/Windows/Android presets tested; no debug overlays; no dev keys.
- Stability: smoke test PASS, critical-path manual pass, crash-free session target, day-one patch prepared.
- Telemetry: crashes, FPS, funnel steps, retention only. No personal data, no secrets.

## Launch sequence

1. Store page live early; collect wishlists/followers.
2. Beta with a small external group; fix only blockers and confirmed confusion.
3. Freeze features. Beta onward is bug, polish and copy only.
4. Build candidate, run full checklist, archive the exact build.
5. Launch, watch errors and store metrics, ship day-one patch if needed.
6. Post-launch: weekly bug triage, monthly content beat, public changelog.

## Live operations

Plan two content updates before launch. Each update: clear theme, measurable goal, QA gate, rollback path, store copy refresh. Events and seasons only after retention is understood. Never promise a roadmap you cannot keep.

## Money hygiene

- Record every licence and its commercial permission before release.
- Keep a budget for art/audio/marketing; do not spend on features nobody wants.
- Prefer finishing a small game over expanding a large one.
- Measure conversion, refund rate, refund reasons, session length and crash rate.
- Ask the owner before spending money, signing platform agreements, publishing publicly, or promising dates.

Use `money-release` together with `launch-checklist`, `release-checklist`, `patch-notes`, `write-changelog` and `security-audit` from `.agents/skills/`.
