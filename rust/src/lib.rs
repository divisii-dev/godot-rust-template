use godot::prelude::*;

mod game_root;

struct GameExtension;

#[gdextension]
unsafe impl ExtensionLibrary for GameExtension {}
