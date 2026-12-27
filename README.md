# gd-game

A Rust-first 3D game prototype built with Godot 4 and godot-rust (GDExtension).

Gameplay behavior lives primarily in Rust. Godot provides rendering, physics, input, animation, scene management, and visual editing. The project favors small playable iterations and a code-first workflow that works well with both manual development and coding agents.

## Prerequisites

The initial development environment is Arch Linux (Omarchy):

- Godot 4.7 or newer, compatible with the GDExtension API selected in Cargo.
- Rust (via rustup), Cargo, rustfmt, and Clippy.
- Git and Git LFS.
- Just (the repository command runner).
- Watchexec (optional, for automatic rebuilds).

The initial setup uses Godot 4.7.2 and the `godot` crate 0.5.6 with the `api-4-7` feature. See `rust/Cargo.toml`, `rust/Cargo.lock`, and `godot/game.gdextension` for the actual compatibility requirements. Do not assume that a crate update or engine update is automatically compatible.

Install the system tools on Arch:

```bash
sudo pacman -S --needed godot git git-lfs just watchexec
rustup component add rustfmt clippy rust-analyzer
```

Install Rust through [rustup](https://rustup.rs/) first if it is not already installed. The root Rust toolchain file selects the development toolchain when present.

## Getting started

From the repository root:

```bash
git lfs install --local
git lfs pull
just setup
just verify
just run
```

Run the LFS pull when using a clone with a configured remote and LFS assets. A local-only prototype with no remote can skip it. The initial compile may take longer because Cargo must build the Godot bindings.

To open the editor:

```bash
just editor
```

## Development commands

Run these commands from the repository root. Use `just --list` to see the commands actually defined in the local `justfile`.

| Command | Description |
| --- | --- |
| `just setup` | Initialize Git LFS and import the project. |
| `just build` | Build the debug Rust extension. |
| `just import` | Build the extension and import Godot resources. |
| `just editor` | Open the Godot editor. |
| `just run` | Build and launch the game. |
| `just watch` | Watch Rust source changes and rebuild automatically. |
| `just fmt` | Format Rust source. |
| `just check` | Check formatting and run Clippy. |
| `just test` | Run Rust unit tests. |
| `just smoke` | Import and run Godot headlessly to check initialization. |
| `just verify` | Run checks, tests, and the smoke test. |
| `just release` | Compile the optimized Rust extension (not a full game export). |
| `just lfs-pull` | Download LFS assets. |
| `just clean` | Remove Rust build artifacts. |

### Iteration loop

1. Open the project root in your code editor and start `just editor` in a terminal.
2. Run `just watch` in a separate terminal if automatic Rust builds are useful.
3. Change Rust code, wait for a successful build, then return focus to Godot and restart the running game or scene to test.
4. Format with `just fmt` and validate with `just verify` before committing.

GDExtension reload support can refresh the native library in the editor, but it does not guarantee that a running game preserves state across changes. Restart the game or editor if reloading fails. Avoid running multiple Godot editor/import processes against the same cache at once.

To launch a specific existing scene:

```bash
just run res://scenes/main.tscn
```

When assets or scene references change, use `just import` as needed. Prototype scenes can be added under `godot/scenes/prototypes/` to isolate movement, combat, camera, and other features.

## Repository layout

```text
gd-game/
├── godot/
│   ├── scenes/
│   │   └── main.tscn
│   ├── project.godot
│   └── game.gdextension
├── rust/
│   ├── src/
│   │   ├── lib.rs
│   │   └── game_root.rs
│   ├── Cargo.toml
│   └── Cargo.lock
├── docs/
├── .editorconfig
├── .gitattributes
├── .gitignore
├── AGENTS.md
├── README.md
├── justfile
└── rust-toolchain.toml
```

Assets should go under `godot/assets/`. Add feature directories and additional scenes when they are needed, rather than precreating an architecture.

## Design conventions

- Rust owns gameplay behavior; Godot's native systems and resources handle engine functionality and visual composition.
- Prefer text scenes (`.tscn`) and resources (`.tres`) that can be inspected and reviewed in Git.
- Isolate engine-independent game rules where practical so they can be tested with Cargo.
- Use the Godot editor when it makes layout, animation, asset authoring, or diagnostics easier.
- Keep documentation lightweight and update it as behavior and workflows change.

See [agent instructions](AGENTS.md) for repository conventions used by coding agents.

## Testing and version control

`just verify` is the standard automated validation command. The headless smoke test checks game initialization; its startup marker must match the implementation. It does not validate visuals, controller feel, or all runtime behavior, which require interactive testing.

Git LFS tracks the binary formats listed in `.gitattributes`. Source, configuration, scene text, UIDs, and import settings remain in normal Git. Never commit Godot's generated cache or Cargo build outputs.

Useful commands:

```bash
git lfs status
git lfs ls-files
git status
git diff --cached --stat
```

## Troubleshooting

### First headless import crashes

The Godot 4.7.2 setup encountered a native crash after loading the extension during the first headless project import. The `prepare` recipe creates the extension list before importing as a workaround for the reported upstream issue.

Use `just import` rather than calling the raw import command on a clean checkout. If the first import already wrote the cache, retrying may also work. Consult [Godot issue #111645](https://github.com/godotengine/godot/issues/111645) and [godot-rust issue #1711](https://github.com/godot-rust/gdext/issues/1711) for context.

### Custom Rust nodes are missing or unresolved

Build the Rust extension and import again. Confirm the runtime engine version and library paths match the GDExtension configuration. Do not save scenes while their custom classes are unresolved.

### Assets are missing or contain small text pointers

Make sure Git LFS is installed and run `just lfs-pull` when a remote is configured.

### Exporting a game

The current native library paths point to Cargo's build directory outside Godot's project root. This is convenient during development. Before distributing the game, stage platform-specific binaries inside the Godot project and configure export presets/templates.

## References

- [godot-rust book](https://godot-rust.github.io/book/)
- [Godot Rust API reference](https://docs.rs/godot/0.5.6/godot/)
- [Godot Engine documentation](https://docs.godotengine.org/en/stable/)
- [Just manual](https://just.systems/man/en/)
