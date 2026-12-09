# Porting Workflow

When porting an existing system into Rust:

1. Read the source of truth and write a short spec.
2. Extract one small unit with a stable public API.
3. Record behavior with generated and edge-case inputs.
4. Implement the unit as a modular crate with `mod.rs` declarations.
5. Build, diff against recorded behavior, benchmark, and gate.
6. Wire the verified unit into the Godot client.
