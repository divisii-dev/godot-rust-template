# Development guide

## Platform setup

Use Godot 4.7, [rustup](https://rustup.rs/), Git, Bash, and [just](https://just.systems/man/en/installation.html). Run commands in Bash from the repository root. The first Cargo build compiles the Godot bindings and can take a few minutes.

| Host | Setup |
| --- | --- |
| Linux x86_64 | Install the system C linker and development tools for your distribution. Make the Godot executable available as `godot` on `PATH`. |
| Windows x86_64 | Use Git Bash from [Git for Windows](https://gitforwindows.org/), native Windows Rust with MSVC build tools and the Windows SDK, and the Windows build of just. Use the Godot console executable for log output. |
| macOS Intel or Apple Silicon | Install the Xcode command line tools with `xcode-select --install`. Use matching native architectures for Rust and Godot. Point `GODOT` at the executable inside the app bundle. |

If the editor is named differently or outside `PATH`, set `GODOT` to the executable in your shell. Adjust the path for your installation.

```bash
# Linux
export GODOT="$HOME/bin/godot-4.7"

# Windows (Git Bash)
export GODOT="/c/Tools/Godot/Godot_v4.7-stable_win64_console.exe"

# macOS
export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
```

The [toolchain file](../rust-toolchain.toml) selects stable Rust with rustfmt, Clippy, and rust-analyzer. [Cargo](../rust/Cargo.toml) selects the Godot 4.7 API, and the committed lockfile pins godot-rust to 0.5.6. The [extension configuration](../godot/game.gdextension) sets the minimum engine version and native library paths. Check these together when upgrading.

### First launch

```bash
just doctor
just setup
just run
```

`just setup` configures Git LFS locally when installed in a Git checkout, builds the native library, and imports Godot resources. Build before opening scenes that depend on Rust classes. Use `just editor` to open the project in Godot.

[Git LFS](https://git-lfs.com/) and [Watchexec](https://github.com/watchexec/watchexec) are optional for the starter. Install Git LFS before adding tracked binary assets and Watchexec for `just watch`.

## Project layout

| Path | Purpose |
| --- | --- |
| `rust/src/lib.rs` | GDExtension entry point and Rust module declarations |
| `rust/src/game_root.rs` | Rust class registered as a Godot node |
| `godot/project.godot` | Game title, startup scene, display settings, and input actions |
| `godot/scenes/` | Text scenes composed in Godot |
| `godot/assets/` and `godot/data/` | Art, audio, and game data |
| `godot/game.gdextension` | Debug and release library mappings |
| `justfile` | Commands shared by developers and [coding agents](../AGENTS.md) |

The starter's `GameRoot` extends `Node`. Its exported `greeting` field points to a `Label` assigned in the Inspector. Godot supplies the reference before Rust's `ready` callback runs. Clear **Greeting** on the root and remove the label to start with an empty scene. You can then remove the field and its initialization code from Rust.

Keep gameplay in small Rust modules organized by feature. Use Godot's scene editor for composition, and prefer text scenes and resources for reviewable changes. Keep engine-independent rules easy to test with Cargo.

## Daily workflow

1. Start `just editor`. Optionally run `just watch` in another terminal.
2. After editing Rust, wait for a successful rebuild or run `just build`. Restart the running scene to test it. Restart the editor if the native library fails to reload.
3. To run a scene directly, pass its resource path, for example `just run res://scenes/main.tscn`.
4. Run `just fmt` and `just verify` before committing. Close the editor before headless imports to avoid concurrent writes to the same cache.

## Commands

Run `just` or `just --list` for the available recipes.

| Command | Purpose |
| --- | --- |
| `just doctor` | Show tool versions and report missing optional tools. |
| `just setup` | Initialize available Git LFS hooks and perform the first import. |
| `just build` | Build the debug Rust extension from the lockfile. |
| `just prepare` | Seed Godot's extension list if absent. Called by launch and import recipes. |
| `just import` | Build and import resources headlessly. |
| `just editor` | Build and open the Godot editor. |
| `just run [scene]` | Build and launch the game or a specific scene. |
| `just run-log` | Launch the game and save output to `build/game.log`. |
| `just watch` | Rebuild on changes to Rust source or the Cargo manifest. |
| `just fmt` | Format Rust code. |
| `just check` | Check formatting and run Clippy with warnings treated as errors. |
| `just test` | Run Rust unit tests. |
| `just smoke` | Import and check game startup headlessly. |
| `just verify` | Run `check`, `test`, and `smoke`. |
| `just docs` | Generate and open local Rust API documentation. |
| `just release` | Compile the optimized native library. |
| `just lfs-pull` | Fetch Git LFS assets from the configured remote. |
| `just clean` | Remove Cargo build artifacts. |

## Validation

`just smoke` runs the configured main scene for 60 iterations, checks `build/smoke.log` for `Game initialized successfully!`, and fails on Godot or script error lines. When replacing `GameRoot`, move the marker to the new startup code or update the smoke check alongside it.

Use `just test` for Rust game rules as you add them. Check rendering, resizing, input, and gameplay interactively with `just run`.

## Assets and version control

[.gitattributes](../.gitattributes) configures Git LFS for selected images, models, binary resources, audio, and video. If you install Git LFS after setup, run `git lfs install --local` before adding these files. For a clone with existing LFS assets, run `just lfs-pull` before importing. Check `git lfs ls-files` if an asset looks like a small text pointer.

Commit `Cargo.lock`, text scenes, resources, extension configuration, resource UIDs, and import settings. Keep Godot's generated cache, Cargo build output, and exported binaries out of Git.

## Troubleshooting

### First import crashes

The `prepare` recipe seeds the extension list before Godot scans a new checkout. This works around a first-import crash observed with Godot 4.7.2 on Linux. Use `just import` to retry. See [Godot #111645](https://github.com/godotengine/godot/issues/111645) and [godot-rust #1711](https://github.com/godot-rust/gdext/issues/1711).

### Rust classes are missing

Close the editor without saving unresolved scenes. Run `just doctor` and `just import`, then check the library path in `godot/game.gdextension`. The default paths assume a native Cargo build under `rust/target/debug` or `rust/target/release`. A custom Cargo target directory or explicit compilation target can move the library. Renaming the Rust library also requires updating those mappings.

### Exporting a game

`just release` builds the extension only. For distribution, stage the library for each target inside the Godot project, update the extension mappings, and configure Godot export templates and presets. Test the exported game separately.
