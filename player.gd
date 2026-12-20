extends CharacterBody3D

@export var walk_speed: float = 5.2
@export var run_speed: float = 8.0
@export var gravity: float = 18.0

var joystick := Vector2.ZERO
var active_finger := -1
var screen_size := Vector2(1280, 720)
var joystick_center := Vector2(112, 602)
var running := false
var _stick: Panel
var _camera: Camera3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _walk_clock := 0.0
var _driving := false
var _active_vehicle: Node3D
var _vehicle_speed := 0.0
var _vehicle_yaw := 0.0
var _vehicle_hint: Label
var _exit_button: Button

func _ready() -> void:
    screen_size = get_viewport().get_visible_rect().size
    joystick_center = Vector2(108, screen_size.y - 108)
    _camera = get_node_or_null("Camera3D")
    _build_player_appearance()
    _build_mobile_controls()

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
        if side < 0:
            _left_arm = arm
        else:
            _right_arm = arm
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
        if side < 0:
            _left_leg = leg
        else:
            _right_leg = leg
        add_child(leg)
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.23, 0.13, 0.35)
        shoe.mesh = shoe_mesh
        shoe.material_override = shoe_mat
        shoe.position = Vector3(side * 0.16, 0.08, -0.07)
        add_child(shoe)

func enter_vehicle(vehicle: Node3D) -> void:
    if vehicle == null:
        return
    _active_vehicle = vehicle
    _driving = true
    _vehicle_speed = 0.0
    _vehicle_yaw = vehicle.rotation.y
    visible = false
    if _vehicle_hint != null:
        _vehicle_hint.visible = true
        _vehicle_hint.text = "АВТО: 0 КМ/Ч"

func exit_vehicle() -> void:
    if not _driving or _active_vehicle == null:
        return
    global_position = _active_vehicle.global_position + Vector3(2.4, 0.0, 0.0)
    visible = true
    _driving = false
    _active_vehicle = null
    _vehicle_speed = 0.0
    if _vehicle_hint != null:
        _vehicle_hint.visible = false

func _build_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 5
    add_child(layer)

    var base := Panel.new()
    base.position = joystick_center - Vector2(72, 72)
    base.size = Vector2(144, 144)
    var base_style := StyleBoxFlat.new()
    base_style.bg_color = Color(0.03, 0.06, 0.1, 0.34)
    base_style.border_color = Color(0.8, 0.9, 1.0, 0.55)
    base_style.set_border_width_all(2)
    base_style.set_corner_radius_all(72)
    base.add_theme_stylebox_override("panel", base_style)
    layer.add_child(base)

    _stick = Panel.new()
    _stick.size = Vector2(58, 58)
    _stick.position = joystick_center - Vector2(29, 29)
    var knob_style := StyleBoxFlat.new()
    knob_style.bg_color = Color(0.72, 0.84, 0.96, 0.68)
    knob_style.border_color = Color(1, 1, 1, 0.8)
    knob_style.set_border_width_all(2)
    knob_style.set_corner_radius_all(29)
    _stick.add_theme_stylebox_override("panel", knob_style)
    layer.add_child(_stick)

    var run_button := Button.new()
    run_button.text = "БЕГ"
    run_button.position = Vector2(screen_size.x - 128, screen_size.y - 118)
    run_button.size = Vector2(100, 82)
    run_button.add_theme_font_size_override("font_size", 20)
    layer.add_child(run_button)
    run_button.button_down.connect(func(): running = true)
    run_button.button_up.connect(func(): running = false)

    _exit_button = Button.new()
    _exit_button.text = "ВЫЙТИ ИЗ АВТО"
    _exit_button.position = Vector2(screen_size.x - 190, screen_size.y - 215)
    _exit_button.size = Vector2(165, 54)
    _exit_button.add_theme_font_size_override("font_size", 15)
    _exit_button.visible = false
    layer.add_child(_exit_button)
    _exit_button.pressed.connect(func(): exit_vehicle())
    _vehicle_hint = Label.new()
    _vehicle_hint.text = "АВТО: 0 КМ/Ч"
    _vehicle_hint.position = Vector2(screen_size.x - 245, screen_size.y - 270)
    _vehicle_hint.add_theme_font_size_override("font_size", 18)
    _vehicle_hint.add_theme_color_override("font_color", Color(1.0, 0.9, 0.35))
    _vehicle_hint.visible = false
    layer.add_child(_vehicle_hint)
    var hint := Label.new()
    hint.text = "ДВИЖЕНИЕ"
    hint.position = Vector2(42, screen_size.y - 202)
    hint.add_theme_font_size_override("font_size", 13)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.78))
    layer.add_child(hint)

func _process(_delta: float) -> void:
    if _exit_button != null:
        _exit_button.visible = _driving

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < screen_size.x * 0.48 and event.position.y > screen_size.y * 0.48 and active_finger == -1:
            active_finger = event.index
            _update_joystick(event.position)
        elif not event.pressed and event.index == active_finger:
            active_finger = -1
            joystick = Vector2.ZERO
            _move_stick(Vector2.ZERO)
    elif event is InputEventScreenDrag and event.index == active_finger:
        _update_joystick(event.position)

func _update_joystick(pos: Vector2) -> void:
    var delta := pos - joystick_center
    joystick = (delta / 62.0).limit_length(1.0)
    _move_stick(joystick)

func _move_stick(value: Vector2) -> void:
    if _stick != null:
        _stick.position = joystick_center + value * 42.0 - _stick.size * 0.5

func _physics_process(delta: float) -> void:
    if _driving and _active_vehicle != null:
        var steer := joystick.x + Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
        var throttle := joystick.y + Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
        if running:
            throttle = maxf(throttle, 1.0)
        throttle = clampf(throttle, -1.0, 1.0)
        var car := _active_vehicle
        var accel_value: float = float(car.get_meta("handling_accel", 2900.0))
        var drag_value: float = float(car.get_meta("handling_drag", 2.2))
        var grip_value: float = float(car.get_meta("handling_grip", 0.8))
        var brake_value: float = float(car.get_meta("handling_brake", 0.75))
        var max_speed := clampf(25.0 + accel_value / 250.0, 28.0, 42.0)
        var acceleration := clampf(accel_value / 115.0, 18.0, 34.0)
        if absf(throttle) > 0.05:
            var target_speed := throttle * max_speed
            var rate := acceleration if signf(target_speed) == signf(_vehicle_speed) or absf(_vehicle_speed) < 0.5 else 24.0 * brake_value
            _vehicle_speed = move_toward(_vehicle_speed, target_speed, rate * delta)
        else:
            _vehicle_speed = move_toward(_vehicle_speed, 0.0, (drag_value * 2.0 + 3.0) * delta)
        var speed_factor := clampf(absf(_vehicle_speed) / 12.0, 0.0, 1.0)
        _vehicle_yaw -= steer * speed_factor * lerpf(0.65, 1.9, grip_value) * delta
        _active_vehicle.rotation.y = _vehicle_yaw
        var forward := -_active_vehicle.global_transform.basis.z
        _active_vehicle.global_position += forward * _vehicle_speed * delta
        global_position = _active_vehicle.global_position
        if _vehicle_hint != null:
            _vehicle_hint.text = "АВТО: %d КМ/Ч" % int(absf(_vehicle_speed) * 3.6)
        if _camera != null:
            _camera.position = Vector3(0, 5.0, 9.5)
            _camera.rotation_degrees = Vector3(-24, 0, 0)
        return

    var input_dir := joystick
    input_dir.x += Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    input_dir.y += Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    input_dir = input_dir.limit_length(1.0)
    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
    var current_speed := run_speed if running or Input.is_key_pressed(KEY_SHIFT) else walk_speed
    velocity.x = direction.x * current_speed
    velocity.z = direction.z * current_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    var moving := direction.length() > 0.05
    if moving:
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 9.0)
        _walk_clock += delta * (10.0 if current_speed > walk_speed else 7.0)
    else:
        _walk_clock = lerp(_walk_clock, 0.0, delta * 8.0)
    var swing := sin(_walk_clock) * (0.62 if moving else 0.0)
    if _left_leg != null:
        _left_leg.rotation.x = swing
        _right_leg.rotation.x = -swing
        _left_arm.rotation.x = -swing * 0.72
        _right_arm.rotation.x = swing * 0.72
    move_and_slide()
