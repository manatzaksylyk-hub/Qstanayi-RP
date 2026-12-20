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
