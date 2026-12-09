extends Node

var _services: Dictionary = {}

func register(name: String, service: Object) -> void:
	_services[name] = service

func unregister(name: String) -> void:
	_services.erase(name)

func get_service(name: String) -> Object:
	return _services.get(name) as Object

func has_service(name: String) -> bool:
	return _services.has(name)
