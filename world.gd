extends Node3D


var _interaction_button: Button
var _nearby_service := ""
var _money := 2500000
var _taxi_shift := false
var _police_member := false
var _shift_clock := 0.0
var _taxi_orders := 0
var _money_label: Label
var _job_label: Label
var _vehicles: Array[Node3D] = []

func _process(delta: float) -> void:
    if _taxi_shift:
        _shift_clock += delta
        if _shift_clock >= 20.0:
            _shift_clock -= 20.0
            _taxi_orders += 1
            _money += 2500
            _refresh_economy_hud()
            _show_toast("Заказ такси выполнен: +2 500 ₸")

    var player := get_node_or_null("Player") as Node3D
    if player == null or _interaction_button == null:
        return
    var closest := 9999.0
    _nearby_service = ""
    var player_pos := Vector2(player.global_position.x, player.global_position.z)
    for car in _vehicles:
        if is_instance_valid(car):
            var car_pos := Vector2(car.global_position.x, car.global_position.z)
            var car_distance := player_pos.distance_to(car_pos)
            if car_distance < closest:
                closest = car_distance
                _nearby_service = "vehicle"
    var services := [
        {"id": "hospital", "pos": Vector3(66, 0, -48)},
        {"id": "police", "pos": Vector3(-66, 0, -45)},
        {"id": "fuel", "pos": Vector3(66, 0, 43)},
        {"id": "taxi", "pos": Vector3(-66, 0, 47)},
        {"id": "dealer", "pos": Vector3(0, 0, 58)}
    ]
    for service in services:
        var service_pos: Vector3 = service.pos
        var distance := player_pos.distance_to(Vector2(service_pos.x, service_pos.z))
        if distance < closest:
            closest = distance
            _nearby_service = service.id
    _interaction_button.visible = closest < 7.5
    if _interaction_button.visible:
        match _nearby_service:
            "vehicle": _interaction_button.text = "🚗  СЕСТЬ В МАШИНУ"
            "hospital": _interaction_button.text = "✚  БОЛЬНИЦА"
            "police": _interaction_button.text = "★  УСТРОИТЬСЯ В ПОЛИЦИЮ"
            "fuel": _interaction_button.text = "⛽  ЗАПРАВИТЬСЯ"
            "taxi": _interaction_button.text = "🚕  РАБОТА В ТАКСИ"
            "dealer": _interaction_button.text = "🚘  КУПИТЬ CHEVROLET COBALT"

func _interact_with_service() -> void:
    if _nearby_service == "vehicle":
        var player := get_node_or_null("Player")
        var nearest: Node3D = null
        var nearest_distance := 9999.0
        if player != null:
            for car in _vehicles:
                if is_instance_valid(car):
                    var d := player.global_position.distance_to(car.global_position)
                    if d < nearest_distance:
                        nearest_distance = d
                        nearest = car
        if nearest != null and player.has_method("enter_vehicle"):
            player.enter_vehicle(nearest)
            _interaction_button.visible = false
            _show_toast("Ты сел в автомобиль. Джойстик — руль, БЕГ — газ, кнопка ВЫЙТИ — выход.")
        return
    match _nearby_service:
        "hospital":
            _show_toast("Больница: врачебная помощь будет доступна здесь.")
        "police":
            _police_member = true
            _refresh_economy_hud()
            _show_toast("Ты вступил в полицию. Система рангов будет добавлена позже.")
        "fuel":
            _show_toast("АЗС: подъедь на машине к колонке для заправки.")
        "taxi":
            _taxi_shift = not _taxi_shift
            _shift_clock = 0.0
            _refresh_economy_hud()
            _show_toast("Смена такси началась. Заказы и оплата каждые 20 секунд." if _taxi_shift else "Смена такси завершена.")
        "dealer":
            if _money >= 850000:
                _money -= 850000
                _make_vehicle(Vector3(4, 0, 63), Color(0.78, 0.8, 0.84), "Chevrolet Cobalt")
                _refresh_economy_hud()
                _show_toast("Chevrolet Cobalt куплен за 850 000 ₸!")
            else:
                _show_toast("Недостаточно денег. Нужно 850 000 ₸.")
        _:
            _show_toast("Подойди ближе к городской службе.")

func _refresh_economy_hud() -> void:
    if _money_label != null:
        _money_label.text = "%s ₸" % _format_money(_money)
    if _job_label != null:
        _job_label.text = ("🚕 ТАКСИ: смена активна | заказов: %d" % _taxi_orders) if _taxi_shift else ("🚔 ПОЛИЦИЯ: служба" if _police_member else "РАБОТА: не выбрана")

func _format_money(value: int) -> String:
    var digits := str(value)
    var result := ""
    var count := 0
    for i in range(digits.length() - 1, -1, -1):
        result = digits[i] + result
        count += 1
        if count == 3 and i > 0:
            result = " " + result
            count = 0
    return result

func _ready() -> void:
    _make_city()
    _make_starting_district()
    _make_kostanay_road_network()
    _make_kostanay_landmarks()
    _make_city_services()
    _make_street_details()
    _make_lighting()
    _make_sky_details()
    _make_people()
    _make_vehicle(Vector3(9, 0, -7), Color(0.025, 0.045, 0.09), "BMW")
    _make_vehicle(Vector3(-16, 0, 13), Color(0.78, 0.8, 0.84), "Chevrolet Cobalt")
    _make_vehicle(Vector3(15, 0, 16), Color(0.12, 0.28, 0.58), "Chevrolet Cobalt")
    _make_vehicle(Vector3(-28, 0, -5), Color(0.72, 0.08, 0.06), "Sedan")
    # ELEGY handling profile supplied for the QSTANAYI RP vehicle system.
    _make_vehicle(Vector3(26, 0, -12), Color(0.10, 0.16, 0.24), "ELEGY")
    _make_hud()

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    return mat

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Variant, collision := false) -> void:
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
    mesh_instance.material_override = color if color is StandardMaterial3D else _material(color)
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
            if (abs(i) <= 1 and abs(j) <= 1) or (i == -2 and j == -2):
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

    

    _box(self, "Park grass", Vector3(-34, 0.025, 34), Vector3(26, 0.05, 26), Color(0.15, 0.34, 0.18))
    for t in range(8):
        var tx := -44.0 + float(t % 4) * 7.0
        var tz := 26.0 + float(t / 4) * 13.0
        _box(self, "Park tree trunk %d" % t, Vector3(tx, 0, tz), Vector3(0.7, 3.0, 0.7), Color(0.28, 0.17, 0.1))
        _box(self, "Park tree crown %d" % t, Vector3(tx, 3.0, tz), Vector3(3.2, 3.2, 3.2), Color(0.1, 0.31, 0.15))





func _make_kostanay_road_network() -> void:
    # Дополнительная дорожная разметка и тротуары на главных улицах.
    for side in [-1.0, 1.0]:
        _box(self, "Sidewalk_Central_%s" % side, Vector3(42.0 + side * 7.2, 0.14, 0), Vector3(3.0, 0.28, 240), Color(0.62, 0.61, 0.57))
        _box(self, "Sidewalk_North_%s" % side, Vector3(0, 0.14, -42.0 + side * 7.2), Vector3(240, 0.28, 3.0), Color(0.62, 0.61, 0.57))
    # Разделительные линии и прерывистая разметка центральных проспектов.
    for i in range(-10, 11):
        var z := float(i) * 11.0
        if absf(z) > 10.0:
            _box(self, "Central_lane_%d" % i, Vector3(42.0, 0.065, z), Vector3(0.16, 0.035, 4.8), Color(0.92, 0.88, 0.72))
        var x := float(i) * 11.0
        if absf(x) > 10.0:
            _box(self, "North_lane_%d" % i, Vector3(x, 0.065, -42.0), Vector3(4.8, 0.035, 0.16), Color(0.92, 0.88, 0.72))
    # Светлые пешеходные переходы у второго перекрёстка.
    for n in range(8):
        var offset := float(n) * 1.35 - 4.7
        _box(self, "Central_crosswalk_%d" % n, Vector3(42.0 + offset, 0.075, -49.0), Vector3(0.72, 0.04, 3.0), Color(0.94, 0.94, 0.88))
        _box(self, "North_crosswalk_%d" % n, Vector3(49.0, 0.075, -42.0 + offset), Vector3(3.0, 0.04, 0.72), Color(0.94, 0.94, 0.88))
    # Фонари вдоль второго проспекта.
    for i in range(-5, 6):
        var z := float(i) * 21.0 - 10.0
        for side in [-1.0, 1.0]:
            var x := 42.0 + side * 9.4
            var pole := MeshInstance3D.new()
            var pole_mesh := CylinderMesh.new()
            pole_mesh.top_radius = 0.07
            pole_mesh.bottom_radius = 0.11
            pole_mesh.height = 5.4
            pole.mesh = pole_mesh
            pole.position = Vector3(x, 2.7, z)
            pole.material_override = _material(Color(0.13, 0.15, 0.18))
            add_child(pole)
            var lamp := MeshInstance3D.new()
            var lamp_mesh := SphereMesh.new()
            lamp_mesh.radius = 0.22
            lamp.mesh = lamp_mesh
            lamp.position = Vector3(x - side * 0.65, 5.2, z)
            lamp.material_override = _material(Color(1.0, 0.82, 0.52))
            add_child(lamp)

func _make_starting_district() -> void:
    # Dense, immediately visible residential blocks around the player spawn.
    var block_data := [
        {"x": -24.0, "z": -23.0, "w": 19.0, "d": 18.0, "h": 18.0, "color": Color(0.72, 0.67, 0.57)},
        {"x": 24.0, "z": -23.0, "w": 19.0, "d": 18.0, "h": 14.0, "color": Color(0.66, 0.70, 0.72)},
        {"x": -24.0, "z": 24.0, "w": 19.0, "d": 18.0, "h": 12.0, "color": Color(0.76, 0.70, 0.59)},
        {"x": 24.0, "z": 24.0, "w": 19.0, "d": 18.0, "h": 20.0, "color": Color(0.61, 0.66, 0.69)}
    ]
    for i in range(block_data.size()):
        var b: Dictionary = block_data[i]
        var x: float = b.x
        var z: float = b.z
        var w: float = b.w
        var d: float = b.d
        var h: float = b.h
        var tint: Color = b.color
        _box(self, "Residential block %d" % i, Vector3(x, 0, z), Vector3(w, h, d), tint, true)
        _box(self, "Residential roof %d" % i, Vector3(x, h, z), Vector3(w + 0.5, 0.45, d + 0.5), Color(0.22, 0.25, 0.28))
        # Front-facing rows of large windows, entrance and balconies.
        for floor in range(int(h / 3.0)):
            for col in range(5):
                var wx := x - w * 0.38 + float(col) * w * 0.19
                var wy := 2.0 + float(floor) * 3.0
                _box(self, "District window %d %d %d" % [i, floor, col], Vector3(wx, wy, z - d * 0.5 - 0.07), Vector3(2.05, 1.55, 0.12), Color(0.08, 0.19, 0.28))
                _box(self, "District balcony %d %d %d" % [i, floor, col], Vector3(wx, wy - 1.0, z - d * 0.5 - 0.7), Vector3(2.15, 0.12, 1.1), Color(0.48, 0.50, 0.49))
        _box(self, "District entrance %d" % i, Vector3(x, 1.25, z - d * 0.5 - 0.13), Vector3(2.2, 2.5, 0.2), Color(0.12, 0.22, 0.29))
        _box(self, "Entrance canopy %d" % i, Vector3(x, 2.7, z - d * 0.5 - 0.8), Vector3(4.2, 0.25, 1.5), Color(0.32, 0.37, 0.4))
    # Marked parking bays and planted courtyards along the avenues.
    for side in [-1.0, 1.0]:
        for n in range(5):
            var px := side * 13.2
            var pz := -30.0 + float(n) * 6.0
            _box(self, "Parking bay %s %d" % [side, n], Vector3(px, 0.055, pz), Vector3(2.6, 0.035, 5.0), Color(0.82, 0.83, 0.79))
    for n in range(6):
        var tx := -39.0 + float(n) * 15.0
        _box(self, "Courtyard planter %d" % n, Vector3(tx, 0.22, 39.0), Vector3(5.0, 0.44, 3.0), Color(0.20, 0.35, 0.19))
        var tree := MeshInstance3D.new()
        var tree_mesh := SphereMesh.new()
        tree_mesh.radius = 1.8
        tree.mesh = tree_mesh
        tree.position = Vector3(tx, 3.0, 39.0)
        tree.material_override = _material(Color(0.12, 0.31, 0.16))
        add_child(tree)

func _make_kostanay_landmarks() -> void:
    # Original Kostanay-inspired landmarks and the Tobol river district.
    var water := MeshInstance3D.new()
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(240, 34)
    water.mesh = water_mesh
    water.position = Vector3(0, 0.08, 103)
    water.material_override = _material(Color(0.10, 0.29, 0.40))
    add_child(water)
    _box(self, "Tobol embankment", Vector3(0, 0.18, 84), Vector3(240, 0.35, 3.2), Color(0.68, 0.63, 0.54))
    _box(self, "Tobol bridge", Vector3(0, 0.55, 68), Vector3(18, 0.6, 25), Color(0.34, 0.37, 0.40))
    for side in [-1.0, 1.0]:
        _box(self, "Bridge railing", Vector3(side * 8.5, 1.25, 68), Vector3(0.25, 1.0, 25), Color(0.72, 0.75, 0.77))

    # Central park tower landmark.
    _box(self, "Central park tower base", Vector3(-48, 0, -48), Vector3(8.0, 1.0, 8.0), Color(0.70, 0.66, 0.56))
    _box(self, "Central park tower", Vector3(-48, 1.0, -48), Vector3(3.0, 12.0, 3.0), Color(0.82, 0.79, 0.69))
    _box(self, "Tower roof", Vector3(-48, 13.0, -48), Vector3(4.0, 1.0, 4.0), Color(0.20, 0.28, 0.35))
    _box(self, "Tower clock face", Vector3(-48, 9.5, -49.56), Vector3(1.5, 1.5, 0.12), Color(0.95, 0.91, 0.78))
    _make_location_sign("КОСТАНАЙ • QSTANAYI", Vector3(-48, 15.0, -43.5), Color(0.12, 0.32, 0.62))

    # Mosque-inspired silhouette, built from original shapes.
    _box(self, "Mosque hall", Vector3(31, 0, -31), Vector3(16, 7, 12), Color(0.82, 0.78, 0.67))
    var dome := MeshInstance3D.new()
    var dome_mesh := SphereMesh.new()
    dome_mesh.radius = 4.0
    dome_mesh.height = 4.8
    dome.mesh = dome_mesh
    dome.position = Vector3(31, 8.0, -31)
    dome.material_override = _material(Color(0.15, 0.40, 0.32))
    add_child(dome)
    for side in [-1.0, 1.0]:
        var minaret := MeshInstance3D.new()
        var minaret_mesh := CylinderMesh.new()
        minaret_mesh.top_radius = 0.3
        minaret_mesh.bottom_radius = 0.65
        minaret_mesh.height = 14.0
        minaret.mesh = minaret_mesh
        minaret.position = Vector3(31 + side * 7.5, 7.0, -31)
        minaret.material_override = _material(Color(0.84, 0.80, 0.69))
        add_child(minaret)


func _make_city_services() -> void:
    # Recognizable roleplay destinations around the central city.
    _box(self, "Hospital main building", Vector3(66, 0, -57), Vector3(24, 10, 17), Color(0.78, 0.81, 0.82), true)
    _box(self, "Hospital red entrance", Vector3(66, 0, -48.2), Vector3(8, 4.2, 0.35), Color(0.72, 0.12, 0.12))
    _box(self, "Hospital cross vertical", Vector3(66, 6.5, -48.0), Vector3(1.1, 4.2, 0.2), Color(0.82, 0.08, 0.08))
    _box(self, "Hospital cross horizontal", Vector3(66, 6.5, -48.0), Vector3(4.2, 1.1, 0.2), Color(0.82, 0.08, 0.08))
    _make_location_sign("ГОРОДСКАЯ БОЛЬНИЦА", Vector3(66, 11.2, -48.0), Color(0.65, 0.08, 0.08))

    _box(self, "Police department", Vector3(-66, 0, -54), Vector3(23, 8, 17), Color(0.48, 0.56, 0.64), true)
    _box(self, "Police entrance", Vector3(-66, 0, -45.2), Vector3(7, 3.2, 0.3), Color(0.12, 0.22, 0.36))
    _make_location_sign("ПОЛИЦИЯ • 102", Vector3(-66, 9.2, -45.0), Color(0.08, 0.19, 0.36))

    _box(self, "Fuel station canopy", Vector3(66, 0, 43), Vector3(24, 0.6, 13), Color(0.12, 0.24, 0.38))
    for pump_x in [57.0, 66.0, 75.0]:
        _box(self, "Fuel pump", Vector3(pump_x, 0, 43), Vector3(1.5, 2.5, 1.4), Color(0.82, 0.84, 0.84), true)
        _box(self, "Fuel pump display", Vector3(pump_x, 2.0, 42.25), Vector3(0.85, 0.55, 0.08), Color(0.06, 0.12, 0.15))
    _make_location_sign("АЗС • QSTANAYI FUEL", Vector3(66, 5.0, 50), Color(0.12, 0.34, 0.62))

    _box(self, "Taxi office", Vector3(-66, 0, 47), Vector3(18, 6, 12), Color(0.78, 0.72, 0.48), true)
    _box(self, "Taxi roof sign", Vector3(-66, 6.5, 47), Vector3(12, 0.7, 2.0), Color(0.95, 0.72, 0.12))
    _box(self, "Car dealership", Vector3(0, 0, 58), Vector3(25, 8, 15), Color(0.30, 0.42, 0.52), true)
    _make_location_sign("АВТОСАЛОН • QSTANAYI AUTO", Vector3(0, 9.2, 50), Color(0.08, 0.25, 0.45))
    _make_location_sign("ТАКСИ • 24/7", Vector3(-66, 7.8, 41), Color(0.72, 0.43, 0.05))

func _make_location_sign(caption: String, pos: Vector3, tint: Color) -> void:
    var board := MeshInstance3D.new()
    var board_mesh := BoxMesh.new()
    board_mesh.size = Vector3(17, 1.25, 0.22)
    board.mesh = board_mesh
    board.position = pos
    board.material_override = _material(tint)
    add_child(board)
    var label := Label3D.new()
    label.text = caption
    label.position = pos + Vector3(0, 0, -0.16)
    label.font_size = 32
    label.pixel_size = 0.012
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color.WHITE
    add_child(label)

func _make_street_details() -> void:
    # Raised sidewalks beside the main roads.
    for side in [-1.0, 1.0]:
        _box(self, "Sidewalk_Main_%s" % side, Vector3(side * 9.2, 0.12, 0), Vector3(4.2, 0.24, 240), Color(0.58, 0.57, 0.53))
        _box(self, "Sidewalk_Cross_%s" % side, Vector3(0, 0.12, side * 8.8), Vector3(240, 0.24, 3.6), Color(0.58, 0.57, 0.53))
    # Zebra crossings at the central intersection.
    for n in range(7):
        var offset := float(n) * 1.55 - 4.65
        _box(self, "Crosswalk_N_%d" % n, Vector3(offset, 0.065, -8.0), Vector3(0.85, 0.035, 3.2), Color(0.92, 0.92, 0.87))
        _box(self, "Crosswalk_S_%d" % n, Vector3(offset, 0.065, 8.0), Vector3(0.85, 0.035, 3.2), Color(0.92, 0.92, 0.87))
        _box(self, "Crosswalk_E_%d" % n, Vector3(8.1, 0.065, offset), Vector3(3.2, 0.035, 0.85), Color(0.92, 0.92, 0.87))
        _box(self, "Crosswalk_W_%d" % n, Vector3(-8.1, 0.065, offset), Vector3(3.2, 0.035, 0.85), Color(0.92, 0.92, 0.87))
    # Roadside lamps with warm light heads.
    for i in range(-5, 6):
        var z := float(i) * 21.0
        for side in [-1.0, 1.0]:
            var x := side * 11.4
            var pole := MeshInstance3D.new()
            var pole_mesh := CylinderMesh.new()
            pole_mesh.top_radius = 0.07
            pole_mesh.bottom_radius = 0.11
            pole_mesh.height = 5.2
            pole.mesh = pole_mesh
            pole.position = Vector3(x, 2.6, z)
            pole.material_override = _material(Color(0.12, 0.14, 0.17))
            add_child(pole)
            _box(self, "LampArm_%d_%s" % [i, side], Vector3(x - side * 0.48, 5.05, z), Vector3(1.0, 0.09, 0.1), Color(0.12, 0.14, 0.17))
            var lamp := MeshInstance3D.new()
            var lamp_mesh := SphereMesh.new()
            lamp_mesh.radius = 0.22
            lamp.mesh = lamp_mesh
            lamp.position = Vector3(x - side * 0.9, 4.98, z)
            lamp.material_override = _material(Color(1.0, 0.78, 0.43))
            add_child(lamp)
    # Softer trees and benches in the small city park.
    for t in range(10):
        var tx := -44.0 + float(t % 5) * 5.2
        var tz := 25.0 + float(t / 5) * 12.0
        var trunk := MeshInstance3D.new()
        var trunk_mesh := CylinderMesh.new()
        trunk_mesh.top_radius = 0.18
        trunk_mesh.bottom_radius = 0.28
        trunk_mesh.height = 2.6
        trunk.mesh = trunk_mesh
        trunk.position = Vector3(tx, 1.3, tz)
        trunk.material_override = _material(Color(0.28, 0.16, 0.09))
        add_child(trunk)
        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = 1.65
        crown.mesh = crown_mesh
        crown.position = Vector3(tx, 3.25, tz)
        crown.material_override = _material(Color(0.12, 0.32, 0.16))
        add_child(crown)
    _box(self, "Park bench seat", Vector3(-34, 0.65, 34), Vector3(3.2, 0.18, 0.65), Color(0.34, 0.2, 0.11))
    _box(self, "Park bench back", Vector3(-34, 1.25, 34.28), Vector3(3.2, 0.9, 0.16), Color(0.34, 0.2, 0.11))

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
    var positions := [Vector3(-7, 0, -5), Vector3(-12, 0, -9), Vector3(16, 0, 7), Vector3(21, 0, -12), Vector3(-24, 0, 9)]
    var outfits := [Color(0.055, 0.065, 0.085), Color(0.78, 0.8, 0.82), Color(0.12, 0.19, 0.28), Color(0.42, 0.12, 0.09), Color(0.16, 0.25, 0.16)]
    for i in range(positions.size()):
        _make_humanoid(self, positions[i], outfits[i], i % 2 == 0)

func _make_humanoid(parent: Node3D, pos: Vector3, outfit: Color, moving := false) -> Node3D:
    var person := Node3D.new()
    person.position = pos
    parent.add_child(person)
    var skin := _material(Color(0.68, 0.49, 0.36))
    var clothes := _material(outfit)
    var dark := _material(Color(0.035, 0.04, 0.05))
    var shirt := MeshInstance3D.new()
    var torso := CapsuleMesh.new()
    torso.radius = 0.29
    torso.height = 0.82
    shirt.mesh = torso
    shirt.material_override = clothes
    shirt.position.y = 1.12
    person.add_child(shirt)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.19
    head_mesh.height = 0.38
    head.mesh = head_mesh
    head.material_override = skin
    head.position.y = 1.78
    person.add_child(head)
    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.195
    hair_mesh.height = 0.19
    hair.mesh = hair_mesh
    hair.material_override = dark
    hair.position = Vector3(0, 1.91, 0.025)
    person.add_child(hair)
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.105
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.material_override = clothes
        arm.position = Vector3(side * 0.37, 1.12, 0)
        arm.rotation.z = side * -0.12
        person.add_child(arm)
        var hand := MeshInstance3D.new()
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.09
        hand.mesh = hand_mesh
        hand.material_override = skin
        hand.position = Vector3(side * 0.39, 0.72, 0)
        person.add_child(hand)
        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.13
        leg_mesh.height = 0.78
        leg.mesh = leg_mesh
        leg.material_override = dark
        leg.position = Vector3(side * 0.16, 0.43, 0)
        person.add_child(leg)
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.22, 0.12, 0.34)
        shoe.mesh = shoe_mesh
        shoe.material_override = _material(Color(0.86, 0.86, 0.84))
        shoe.position = Vector3(side * 0.16, 0.08, -0.07)
        person.add_child(shoe)
    return person

func _make_vehicle(pos: Vector3, paint: Color, model_name: String) -> void:
    var car := Node3D.new()
    car.name = model_name.replace(" ", "_")
    car.position = pos
    add_child(car)
    _vehicles.append(car)

    var body_mat := _material(paint)
    var glass_mat := _material(Color(0.035, 0.075, 0.105))
    var trim_mat := _material(Color(0.025, 0.03, 0.04))
    var chrome_mat := _material(Color(0.62, 0.66, 0.69))
    var lamp_mat := _material(Color(1.0, 0.91, 0.68))
    var tail_mat := _material(Color(0.72, 0.025, 0.018))
    var is_elegy := model_name == "ELEGY"
    var roof_height := 1.02 if is_elegy else 1.10
    var cabin_length := 2.15 if is_elegy else 2.30

    # Correct sedan proportions: narrow across X and long along Z.
    _box(car, "Lower chassis", Vector3(0, 0.42, 0), Vector3(1.82, 0.42, 3.85), trim_mat)
    _box(car, "Body", Vector3(0, 0.57, 0), Vector3(1.92, 0.58, 4.25), paint)
    _box(car, "Front bonnet", Vector3(0, 0.82, -1.40), Vector3(1.78, 0.20, 1.05), paint)
    _box(car, "Rear trunk", Vector3(0, 0.79, 1.48), Vector3(1.78, 0.18, 0.82), paint)
    _box(car, "Cabin", Vector3(0, roof_height, 0.10), Vector3(1.68, 0.72, cabin_length), paint)
    _box(car, "Windshield", Vector3(0, roof_height + 0.02, -0.99), Vector3(1.48, 0.46, 0.055), glass_mat)
    _box(car, "Rear glass", Vector3(0, roof_height + 0.02, 1.18), Vector3(1.45, 0.42, 0.055), glass_mat)
    for side in [-1.0, 1.0]:
        _box(car, "Side glass", Vector3(side * 0.85, roof_height + 0.01, 0.10), Vector3(0.055, 0.42, 1.65), glass_mat)
        _box(car, "Window divider", Vector3(side * 0.89, roof_height + 0.01, 0.10), Vector3(0.07, 0.52, 0.075), trim_mat)
        _box(car, "Mirror", Vector3(side * 0.99, 0.98, -0.83), Vector3(0.22, 0.15, 0.25), body_mat)
        _box(car, "Front headlight", Vector3(side * 0.62, 0.69, -2.145), Vector3(0.48, 0.18, 0.07), lamp_mat)
        _box(car, "Rear light", Vector3(side * 0.62, 0.69, 2.145), Vector3(0.48, 0.18, 0.07), tail_mat)
        _box(car, "Door handle", Vector3(side * 0.98, 0.91, 0.10), Vector3(0.055, 0.07, 0.25), chrome_mat)
        _box(car, "Side skirt", Vector3(side * 0.94, 0.30, 0.0), Vector3(0.10, 0.13, 2.65), trim_mat)
    _box(car, "Front grille", Vector3(0, 0.56, -2.17), Vector3(0.78, 0.22, 0.06), trim_mat)
    _box(car, "Front bumper", Vector3(0, 0.35, -2.15), Vector3(1.88, 0.18, 0.16), chrome_mat)
    _box(car, "Rear bumper", Vector3(0, 0.35, 2.15), Vector3(1.88, 0.18, 0.16), chrome_mat)
    if is_elegy:
        _box(car, "Sport spoiler", Vector3(0, 1.17, 1.92), Vector3(1.72, 0.09, 0.20), trim_mat)
        for side in [-1.0, 1.0]:
            _box(car, "Spoiler support", Vector3(side * 0.52, 1.08, 1.82), Vector3(0.08, 0.18, 0.10), trim_mat)

    for x in [-0.99, 0.99]:
        for z in [-1.36, 1.36]:
            var tire := MeshInstance3D.new()
            var tire_mesh := CylinderMesh.new()
            tire_mesh.top_radius = 0.36
            tire_mesh.bottom_radius = 0.36
            tire_mesh.height = 0.25
            tire.mesh = tire_mesh
            tire.rotation_degrees.z = 90
            tire.position = Vector3(x, 0.39, z)
            tire.material_override = trim_mat
            car.add_child(tire)
            var rim := MeshInstance3D.new()
            var rim_mesh := CylinderMesh.new()
            rim_mesh.top_radius = 0.22
            rim_mesh.bottom_radius = 0.22
            rim_mesh.height = 0.27
            rim.mesh = rim_mesh
            rim.rotation_degrees.z = 90
            rim.position = Vector3(x * 1.01, 0.39, z)
            rim.material_override = chrome_mat
            car.add_child(rim)
            var hub := MeshInstance3D.new()
            var hub_mesh := CylinderMesh.new()
            hub_mesh.top_radius = 0.07
            hub_mesh.bottom_radius = 0.07
            hub_mesh.height = 0.29
            hub.mesh = hub_mesh
            hub.rotation_degrees.z = 90
            hub.position = Vector3(x * 1.02, 0.39, z)
            hub.material_override = trim_mat
            car.add_child(hub)

    var plate := Label3D.new()
    var plate_code := "COB" if model_name == "Chevrolet Cobalt" else ("ELG" if is_elegy else ("BMW" if model_name == "BMW" else "RP"))
    plate.text = "KZ 777 " + plate_code
    plate.position = Vector3(0, 0.53, -2.22)
    plate.font_size = 20
    plate.pixel_size = 0.004
    plate.modulate = Color.WHITE
    car.add_child(plate)

    if is_elegy:
        car.set_meta("handling_mass", 1350.0)
        car.set_meta("handling_turn_mass", 2800.0)
        car.set_meta("handling_drag", 2.4)
        car.set_meta("handling_accel", 3500.0)
        car.set_meta("handling_grip", 0.7)
        car.set_meta("handling_brake", 0.8)
    elif model_name == "Chevrolet Cobalt":
        car.set_meta("handling_mass", 1200.0)
        car.set_meta("handling_turn_mass", 2300.0)
        car.set_meta("handling_drag", 2.1)
        car.set_meta("handling_accel", 2900.0)
        car.set_meta("handling_grip", 0.82)
        car.set_meta("handling_brake", 0.78)
    else:
        car.set_meta("handling_mass", 1450.0)
        car.set_meta("handling_turn_mass", 3000.0)
        car.set_meta("handling_drag", 2.6)
        car.set_meta("handling_accel", 2600.0)
        car.set_meta("handling_grip", 0.76)
        car.set_meta("handling_brake", 0.72)

func _make_lighting() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.16, 0.32, 0.56)
    sky_mat.sky_horizon_color = Color(1.0, 0.55, 0.31)
    sky_mat.ground_bottom_color = Color(0.12, 0.14, 0.17)
    sky_mat.ground_horizon_color = Color(0.58, 0.43, 0.35)
    sky_mat.sun_angle_max = 18.0
    sky_mat.sun_curve = 0.12
    sky.sky_material = sky_mat
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.72
    environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.05
    environment.glow_enabled = true
    environment.glow_intensity = 0.35
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.78, 0.57, 0.43)
    environment.fog_density = 0.0018
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-18, -35, 0)
    sun.light_color = Color(1.0, 0.72, 0.52)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
    add_child(sun)
    var fill := DirectionalLight3D.new()
    fill.rotation_degrees = Vector3(-48, 145, 0)
    fill.light_color = Color(0.42, 0.58, 0.9)
    fill.light_energy = 0.28
    fill.shadow_enabled = false
    add_child(fill)


func _make_sky_details() -> void:
    # Visible warm sun disc and soft cloud clusters above the city skyline.
    var sun_mat := StandardMaterial3D.new()
    sun_mat.albedo_color = Color(1.0, 0.76, 0.36)
    sun_mat.emission_enabled = true
    sun_mat.emission = Color(1.0, 0.55, 0.20)
    sun_mat.emission_energy_multiplier = 1.8
    var sun_disc := MeshInstance3D.new()
    var sun_mesh := SphereMesh.new()
    sun_mesh.radius = 5.0
    sun_mesh.height = 10.0
    sun_disc.mesh = sun_mesh
    sun_disc.material_override = sun_mat
    sun_disc.position = Vector3(-78, 68, -115)
    add_child(sun_disc)

    var cloud_mat := StandardMaterial3D.new()
    cloud_mat.albedo_color = Color(0.92, 0.94, 0.97, 0.82)
    cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    cloud_mat.roughness = 1.0
    var cloud_positions := [
        Vector3(-62, 48, -72), Vector3(-18, 54, -96),
        Vector3(38, 50, -82), Vector3(82, 57, -35),
        Vector3(-92, 53, 18), Vector3(62, 47, 70)
    ]
    for i in range(cloud_positions.size()):
        var center: Vector3 = cloud_positions[i]
        for j in range(4):
            var puff := MeshInstance3D.new()
            var puff_mesh := SphereMesh.new()
            puff_mesh.radius = 3.0 + float((i + j) % 3) * 0.8
            puff_mesh.height = puff_mesh.radius * 0.72
            puff.mesh = puff_mesh
            puff.material_override = cloud_mat
            puff.position = center + Vector3(float(j) * 3.5 - 5.0, float(j % 2) * 1.2, 0)
            add_child(puff)

    # Additional grass islands and trees make the ground read as a real town.
    var grass_mat := _material(Color(0.18, 0.32, 0.16))
    var tree_mat := _material(Color(0.10, 0.27, 0.13))
    var trunk_mat := _material(Color(0.28, 0.17, 0.10))
    for i in range(12):
        var x := -96.0 + float((i * 37) % 190)
        var z := -92.0 + float((i * 53) % 180)
        if absf(x) < 13.0 or absf(z) < 13.0:
            continue
        var patch := MeshInstance3D.new()
        var patch_mesh := CylinderMesh.new()
        patch_mesh.top_radius = 4.0
        patch_mesh.bottom_radius = 4.0
        patch_mesh.height = 0.12
        patch.mesh = patch_mesh
        patch.position = Vector3(x, 0.06, z)
        patch.material_override = grass_mat
        add_child(patch)
        var trunk := MeshInstance3D.new()
        var trunk_mesh := CylinderMesh.new()
        trunk_mesh.top_radius = 0.18
        trunk_mesh.bottom_radius = 0.28
        trunk_mesh.height = 2.8
        trunk.mesh = trunk_mesh
        trunk.position = Vector3(x, 1.45, z)
        trunk.material_override = trunk_mat
        add_child(trunk)
        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = 1.9
        crown_mesh.height = 3.2
        crown.mesh = crown_mesh
        crown.position = Vector3(x, 3.3, z)
        crown.material_override = tree_mat
        add_child(crown)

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

var _menu_panel: Panel
var _toast_label: Label

func _show_toast(message: String) -> void:
    if _toast_label == null:
        return
    _toast_label.text = message
    _toast_label.visible = true
    get_tree().create_timer(2.5).timeout.connect(func(): _toast_label.visible = false)

func _menu_action(message: String) -> void:
    _show_toast(message)

func _toggle_menu() -> void:
    if _menu_panel != null:
        _menu_panel.visible = not _menu_panel.visible

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)

    # Compact RP minimap and location card.
    _panel(layer, Vector2(18, 18), Vector2(190, 190), Color(0.025, 0.04, 0.07, 0.88))
    _label(layer, "N", Vector2(103, 22), 20, Color.WHITE)
    _panel(layer, Vector2(31, 55), Vector2(164, 118), Color(0.12, 0.17, 0.19, 0.96))
    for i in range(4):
        var road_x := 48.0 + float(i) * 40.0
        var road := ColorRect.new()
        road.position = Vector2(road_x, 58)
        road.size = Vector2(7, 112)
        road.color = Color(0.42, 0.46, 0.45)
        layer.add_child(road)
    for i in range(3):
        var road_y := 76.0 + float(i) * 38.0
        var road := ColorRect.new()
        road.position = Vector2(33, road_y)
        road.size = Vector2(160, 6)
        road.color = Color(0.42, 0.46, 0.45)
        layer.add_child(road)
    _label(layer, "●", Vector2(105, 104), 25, Color(0.25, 0.9, 1.0))
    _label(layer, "КОСТАНАЙ", Vector2(45, 175), 14, Color.WHITE)

    # Server chat / welcome panel.
    _panel(layer, Vector2(226, 18), Vector2(545, 92), Color(0.025, 0.04, 0.07, 0.78))
    _label(layer, "QSTANAYI RP  |  Добро пожаловать!", Vector2(242, 30), 19, Color(0.35, 0.82, 1.0))
    _label(layer, "Ты находишься в Костанае. Исследуй город и найди работу.", Vector2(242, 60), 14, Color.WHITE)
    _label(layer, "Чат: локальный режим • Онлайн-сервер ещё не подключён", Vector2(242, 83), 12, Color(0.76, 0.84, 0.9))

    # Branded account panel.
    _panel(layer, Vector2(1000, 18), Vector2(262, 122), Color(0.025, 0.04, 0.07, 0.86))
    if ResourceLoader.exists("res://assets/qstanayi_logo.svg"):
        var logo := TextureRect.new()
        logo.texture = load("res://assets/qstanayi_logo.svg")
        logo.position = Vector2(1012, 22)
        logo.size = Vector2(238, 52)
        logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        layer.add_child(logo)
    else:
        _label(layer, "QSTANAYI RP", Vector2(1020, 34), 24, Color(0.25, 0.82, 1.0))
    _money_label = Label.new()
    _money_label.position = Vector2(1022, 78)
    _money_label.add_theme_font_size_override("font_size", 22)
    _money_label.add_theme_color_override("font_color", Color(0.25, 1, 0.55))
    layer.add_child(_money_label)
    _label(layer, "♥ 100     БРОНЯ 100", Vector2(1022, 108), 14, Color.WHITE)
    _refresh_economy_hud()

    # Left-side RP menu.
    var menu_items := [
        ["☰  МЕНЮ", "Открыто меню игрока."],
        ["🛒  МАГАЗИН", "Магазин будет расширен в следующем обновлении."],
        ["🚘  ТРАНСПОРТ", "Подойди к автомобилю, чтобы сесть за руль."],
        ["💼  РАБОТА", "Работа такси доступна возле жёлтого офиса."],
        ["⚙  НАСТРОЙКИ", "Настройки графики и управления добавим отдельно."]
    ]
    for i in range(menu_items.size()):
        var menu_button := Button.new()
        menu_button.text = menu_items[i][0]
        menu_button.position = Vector2(20, 232 + i * 62)
        menu_button.size = Vector2(190, 52)
        menu_button.add_theme_font_size_override("font_size", 16)
        layer.add_child(menu_button)
        if i == 0:
            menu_button.pressed.connect(_toggle_menu)
        else:
            var message: String = menu_items[i][1]
            menu_button.pressed.connect(func(): _show_toast(message))

    var action_button := Button.new()
    action_button.text = "👊  ДЕЙСТВИЕ"
    action_button.position = Vector2(1080, 570)
    action_button.size = Vector2(170, 58)
    action_button.add_theme_font_size_override("font_size", 17)
    layer.add_child(action_button)
    action_button.pressed.connect(func(): _show_toast("Персонаж готов к действию."))

    _interaction_button = Button.new()
    _interaction_button.text = "ВЗАИМОДЕЙСТВИЕ"
    _interaction_button.position = Vector2(850, 625)
    _interaction_button.size = Vector2(400, 58)
    _interaction_button.visible = false
    _interaction_button.add_theme_font_size_override("font_size", 19)
    layer.add_child(_interaction_button)
    _interaction_button.pressed.connect(_interact_with_service)

    _panel(layer, Vector2(20, 625), Vector2(210, 54), Color(0.025, 0.04, 0.07, 0.82))
    _label(layer, "📍  Костанай", Vector2(34, 632), 16, Color.WHITE)
    _label(layer, "☀  Ясно • День", Vector2(34, 653), 14, Color(1.0, 0.82, 0.35))

    _job_label = Label.new()
    _job_label.position = Vector2(820, 690)
    _job_label.size = Vector2(430, 25)
    _job_label.add_theme_font_size_override("font_size", 14)
    _job_label.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(_job_label)
    _refresh_economy_hud()

    _toast_label = Label.new()
    _toast_label.position = Vector2(340, 650)
    _toast_label.size = Vector2(500, 42)
    _toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _toast_label.add_theme_font_size_override("font_size", 17)
    _toast_label.add_theme_color_override("font_color", Color.WHITE)
    _toast_label.visible = false
    layer.add_child(_toast_label)

    _menu_panel = _panel(layer, Vector2(390, 150), Vector2(500, 430), Color(0.025, 0.04, 0.07, 0.96))
    _menu_panel.visible = false
    var title := Label.new()
    title.text = "МЕНЮ ИГРОКА"
    title.position = Vector2(28, 18)
    title.add_theme_font_size_override("font_size", 27)
    title.add_theme_color_override("font_color", Color(0.35, 0.82, 1.0))
    _menu_panel.add_child(title)
    var menu_options := [
        ["ПЕРСОНАЖ", "Профиль персонажа: локальный прототип."],
        ["ИНВЕНТАРЬ", "Инвентарь будет подключён к сохранению игрока."],
        ["РАБОТА", "Работа такси доступна возле городского офиса."],
        ["ТРАНСПОРТ", "Подойди к машине и нажми кнопку взаимодействия."],
        ["НАСТРОЙКИ", "Настройки графики и управления будут добавлены отдельно."]
    ]
    for i in range(menu_options.size()):
        var item_button := Button.new()
        item_button.text = menu_options[i][0]
        item_button.position = Vector2(28, 72 + i * 61)
        item_button.size = Vector2(440, 48)
        _menu_panel.add_child(item_button)
        var message: String = menu_options[i][1]
        item_button.pressed.connect(func(): _menu_action(message))
    var close_button := Button.new()
    close_button.text = "ЗАКРЫТЬ"
    close_button.position = Vector2(28, 380)
    close_button.size = Vector2(440, 38)
    _menu_panel.add_child(close_button)
    close_button.pressed.connect(_toggle_menu)
