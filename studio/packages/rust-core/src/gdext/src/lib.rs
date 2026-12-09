use godot::prelude::*;
use template_core::lerp;

#[derive(GodotClass)]
#[class(init, base = Node3D)]
pub struct TemplateNode {
    base: Base<Node3D>,
}

#[godot_api]
impl TemplateNode {
    #[func]
    fn smooth(&self, from: f32, to: f32, t: f32) -> f32 {
        lerp(from, to, t)
    }
}

struct TemplateExtension;

#[gdextension(entry_symbol = gdext_rust_init)]
unsafe impl godot::init::ExtensionLibrary for TemplateExtension {}
