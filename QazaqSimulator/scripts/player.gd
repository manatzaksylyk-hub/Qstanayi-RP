extends CharacterBody3D

@export var speed := 7.0
@export var gravity := 22.0

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.75
    body.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.32, 0.72)
    body.material_override = mat
    add_child(body)

    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.29
    sphere.height = 0.58
    head.mesh = sphere
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.48, 0.32)
    head.material_override = skin
    head.position = Vector3(0, 1.05, 0)
    add_child(head)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input := Vector2.ZERO
    if Input.is_action_pressed("ui_up"): input.y -= 1.0
    if Input.is_action_pressed("ui_down"): input.y += 1.0
    if Input.is_action_pressed("ui_left"): input.x -= 1.0
    if Input.is_action_pressed("ui_right"): input.x += 1.0
    input = input.limit_length(1.0)
    var direction := Vector3(input.x, 0, input.y)
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if direction.length() > 0.1:
        look_at(global_position + direction, Vector3.UP)
    move_and_slide()
