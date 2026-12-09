# Architecture

The client is Godot 4.7.2 with a Rust GDExtension for performance-critical systems. The server is Nakama. GDScript systems communicate through `EventBus` and resolve shared services through `ServiceLocator`. Keep rendering, gameplay, network and data layers separated.
