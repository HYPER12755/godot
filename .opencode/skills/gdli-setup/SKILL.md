---
name: gdli-setup
description: Use when playtesting or inspecting this project from the terminal with GDLI (Godot Agent CLI): gdli status, inspect, click, screenshot, diffs, traces, and the six bundled workflow skills.
---

# GDLI Setup

Installed globally (`npm install --global godot-agent-cli`, binary `/opt/npm/bin/gdli`) and in the project via `gdli install .`. Addons: `addons/godot_agent_cli` (enabled in `project.godot`) and `addons/gdli_evolution` (installed but disabled by default — only enable with owner approval).

## Core commands

Run from the project directory:

```sh
gdli status
gdli inspect --editor --depth 1
gdli inspect --ui
gdli click --ref '@e4' --diff --ticks 1
gdli screenshot --out menu.webp
gdli verbs
gdli traces dashboard
```

`status` should show `editor: up`; inspection prefers a running game and falls back to the open editor scene. Root node is `.`; references such as `@e1` target nodes/controls. Use `GDLI_SESSION=<name>` per terminal for parallel playtests.

## Bundled workflow skills

GDLI's bundled `skills/` folder was removed from the installed addon so agents use this project's copies in `.opencode/skills/`, not a second set. Six skills were copied: `gdli-develop-debug`, `gdli-playtest-review`, `gdli-review-evidence`, `gdli-reconcile-improvements`, `gdli-maintain-extend`, `gdli-check-improvement`. Load the matching one before using GDLI for debugging, playtesting, evidence review or extension work.

## Rules

- Capture a screenshot for every UI change; a click report without an image is not evidence.
- Traces are local by default; argument values are opt-in. Never enable value logging with secrets in the scene.
- GDLI Evolution proposes autonomous project changes; keep it disabled unless the owner explicitly enables it, and review every diff before accepting.
- After enabling or upgrading the plugin, run one windowed editor import and the smoke test.
