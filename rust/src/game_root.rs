use godot::classes::{INode, Label};
use godot::prelude::*;

#[derive(GodotClass)]
#[class(init, base = Node)]
struct GameRoot {
    #[export]
    greeting: Option<Gd<Label>>,
}

#[godot_api]
impl INode for GameRoot {
    fn ready(&mut self) {
        if let Some(label) = &mut self.greeting {
            label.set_text("Hello, world!");
        }

        godot_print!("Game initialized successfully!");
    }
}
