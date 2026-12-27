use godot::classes::{BoxMesh, Camera3D, DirectionalLight3D, INode3D, MeshInstance3D, Node3D};
use godot::prelude::*;

#[derive(GodotClass)]
#[class(base = Node3D)]
struct GameRoot {
    base: Base<Node3D>,
}

#[godot_api]
impl INode3D for GameRoot {
    fn init(base: Base<Node3D>) -> Self {
        Self { base }
    }

    fn ready(&mut self) {
        self.spawn_cube();
        self.spawn_camera();
        self.spawn_light();

        godot_print!("Game initialized successfully!");
    }
}

impl GameRoot {
    fn spawn_cube(&mut self) {
        let mut cube = MeshInstance3D::new_alloc();
        let mesh = BoxMesh::new_gd();

        cube.set_mesh(&mesh);
        self.base_mut().add_child(&cube);
    }

    fn spawn_camera(&mut self) {
        let mut camera = Camera3D::new_alloc();

        camera.set_position(Vector3::new(0.0, 3.0, 5.0));
        camera.set_rotation_degrees(Vector3::new(-30.0, 0.0, 0.0));

        self.base_mut().add_child(&camera);
        camera.set_current(true);
    }

    fn spawn_light(&mut self) {
        let mut light = DirectionalLight3D::new_alloc();

        light.set_rotation_degrees(Vector3::new(-45.0, 30.0, 0.0));

        self.base_mut().add_child(&light);
    }
}
