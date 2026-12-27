# Godot Rust Template

[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Rust stable](https://img.shields.io/badge/Rust-stable-CE422B?logo=rust&logoColor=white)](https://www.rust-lang.org/)
[![License MIT](https://img.shields.io/badge/License-MIT-27864A)](LICENSE)

Start a 2D or 3D game with **Godot 4** and **Rust**. Edit scenes in Godot, write gameplay in Rust, and run the project with `just run`.

The starter includes a working [godot-rust](https://godot-rust.github.io/book/) GDExtension, two removable example scenes, and local checks for formatting, linting, tests, and startup.

## Quick start

1. Select [**Use this template**](https://github.com/divisii-dev/godot-rust-template/generate) on GitHub, create a repository, and clone it.
2. Install Godot 4.7, [Rust via rustup](https://rustup.rs/), Git, Bash, and [just](https://just.systems/). See [platform setup](docs/development.md#platform-setup) for Linux, Windows, and macOS.
3. From the repository root, run the following commands before opening Godot.

```bash
just doctor
just setup
just run
```

You should see **Hello, world!** in the game window. [GameRoot](rust/src/game_root.rs) sets the text on a label assigned in the [main scene](godot/scenes/main.tscn). Close the window and run `just editor` to explore the scene.

## Try the examples

Both examples use the same Rust class. Run either one without changing the project's main scene.

| Scene | Command |
| --- | --- |
| 2D · orange star | `just run res://scenes/examples/hello_2d.tscn` |
| 3D · lit cube | `just run res://scenes/examples/hello_3d.tscn` |

## Make it your own

- [ ] Change **Project Settings → Application → Config → Name** from `My Game` to your title. You can keep the Rust library name `game_extension`.
- [ ] Replace the greeting in `godot/scenes/main.tscn` with your first scene or set a new main scene. Keep the [startup check](docs/development.md#validation) in sync.
- [ ] Copy any examples you want to build on, then remove `godot/scenes/examples/` when you're done with it.
- [ ] Replace this README with your game's description and keep the [development guide](docs/development.md) handy.
- [ ] Choose a license for your own code and assets. Retain the template's [MIT notice](LICENSE) with copies or substantial portions of the template.
- [ ] Run `just verify` and launch your game with `just run`.

[Development guide](docs/development.md) · [Godot documentation](https://docs.godotengine.org/en/stable/) · [Rust API reference](https://docs.rs/godot/0.5.6/godot/)
