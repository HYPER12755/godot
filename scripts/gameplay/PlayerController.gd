extends CharacterBody3D

@export var move_speed: float = 7.0
@export var sprint_multiplier: float = 1.8
@export var jump_velocity: float = 6.0
@export var gravity: float = 22.0
@export var rotation_speed: float = 12.0

func _physics_process(delta: float) -> void:
	var input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var direction := Vector3(input.x, 0.0, input.y).normalized()
	var sprint := sprint_multiplier if Input.is_action_pressed("sprint") else 1.0
	var speed := move_speed * sprint

	if is_on_floor():
		velocity.y = -0.5
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	else:
		velocity.y -= gravity * delta

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()

	if direction.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * rotation_speed)
