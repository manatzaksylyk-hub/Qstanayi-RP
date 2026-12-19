extends CharacterBody3D

@export var speed: float = 5.0
@export var gravity: float = 18.0

func _physics_process(delta: float) -> void:
    var input_dir := Vector2.ZERO
    input_dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    input_dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    if input_dir.length() > 1.0:
        input_dir = input_dir.normalized()

    var direction := Vector3(input_dir.x, 0.0, input_dir.y)
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
