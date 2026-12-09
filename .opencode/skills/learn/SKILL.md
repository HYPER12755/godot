---
name: learn
description: Use whenever a discovery, failed attempt, gotcha, bug fix, tool quirk or "we tried X but the real answer is Y" moment happens. Preserves the issue and its solution as a permanent, synced record so no agent loses track across sessions.
---

# Learn

## Purpose

Ideas that are not written down vanish between sessions. This skill turns every hard-won discovery into a durable record that stays synchronized with `AGENTS.md`, `plan.md`, `README.md` and `studio/docs/`.

Use it when you hear or observe: "we tried this but actually...", "this failed because...", "the fix was...", "remember that...", "this tool lies...", "do not use X for Y", "the real reason is...", "it only works if...", "we learned that...".

## Canonical ledger

All discoveries go into `studio/docs/LEARNINGS.md`. It is the single source of truth. Other files only link to entry IDs; they never copy the full text.

## Entry format

Append a new section at the end:

```markdown
### L-0001 — Short title

- Date: YYYY-MM-DD
- Area: godot | rust | nakama | addon | build | process | money | tooling
- Status: open | solved | superseded-by-L-XXXX | needs-owner
- Symptom: what actually happened, with exact error text where possible
- Tried: the approach that looked right but was wrong
- Root cause: the real reason
- Solution: the exact fix or decision
- Verification: command, screenshot, log or test that proves it
- Affects: paths and docs that must stay in sync
- Source: user statement | session observation | official docs URL
```

Number entries sequentially. Never edit an existing entry to rewrite history; add a new entry and mark the old one `superseded-by-L-XXXX`. Never delete an entry without owner permission.

## Sync rules

After writing an entry, update every affected file with a one-line pointer containing the ID:

- `AGENTS.md`: add a short hard rule only if the lesson must apply to every session.
- `README.md`: add a pointer only if it affects setup, run or release instructions.
- `plan.md`: add a pointer under the affected milestone or risk.
- `studio/docs/ARCHITECTURE.md`, `MULTIPLAYER.md`, `PHYSICS.md`, `API.md`: add a pointer if the lesson changes a design decision.
- `studio-addon-policy`, `rust-gdextension`, `studio-os` and other skills: add a pointer if the lesson changes how work must be done.

Each pointer looks like: `See LEARNINGS.md L-0001.` Keep pointers minimal; the ledger holds the detail.

## Workflow

1. Capture the discovery as soon as it is confirmed, before moving on.
2. Write the entry with exact paths, commands and error text — never vague summaries.
3. Prove it with a real run when possible; if not provable, mark `Status: open` and say why.
4. Update the affected docs with ID pointers.
5. If the lesson changes a config or skill, make that surgical edit in the same step.
6. Report in one line: `Learned L-0001: <title> — synced to <files>`.
7. Never commit unless the owner asks; leave the ledger in the working tree.

## Examples of entries worth keeping

- A tool reports success but silently does nothing; the real trigger was a hidden cache file.
- A plugin requires autoloads in exact positions; the symptom was an assertion at startup.
- A network clone fails through the proxy; bypass with env-unset and `-c http.proxy=` flags.
- A script error appears only in a direct run because the editor class cache was never built.
- A "finished" feature was actually resting on an invisible old collision mesh.

## Quality bar

A future agent reading only `LEARNINGS.md` must be able to avoid the same mistake without asking the owner. If the entry does not include the trigger, the wrong approach and the exact fix, it is not complete.
