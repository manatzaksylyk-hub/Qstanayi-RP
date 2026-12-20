extends CharacterBody3D

@export var speed: float = 5.5
@export var gravity: float = 18.0
var joystick := Vector2.ZERO
var active_finger := -1
var joystick_center := Vector2(112, 0)
var screen_size := Vector2(1280, 720)

func _ready() -> void:
    screen_size = get_viewport().get_visible_rect().size
    joystick_center = Vector2(118, screen_size.y - 118)
    _build_player_appearance()

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    return material

func _build_player_appearance() -> void:
    var outfit := _mat(Color(0.035, 0.045, 0.065))
    var skin := _mat(Color(0.68, 0.49, 0.36))
    var shoe_mat := _mat(Color(0.88, 0.89, 0.9))
    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.31
    torso_mesh.height = 0.86
    torso.mesh = torso_mesh
    torso.material_override = outfit
    torso.position.y = 1.12
    add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.2
    head_mesh.height = 0.4
    head.mesh = head_mesh
    head.material_override = skin
    head.position.y = 1.8
    add_child(head)
    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.205
    hair_mesh.height = 0.18
    hair.mesh = hair_mesh
    hair.material_override = _mat(Color(0.025, 0.022, 0.02))
    hair.position = Vector3(0, 1.94, 0.025)
    add_child(hair)
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.105
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.material_override = outfit
        arm.position = Vector3(side * 0.38, 1.12, 0)
        add_child(arm)
        var hand := MeshInstance3D.new()
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.09
        hand.mesh = hand_mesh
        hand.material_override = skin
        hand.position = Vector3(side * 0.39, 0.72, 0)
        add_child(hand)
        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.14
        leg_mesh.height = 0.8
        leg.mesh = leg_mesh
        leg.material_override = outfit
        leg.position = Vector3(side * 0.16, 0.43, 0)
        add_child(leg)
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.23, 0.13, 0.35)
        shoe.mesh = shoe_mesh
        shoe.material_override = shoe_mat
        shoe.position = Vector3(side * 0.16, 0.08, -0.07)
        add_child(shoe)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < screen_size.x * 0.48 and event.position.y > screen_size.y * 0.48 and active_finger == -1:
            active_finger = event.index
            _update_joystick(event.position)
        elif not event.pressed and event.index == active_finger:
            active_finger = -1
            joystick = Vector2.ZERO
    elif event is InputEventScreenDrag and event.index == active_finger:
        _update_joystick(event.position)
    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_W or event.keycode == KEY_UP:
            joystick.y = -1
        elif event.keycode == KEY_S or event.keycode == KEY_DOWN:
            joystick.y = 1
        elif event.keycode == KEY_A or event.keycode == KEY_LEFT:
            joystick.x = -1
        elif event.keycode == KEY_D or event.keycode == KEY_RIGHT:
            joystick.x = 1

func _update_joystick(pos: Vector2) -> void:
    var delta := pos - joystick_center
    joystick = (delta / 62.0).limit_length(1.0)

func _physics_process(delta: float) -> void:
    var input_dir := joystick
    if Input.is_action_pressed("ui_up"): input_dir.y = -1
    if Input.is_action_pressed("ui_down"): input_dir.y = 1
    if Input.is_action_pressed("ui_left"): input_dir.x = -1
    if Input.is_action_pressed("ui_right"): input_dir.x = 1
    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
