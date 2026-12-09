---
name: godot-rust-docs
description: VERBATIM local mirror of the official godot-rust website and book. Use before any godot-rust work instead of guessing APIs: load the relevant page under book/ or site/ with the read tool. Trigger on godot-rust, gdext, GDExtension, rust bindings, API details, registration, export, migration.
---

# godot-rust Docs Mirror

Source: https://godot-rust.github.io/ and https://godot-rust.github.io/book/index.html. Markdown was copied verbatim from https://github.com/godot-rust/book (`book/src`) and https://github.com/godot-rust/godot-rust.github.io (`website/content`) on 2026-12-09. This skill is a navigation index, not rewritten documentation. Do not edit the mirrored pages; re-rip them when upgrading.

## Contents

- `book/SUMMARY.md` — authoritative page list.
- `book/index.md` and `book/intro/` — purpose, setup, hello world.
- `book/godot-api/` — built-in types, objects, calling functions.
- `book/register/` — classes, functions, constructors, properties, signals, constants, virtual functions, export attributes.
- `book/toolchain/` — compatibility, Godot version selection, debugging, Android/Web/macOS/iOS export.
- `book/recipes/` — custom resources, editor plugins, engine singletons, resource savers/loaders, custom icons.
- `book/ecosystem/`, `book/contribute/`, `book/migrate/` — games, contribution rules, v0.2–v0.5 migration guides.
- `site/` — website root page, docs landing page and dev logs. `site/ReadMe.md` is the upstream repository readme.

## How to use

1. Read `book/SUMMARY.md` to find the exact page for the question.
2. Read that page in full with the read tool before writing code or answering.
3. For migration questions, read the relevant `book/migrate/vX.md` before changing APIs.
4. For platform export questions, read the matching `book/toolchain/export-*.md` page.
5. For current project state, combine the page with `rust-gdextension` (local paths, commands, binary copy step) and `studio-online-research` (only for facts newer than this mirror).
6. Cite the local path when reporting: `godot-rust-docs/book/register/classes.md`, not a guessed URL.

## Licence

Book pages carry the MPL 2.0 notice visible in `book/SUMMARY.md`; preserve upstream headers and do not copy mirrored text into other docs. Keep this mirror inside the project so agents can work offline.
