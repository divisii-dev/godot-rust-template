# Agent instructions

## Project

This project uses Godot 4 and godot-rust (GDExtension) for 2D or 3D games. Prefer Rust for gameplay and Godot for scene composition, engine systems, and visual debugging. Keep iteration fast and the code easy to understand and maintain.

## Repository

- `rust/`: Cargo crate, Rust source, and gameplay systems.
- `godot/`: Godot project, text scenes and resources, input bindings, and assets.
- `docs/development.md`: Setup, development workflow, and troubleshooting.
- `justfile`: Canonical developer commands. Run them from the repository root.
- `README.md`: Project overview and quick start.

Inspect the actual project and relevant existing code before making changes. Do not assume planned modules or prototype scenes already exist.

## Development and validation

Use the commands defined in the root command runner:

| Command | Purpose |
| --- | --- |
| `just setup` | Initialize available Git LFS hooks and import the project. |
| `just build` | Compile the Rust extension. |
| `just import` | Build and import Godot resources. |
| `just fmt` | Format Rust. |
| `just check` | Check formatting and run Clippy. |
| `just test` | Run Rust unit tests. |
| `just smoke` | Verify headless game initialization. |
| `just verify` | Run all development checks. |
| `just run` | Launch the game for interactive testing. |
| `just doctor` | Check required tools and report optional Git LFS and Watchexec. |
| `just run-log` | Run game and capture game logs to `build/game.log`. |
| `just docs` | Use cargo doc to generate local rust documentation. |

- Run targeted checks during development and `just verify` before declaring substantial code changes complete, where the required tools are available.
- Keep recipes compatible with Bash on Linux, Windows (Git Bash), and macOS. Respect the `GODOT` executable override.
- Preserve the startup marker used by the smoke test, or update the test and marker together.
- The headless smoke test is not a substitute for gameplay, rendering, or input testing. Report which commands actually ran, their outcomes, and any manual verification still needed.
- If Godot or required dependencies are unavailable, perform the checks that are possible and report the limitation. Never invent a passing result.
- Do not suppress failed checks, panics, or Godot errors to make a build pass.

## Rust and architecture

- Organize code by game feature. Start with a single crate; introduce new crates or abstractions only when a concrete need arises.
- Prefer small, focused modules, idiomatic Rust, composition, and clear ownership. Keep visibility as narrow as practical.
- Extract engine-independent game rules when it makes them easier to reason about or unit test. Keep Godot API calls in the nodes or adapters that need them.
- Use the engine's physics, input, rendering, animation, resource, and scene systems instead of implementing competing infrastructure.
- Follow existing conventions and let rustfmt and Clippy guide style. Avoid new unsafe code beyond the GDExtension entry point unless justified and reviewed.
- Avoid speculative frameworks, new dependencies, large rewrites, and optimization without evidence. Ask before introducing major dependencies or changing engine/toolchain versions.

## Godot conventions

- Use the API version and dependency versions in the current Cargo manifest. Verify Rust signatures against the matching godot-rust API, not GDScript or newer bindings.
- Prefer Rust for behavior and text-based `.tscn` / `.tres` resources for declarative composition, reusable configuration, and authored levels. Use GDScript only where it offers a concrete advantage.
- Use the physics callback for physics-dependent movement and the frame callback for frame-dependent visuals. Use delta time appropriately.
- Prefer named input actions over hard-coded physical keys. Preserve keyboard and controller support when modifying input.
- Expose useful tuning parameters through exported properties or appropriate data resources; avoid needless magic constants.
- Respect Godot's lifecycles and godot-rust borrowing/ownership rules. Avoid retaining invalid node handles or holding mutable binds across potentially reentrant calls.
- Build the native extension before loading scenes containing custom Rust classes. Do not save scenes if Godot has failed to resolve their class types.
- Preserve stable resource UIDs, node paths, signal connections, and existing scene references. Inspect scene changes for unintended type replacement.
- Prefer small standalone prototype scenes for isolated gameplay tests when they are useful; do not create empty test scenes speculatively.

## Version control and assets

- Follow `.gitattributes` for LF line endings and Git LFS asset tracking.
- Commit source, `Cargo.lock`, `.gdextension`, `.uid`, text resources, and relevant asset import settings. Do not fabricate UIDs.
- Do not commit or edit generated caches in `godot/.godot/`, Rust build output in `rust/target/`, or exported game binaries.
- Do not modify ownership, overwrite unrelated user changes, rewrite Git history, or delete assets without authorization.
- Use original, user-supplied, or properly licensed assets; retain attribution and license records as applicable.

## Working style

- Deliver the smallest useful, playable increment that satisfies the task.
- Keep the change scoped. Review the resulting diff for accidental changes, especially scenes and configuration.
- Prefer a short explanation of what changed, how it was tested, and what remains over lengthy speculative design documents.
- Keep documentation accurate when changing commands, setup, or important conventions. Do not duplicate task-specific plans in this file.
