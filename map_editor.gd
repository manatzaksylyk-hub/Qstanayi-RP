extends Node

var _world: Node3D
var _layer: CanvasLayer
var _panel: Panel
var _objects: Array[Node3D] = []
var _selected: Node3D
var _status: Label

func _ready() -> void:
    _world = get_parent() as Node3D
    _build_ui()
    _load_map()

func _build_ui() -> void:
    _layer = CanvasLayer.new()
    add_child(_layer)
    var toggle := Button.new()
    toggle.text = "🛠 РЕДАКТОР КАРТЫ"
    toggle.position = Vector2(20, 510)
    toggle.size = Vector2(210, 54)
    _layer.add_child(toggle)
    toggle.pressed.connect(func(): _panel.visible = not _panel.visible)

    _panel = Panel.new()
    _panel.position = Vector2(350, 95)
    _panel.size = Vector2(580, 530)
    _panel.visible = false
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.045, 0.075, 0.97)
    style.set_corner_radius_all(14)
    _panel.add_theme_stylebox_override("panel", style)
    _layer.add_child(_panel)

    var title := Label.new()
    title.text = "РЕДАКТОР ГОРОДА • QSTANAYI"
    title.position = Vector2(22, 14)
    title.add_theme_font_size_override("font_size", 23)
    title.add_theme_color_override("font_color", Color(0.35, 0.82, 1.0))
    _panel.add_child(title)

    _status = Label.new()
    _status.text = "Добавляй объекты и двигай выбранный."
    _status.position = Vector2(22, 49)
    _status.size = Vector2(530, 28)
    _status.add_theme_font_size_override("font_size", 15)
    _status.add_theme_color_override("font_color", Color.WHITE)
    _panel.add_child(_status)

    _add_button("🏠 ДОБАВИТЬ ДОМ", Vector2(22, 90), Vector2(250, 52), func(): _add_object("house"))
    _add_button("🌳 ДОБАВИТЬ ДЕРЕВО", Vector2(294, 90), Vector2(250, 52), func(): _add_object("tree"))
    _add_button("🛣 ДОБАВИТЬ ДОРОГУ", Vector2(22, 151), Vector2(250, 52), func(): _add_object("road"))
    _add_button("🏪 ДОБАВИТЬ МАГАЗИН", Vector2(294, 151), Vector2(250, 52), func(): _add_object("shop"))

    _add_button("⬅ ВЛЕВО", Vector2(22, 225), Vector2(125, 48), func(): _move_selected(Vector3(-2, 0, 0)))
    _add_button("➡ ВПРАВО", Vector2(155, 225), Vector2(125, 48), func(): _move_selected(Vector3(2, 0, 0)))
    _add_button("⬆ ВПЕРЁД", Vector2(288, 225), Vector2(125, 48), func(): _move_selected(Vector3(0, 0, -2)))
    _add_button("⬇ НАЗАД", Vector2(421, 225), Vector2(125, 48), func(): _move_selected(Vector3(0, 0, 2)))
    _add_button("↻ ПОВЕРНУТЬ", Vector2(22, 282), Vector2(250, 48), func(): _rotate_selected())
    _add_button("🗑 УДАЛИТЬ", Vector2(294, 282), Vector2(250, 48), func(): _delete_selected())

    _add_button("💾 СОХРАНИТЬ КАРТУ", Vector2(22, 360), Vector2(250, 56), func(): _save_map())
    _add_button("↩ ЗАГРУЗИТЬ СОХРАНЕНИЕ", Vector2(294, 360), Vector2(250, 56), func(): _load_map(true))
    _add_button("ЗАКРЫТЬ", Vector2(22, 438), Vector2(522, 48), func(): _panel.visible = false)

func _add_button(caption: String, pos: Vector2, button_size: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = button_size
    button.add_theme_font_size_override("font_size", 16)
    _panel.add_child(button)
    button.pressed.connect(action)

func _add_object(kind: String) -> void:
    var player := _world.get_node_or_null("Player") as Node3D
    var pos := Vector3.ZERO
    if player != null:
        pos = player.global_position + Vector3(0, 0, -9)
    var obj := _create_object(kind, pos)
    _objects.append(obj)
    _select(obj)
    _status.text = "Добавлено: " + _kind_name(kind) + ". Двигай кнопками."

func _create_object(kind: String, pos: Vector3) -> Node3D:
    var root := Node3D.new()
    root.name = "Editor_" + kind
    root.position = pos
    root.set_meta("editor_kind", kind)
    _world.add_child(root)
    match kind:
        "house":
            _part(root, Vector3(0, 2.5, 0), Vector3(8, 5, 7), Color(0.72, 0.65, 0.53))
            _part(root, Vector3(0, 5.35, 0), Vector3(8.5, 0.7, 7.5), Color(0.25, 0.20, 0.18))
            _part(root, Vector3(-2.1, 3.1, -3.56), Vector3(1.4, 1.3, 0.12), Color(0.08, 0.22, 0.32))
            _part(root, Vector3(2.1, 3.1, -3.56), Vector3(1.4, 1.3, 0.12), Color(0.08, 0.22, 0.32))
            _part(root, Vector3(0, 1.1, -3.58), Vector3(1.2, 2.2, 0.15), Color(0.22, 0.14, 0.10))
        "tree":
            _part(root, Vector3(0, 1.4, 0), Vector3(0.65, 2.8, 0.65), Color(0.30, 0.17, 0.09))
            _sphere(root, Vector3(0, 3.6, 0), 2.0, Color(0.10, 0.34, 0.14))
        "road":
            _part(root, Vector3(0, 0.04, 0), Vector3(12, 0.08, 36), Color(0.10, 0.11, 0.13))
            for i in range(5):
                _part(root, Vector3(0, 0.10, -14 + i * 7), Vector3(0.28, 0.025, 3.0), Color(0.94, 0.86, 0.62))
        "shop":
            _part(root, Vector3(0, 2.2, 0), Vector3(9, 4.4, 7), Color(0.68, 0.72, 0.73))
            _part(root, Vector3(0, 1.5, -3.58), Vector3(5.8, 2.4, 0.12), Color(0.10, 0.26, 0.34))
            _part(root, Vector3(0, 4.65, 0), Vector3(9.5, 0.5, 7.5), Color(0.12, 0.30, 0.52))
    return root

func _part(parent: Node3D, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mat.roughness = 0.85
    mesh_node.material_override = mat
    mesh_node.position = pos
    parent.add_child(mesh_node)

func _sphere(parent: Node3D, pos: Vector3, radius: float, tint: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh_node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mesh_node.material_override = mat
    mesh_node.position = pos
    parent.add_child(mesh_node)

func _select(obj: Node3D) -> void:
    _selected = obj
    if _selected != null:
        _status.text = "Выбрано: " + _kind_name(str(obj.get_meta("editor_kind", "object")))

func _move_selected(offset: Vector3) -> void:
    if _selected == null or not is_instance_valid(_selected):
        _status.text = "Сначала добавь объект."
        return
    _selected.position += offset
    _status.text = "Позиция: X %.0f / Z %.0f" % [_selected.position.x, _selected.position.z]

func _rotate_selected() -> void:
    if _selected != null and is_instance_valid(_selected):
        _selected.rotate_y(deg_to_rad(15.0))

func _delete_selected() -> void:
    if _selected != null and is_instance_valid(_selected):
        _objects.erase(_selected)
        _selected.queue_free()
        _selected = null
        _status.text = "Объект удалён."

func _save_map() -> void:
    var entries: Array = []
    for obj in _objects:
        if is_instance_valid(obj):
            entries.append({
                "kind": str(obj.get_meta("editor_kind", "house")),
                "position": [obj.position.x, obj.position.y, obj.position.z],
                "rotation": [obj.rotation.x, obj.rotation.y, obj.rotation.z]
            })
    var file := FileAccess.open("user://map_edits.json", FileAccess.WRITE)
    if file == null:
        _status.text = "Не удалось сохранить карту."
        return
    file.store_string(JSON.stringify(entries))
    file.close()
    _status.text = "Карта сохранена на телефоне!"

func _load_map(clear_existing := false) -> void:
    if clear_existing:
        for obj in _objects:
            if is_instance_valid(obj):
                obj.queue_free()
        _objects.clear()
        _selected = null
    if not FileAccess.file_exists("user://map_edits.json"):
        if clear_existing:
            _status.text = "Сохранение пока не найдено."
        return
    var file := FileAccess.open("user://map_edits.json", FileAccess.READ)
    if file == null:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Array:
        return
    for entry in parsed:
        if not entry is Dictionary:
            continue
        var kind := str(entry.get("kind", "house"))
        var p: Array = entry.get("position", [0.0, 0.0, 0.0])
        if p.size() < 3:
            continue
        var obj := _create_object(kind, Vector3(float(p[0]), float(p[1]), float(p[2])))
        var rot: Array = entry.get("rotation", [0.0, 0.0, 0.0])
        if rot.size() >= 3:
            obj.rotation = Vector3(float(rot[0]), float(rot[1]), float(rot[2]))
        _objects.append(obj)
    if clear_existing:
        _status.text = "Сохранение загружено: %d объектов." % _objects.size()

func _kind_name(kind: String) -> String:
    match kind:
        "house": return "дом"
        "tree": return "дерево"
        "road": return "дорога"
        "shop": return "магазин"
    return kind
