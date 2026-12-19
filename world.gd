extends Node3D

func _ready() -> void:
    _make_city()
    _make_lighting()
    _make_hud()

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Color, collision := false) -> void:
    var holder: Node3D
    if collision:
        var body := StaticBody3D.new()
        body.name = name
        parent.add_child(body)
        holder = body
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        shape.position = Vector3(0, size.y * 0.5, 0)
        body.add_child(shape)
    else:
        holder = Node3D.new()
        holder.name = name
        parent.add_child(holder)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    mesh_instance.material_override = material
    mesh_instance.position = Vector3(0, size.y * 0.5, 0)
    holder.add_child(mesh_instance)
    holder.position = pos

func _make_city() -> void:
    var ground := MeshInstance3D.new()
    var ground_mesh := PlaneMesh.new()
    ground_mesh.size = Vector2(240, 240)
    ground.mesh = ground_mesh
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.25, 0.32, 0.27)
    ground.material_override = ground_mat
    add_child(ground)
    var ground_body := StaticBody3D.new()
    ground_body.name = "GroundCollision"
    add_child(ground_body)
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(240, 0.5, 240)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.25
    ground_body.add_child(ground_collision)
    _box(self, "Main avenue", Vector3(0, 0.015, 0), Vector3(13, 0.03, 240), Color(0.12, 0.13, 0.15))
    _box(self, "Cross street", Vector3(0, 0.02, 0), Vector3(240, 0.04, 12), Color(0.12, 0.13, 0.15))
    _box(self, "Central street", Vector3(42, 0.02, 0), Vector3(9, 0.04, 240), Color(0.14, 0.15, 0.17))
    _box(self, "Cross street east", Vector3(0, 0.02, -42), Vector3(240, 0.04, 9), Color(0.14, 0.15, 0.17))
    for i in range(-4, 5):
        for j in range(-4, 5):
            if abs(i) < 1 and abs(j) < 1:
                continue
            var x := float(i) * 27.0 + 12.0
            var z := float(j) * 27.0 + 12.0
            var height := 7.0 + float((abs(i * 7 + j * 3) % 5)) * 2.3
            var width := 10.0 + float(abs(i + j) % 3) * 2.0
            var shade := 0.48 + float(abs(i * 2 + j) % 4) * 0.07
            var tint := Color(shade, shade * 0.91, shade * 0.78)
            _box(self, "Building_%d_%d" % [i, j], Vector3(x, 0, z), Vector3(width, height, 12), tint, true)
    for k in range(-5, 6):
        _box(self, "Lane_mark_%d" % k, Vector3(0, 0.05, float(k) * 18.0), Vector3(0.35, 0.025, 7), Color(0.9, 0.85, 0.62))
    _box(self, "Park grass", Vector3(-34, 0.025, 34), Vector3(26, 0.05, 26), Color(0.16, 0.38, 0.19))
    for t in range(8):
        _box(self, "Park tree trunk %d" % t, Vector3(-44.0 + float(t % 4) * 7.0, 0, 26.0 + float(t / 4) * 13.0), Vector3(0.7, 3.0, 0.7), Color(0.28, 0.17, 0.1))
        _box(self, "Park tree crown %d" % t, Vector3(-44.0 + float(t % 4) * 7.0, 3.0, 26.0 + float(t / 4) * 13.0), Vector3(3.2, 3.2, 3.2), Color(0.1, 0.31, 0.15))

func _make_lighting() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.38, 0.61, 0.82)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.58, 0.68, 0.82)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.shadow_enabled = true
    add_child(sun)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "QSTANAYI RP  •  КОСТАНАЙ"
    title.position = Vector2(20, 22)
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "ТЕСТОВЫЙ ГОРОД  |  ВЕРСИЯ 0.2"
    subtitle.position = Vector2(22, 58)
    subtitle.add_theme_font_size_override("font_size", 14)
    subtitle.add_theme_color_override("font_color", Color(0.85, 0.91, 1))
    layer.add_child(subtitle)
    var joystick := Label.new()
    joystick.text = "◉"
    joystick.position = Vector2(48, 1080)
    joystick.add_theme_font_size_override("font_size", 68)
    joystick.add_theme_color_override("font_color", Color(0.85, 0.92, 1, 0.65))
    layer.add_child(joystick)
    var move := Label.new()
    move.text = "ДЛЯ ДВИЖЕНИЯ — ВЕДИ ПАЛЬЦЕМ СЛЕВА"
    move.position = Vector2(18, 1185)
    move.add_theme_font_size_override("font_size", 13)
    move.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(move)
