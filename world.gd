extends Node3D

func _ready() -> void:
    _make_city()
    _make_lighting()
    _make_people()
    _make_vehicle(Vector3(9, 0, -7), Color(0.025, 0.045, 0.09), "BMW")
    _make_vehicle(Vector3(-16, 0, 13), Color(0.78, 0.8, 0.84), "Chevrolet Cobalt")
    _make_vehicle(Vector3(15, 0, 16), Color(0.12, 0.28, 0.58), "Chevrolet Cobalt")
    _make_vehicle(Vector3(-28, 0, -5), Color(0.72, 0.08, 0.06), "Sedan")
    _make_hud()

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    return mat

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
        shape.position.y = size.y * 0.5
        body.add_child(shape)
    else:
        holder = Node3D.new()
        holder.name = name
        parent.add_child(holder)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = _material(color)
    mesh_instance.position.y = size.y * 0.5
    holder.add_child(mesh_instance)
    holder.position = pos

func _make_city() -> void:
    var ground := MeshInstance3D.new()
    var ground_mesh := PlaneMesh.new()
    ground_mesh.size = Vector2(240, 240)
    ground.mesh = ground_mesh
    ground.material_override = _material(Color(0.31, 0.37, 0.32))
    add_child(ground)
    var ground_body := StaticBody3D.new()
    add_child(ground_body)
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = Vector3(240, 0.5, 240)
    ground_shape.shape = ground_box
    ground_shape.position.y = -0.25
    ground_body.add_child(ground_shape)

    _box(self, "Main avenue", Vector3(0, 0.015, 0), Vector3(14, 0.03, 240), Color(0.105, 0.115, 0.13))
    _box(self, "Cross street", Vector3(0, 0.02, 0), Vector3(240, 0.04, 13), Color(0.105, 0.115, 0.13))
    _box(self, "Central street", Vector3(42, 0.02, 0), Vector3(9, 0.04, 240), Color(0.14, 0.15, 0.17))
    _box(self, "Cross street east", Vector3(0, 0.02, -42), Vector3(240, 0.04, 9), Color(0.14, 0.15, 0.17))
    for k in range(-6, 7):
        _box(self, "Lane mark A %d" % k, Vector3(0, 0.05, float(k) * 17.0), Vector3(0.3, 0.025, 6), Color(0.94, 0.86, 0.61))
        _box(self, "Lane mark B %d" % k, Vector3(float(k) * 17.0, 0.05, 0), Vector3(6, 0.025, 0.3), Color(0.94, 0.86, 0.61))

    for i in range(-4, 5):
        for j in range(-4, 5):
            if abs(i) < 1 and abs(j) < 1:
                continue
            var x := float(i) * 27.0 + 12.0
            var z := float(j) * 27.0 + 12.0
            var height := 9.0 + float(abs(i * 7 + j * 3) % 5) * 2.4
            var width := 11.0 + float(abs(i + j) % 3) * 2.0
            var shade := 0.52 + float(abs(i * 2 + j) % 4) * 0.055
            var tint := Color(shade, shade * 0.91, shade * 0.8)
            _box(self, "Building_%d_%d" % [i, j], Vector3(x, 0, z), Vector3(width, height, 12), tint, true)
            _box(self, "Roof_%d_%d" % [i, j], Vector3(x, height, z), Vector3(width + 0.5, 0.5, 12.5), Color(0.22, 0.25, 0.29))
            _make_building_details(x, z, width, height, i, j)

    _box(self, "Kostanay landmark base", Vector3(-23, 0, -24), Vector3(18, 0.7, 11), Color(0.72, 0.72, 0.66))
    _box(self, "Kostanay landmark tower", Vector3(-23, 0.7, -24), Vector3(2.5, 15, 2.5), Color(0.78, 0.79, 0.77))
    _box(self, "Kostanay sign", Vector3(-23, 16, -24), Vector3(11, 1.1, 0.45), Color(0.12, 0.32, 0.62))

    _box(self, "Park grass", Vector3(-34, 0.025, 34), Vector3(26, 0.05, 26), Color(0.15, 0.34, 0.18))
    for t in range(8):
        var tx := -44.0 + float(t % 4) * 7.0
        var tz := 26.0 + float(t / 4) * 13.0
        _box(self, "Park tree trunk %d" % t, Vector3(tx, 0, tz), Vector3(0.7, 3.0, 0.7), Color(0.28, 0.17, 0.1))
        _box(self, "Park tree crown %d" % t, Vector3(tx, 3.0, tz), Vector3(3.2, 3.2, 3.2), Color(0.1, 0.31, 0.15))

func _make_building_details(x: float, z: float, width: float, height: float, bi: int, bj: int) -> void:
    var floors := int(height / 2.8)
    var cols := int(width / 2.4)
    var glass := Color(0.12, 0.25, 0.34)
    var frame := Color(0.82, 0.79, 0.7)
    for floor_index in range(floors):
        for col in range(cols):
            var wx := x - width * 0.5 + 1.5 + float(col) * 2.4
            var wy := 1.8 + float(floor_index) * 2.65
            _box(self, "Window_%d_%d_%d_%d" % [bi, bj, floor_index, col], Vector3(wx, wy, z - 6.08), Vector3(1.25, 1.25, 0.12), glass)
            _box(self, "WindowFrame_%d_%d_%d_%d" % [bi, bj, floor_index, col], Vector3(wx, wy + 0.72, z - 6.13), Vector3(1.48, 0.09, 0.1), frame)
            _box(self, "BackWindow_%d_%d_%d_%d" % [bi, bj, floor_index, col], Vector3(wx, wy, z + 6.08), Vector3(1.25, 1.25, 0.12), glass)
            if floor_index > 0 and (col + bi + bj) % 2 == 0:
                _box(self, "BalconyFloor_%d_%d_%d_%d" % [bi, bj, floor_index, col], Vector3(wx, wy - 0.85, z - 6.65), Vector3(1.75, 0.12, 1.0), Color(0.66, 0.65, 0.6))
                _box(self, "BalconyRail_%d_%d_%d_%d" % [bi, bj, floor_index, col], Vector3(wx, wy - 0.35, z - 7.08), Vector3(1.7, 0.65, 0.08), Color(0.28, 0.3, 0.32))
    _box(self, "ShopGlass_%d_%d" % [bi, bj], Vector3(x, 1.15, z - 6.12), Vector3(width * 0.62, 2.1, 0.14), Color(0.16, 0.28, 0.34))
    _box(self, "EntranceDoor_%d_%d" % [bi, bj], Vector3(x + width * 0.34, 1.05, z - 6.22), Vector3(1.05, 2.0, 0.12), Color(0.25, 0.34, 0.38))
    _box(self, "ShopCanopy_%d_%d" % [bi, bj], Vector3(x, 2.35, z - 6.55), Vector3(width * 0.75, 0.18, 0.9), Color(0.17, 0.29, 0.42))

func _make_people() -> void:
    var positions := [Vector3(-7, 0.9, -5), Vector3(-12, 0.9, -9), Vector3(16, 0.9, 7)]
    var colors := [Color(0.09, 0.1, 0.13), Color(0.82, 0.83, 0.85), Color(0.18, 0.22, 0.3)]
    for i in range(positions.size()):
        var person := Node3D.new()
        person.position = positions[i]
        add_child(person)
        var body := MeshInstance3D.new()
        var capsule := CapsuleMesh.new()
        capsule.radius = 0.38
        capsule.height = 1.65
        body.mesh = capsule
        body.material_override = _material(colors[i])
        body.position.y = 0.82
        person.add_child(body)
        var head := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.22
        sphere.height = 0.44
        head.mesh = sphere
        head.material_override = _material(Color(0.78, 0.62, 0.49))
        head.position.y = 1.78
        person.add_child(head)

func _make_vehicle(pos: Vector3, paint: Color, model_name: String) -> void:
    var car := Node3D.new()
    car.position = pos
    add_child(car)
    # Low sedan body with bonnet, cabin and boot.
    _box(car, "Sedan lower body", Vector3(0, 0.52, 0), Vector3(4.35, 0.68, 1.92), paint)
    _box(car, "Bonnet", Vector3(0, 0.78, -1.35), Vector3(2.0, 0.28, 0.78), paint)
    _box(car, "Boot", Vector3(0, 0.78, 1.42), Vector3(1.95, 0.3, 0.62), paint)
    _box(car, "Cabin", Vector3(0, 1.13, 0.05), Vector3(2.35, 0.78, 1.62), Color(0.07, 0.12, 0.17))
    _box(car, "Windshield", Vector3(0, 1.18, -0.79), Vector3(1.92, 0.55, 0.055), Color(0.32, 0.48, 0.59))
    _box(car, "Rear window", Vector3(0, 1.18, 0.88), Vector3(1.88, 0.5, 0.055), Color(0.25, 0.38, 0.49))
    _box(car, "Front grille", Vector3(0, 0.56, -2.19), Vector3(0.9, 0.24, 0.055), Color(0.035, 0.04, 0.05))
    if model_name == "Chevrolet Cobalt":
        # Distinctive compact Cobalt front details and gold bowtie badge.
        _box(car, "Cobalt upper grille", Vector3(0, 0.79, -2.19), Vector3(1.18, 0.12, 0.055), Color(0.045, 0.05, 0.06))
        _box(car, "Chevrolet gold bowtie", Vector3(0, 0.72, -2.235), Vector3(0.34, 0.12, 0.035), Color(0.92, 0.66, 0.12))
        _box(car, "Cobalt front bumper", Vector3(0, 0.38, -2.12), Vector3(1.85, 0.18, 0.16), Color(0.07, 0.075, 0.08))
        for side in [-1.0, 1.0]:
            _box(car, "Cobalt mirror", Vector3(side * 1.2, 1.12, -0.48), Vector3(0.28, 0.16, 0.24), paint)
            _box(car, "Cobalt door trim", Vector3(side * 1.01, 0.72, 0.05), Vector3(0.035, 0.07, 1.1), Color(0.12, 0.12, 0.13))
    for side in [-1.0, 1.0]:
        _box(car, "Headlight", Vector3(side * 0.7, 0.67, -2.18), Vector3(0.48, 0.2, 0.07), Color(0.9, 0.92, 0.82))
        _box(car, "Tail light", Vector3(side * 0.72, 0.68, 1.99), Vector3(0.45, 0.2, 0.07), Color(0.7, 0.035, 0.025))
    for x in [-1.4, 1.4]:
        for z in [-0.72, 0.72]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.39
            cylinder.bottom_radius = 0.39
            cylinder.height = 0.24
            wheel.mesh = cylinder
            wheel.material_override = _material(Color(0.025, 0.025, 0.03))
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, 0.4, z)
            car.add_child(wheel)
    var badge := Label3D.new()
    badge.text = model_name
    badge.position = Vector3(0, 2.05, 0)
    badge.font_size = 32
    badge.pixel_size = 0.006
    badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    badge.modulate = Color.WHITE
    car.add_child(badge)

func _make_lighting() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.38, 0.61, 0.82)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.65, 0.7, 0.78)
    environment.ambient_light_energy = 0.85
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.shadow_enabled = true
    add_child(sun)

func _panel(layer: CanvasLayer, pos: Vector2, size: Vector2, color: Color) -> Panel:
    var panel := Panel.new()
    panel.position = pos
    panel.size = size
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 12
    style.corner_radius_top_right = 12
    style.corner_radius_bottom_left = 12
    style.corner_radius_bottom_right = 12
    panel.add_theme_stylebox_override("panel", style)
    layer.add_child(panel)
    return panel

func _label(layer: CanvasLayer, value: String, pos: Vector2, font_size: int, color: Color) -> void:
    var label := Label.new()
    label.text = value
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
    label.add_theme_constant_override("shadow_offset_x", 2)
    label.add_theme_constant_override("shadow_offset_y", 2)
    layer.add_child(label)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _panel(layer, Vector2(18, 18), Vector2(250, 54), Color(0.025, 0.04, 0.07, 0.78))
    _label(layer, "◉  КОСТАНАЙ  |  QSTANAYI RP", Vector2(32, 30), 20, Color.WHITE)
    _panel(layer, Vector2(310, 18), Vector2(480, 112), Color(0.025, 0.04, 0.07, 0.68))
    _label(layer, "[Qstanayi RP] Добро пожаловать на сервер!", Vector2(326, 30), 17, Color(0.3, 0.8, 1))
    _label(layer, "[VIP] Продам BMW M5 • [Игрок] Куплю бизнес", Vector2(326, 58), 15, Color.WHITE)
    _panel(layer, Vector2(1000, 18), Vector2(260, 118), Color(0.025, 0.04, 0.07, 0.78))
    var logo := TextureRect.new()
    logo.texture = load("res://assets/qstanayi_logo.svg")
    logo.position = Vector2(1010, 20)
    logo.size = Vector2(238, 53)
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    layer.add_child(logo)
    _label(layer, "2 500 000 ₸", Vector2(1020, 75), 23, Color(0.25, 1, 0.55))
    _label(layer, "♥ 100     ◆ 100", Vector2(1020, 105), 17, Color.WHITE)
    _panel(layer, Vector2(18, 365), Vector2(170, 48), Color(0.025, 0.04, 0.07, 0.72))
    _label(layer, "☰  Меню", Vector2(34, 374), 20, Color.WHITE)
    _panel(layer, Vector2(18, 420), Vector2(205, 48), Color(0.025, 0.04, 0.07, 0.72))
    _label(layer, "♙  Безопасность", Vector2(34, 429), 18, Color.WHITE)
    _panel(layer, Vector2(18, 475), Vector2(170, 48), Color(0.025, 0.04, 0.07, 0.72))
    _label(layer, "🎁  Промокод", Vector2(34, 484), 18, Color.WHITE)
    _panel(layer, Vector2(18, 610), Vector2(210, 54), Color(0.025, 0.04, 0.07, 0.72))
    _label(layer, "●  Зелёная зона", Vector2(34, 622), 19, Color(0.25, 1, 0.55))
    _panel(layer, Vector2(1090, 555), Vector2(150, 110), Color(0.025, 0.04, 0.07, 0.55))
    _label(layer, "🚗     Машина", Vector2(1105, 590), 19, Color.WHITE)
    _label(layer, "◉", Vector2(74, 545), 92, Color(0.88, 0.93, 1, 0.52))
    _label(layer, "БЕГ", Vector2(1175, 675), 14, Color.WHITE)
