extends Node3D

func _ready() -> void:
    _build_world()

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.9
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(color)
    parent.add_child(node)

func _static_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var mesh := BoxMesh.new()
    mesh.size = size
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = _mat(color)
    body.add_child(mi)
    var cs := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    cs.shape = shape
    body.add_child(cs)

func _build_world() -> void:
    _static_box(self, Vector3(220, 1, 220), Vector3(0, -0.55, 0), Color(0.30, 0.48, 0.22))
    _static_box(self, Vector3(18, 0.12, 150), Vector3(0, 0.02, 0), Color(0.12, 0.13, 0.15))
    for z in range(-70, 75, 10):
        _box(self, Vector3(0.22, 0.03, 5), Vector3(0, 0.11, z), Color(0.95, 0.88, 0.58))
    # Tobol river, bridge and a small park zone inspired by Kostanay
    _box(self, Vector3(70, 0.18, 22), Vector3(0, -0.08, -72), Color(0.12, 0.38, 0.62))
    _static_box(self, Vector3(12, 0.45, 25), Vector3(0, 0.38, -72), Color(0.32, 0.32, 0.34))
    _box(self, Vector3(30, 0.12, 24), Vector3(30, 0.04, -25), Color(0.20, 0.42, 0.18))
    for i in range(6):
        var z := -42.0 + i * 16.0
        _house(Vector3(-20, 0, z), Color(0.82, 0.72, 0.56))
        _house(Vector3(20, 0, z + 7), Color(0.72, 0.78, 0.82))
    _shop(Vector3(-24, 0, -4), "АЗЫҚ-ТҮЛІК")
    _shop(Vector3(24, 0, 35), "ДҮКЕН")
    _car(Vector3(-6.2, 0.8, -8), Color(0.75, 0.12, 0.08))
    _car(Vector3(6.2, 0.8, 18), Color(0.08, 0.22, 0.72))

func _house(pos: Vector3, wall_color: Color) -> void:
    var h := Node3D.new()
    h.position = pos
    add_child(h)
    _static_box(h, Vector3(10, 6, 9), Vector3(0, 3, 0), wall_color)
    _box(h, Vector3(10.8, 0.55, 9.8), Vector3(0, 6.15, 0), Color(0.30, 0.16, 0.12))
    _box(h, Vector3(1.5, 2.6, 0.15), Vector3(0, 1.3, 4.58), Color(0.24, 0.14, 0.08))
    _box(h, Vector3(2.0, 1.6, 0.16), Vector3(-3, 3.7, 4.58), Color(0.35, 0.68, 0.83))
    _box(h, Vector3(2.0, 1.6, 0.16), Vector3(3, 3.7, 4.58), Color(0.35, 0.68, 0.83))

func _shop(pos: Vector3, sign_text: String) -> void:
    var shop := Node3D.new()
    shop.position = pos
    add_child(shop)
    _static_box(shop, Vector3(9, 4.5, 7), Vector3(0, 2.25, 0), Color(0.76, 0.67, 0.48))
    _box(shop, Vector3(5.5, 1.0, 0.18), Vector3(0, 3.55, 3.58), Color(0.10, 0.28, 0.42))
    var sign := Label3D.new()
    sign.text = sign_text
    sign.font_size = 48
    sign.position = Vector3(0, 4, 3.72)
    shop.add_child(sign)

func _car(pos: Vector3, color: Color) -> void:
    var c := Node3D.new()
    c.position = pos
    add_child(c)
    _box(c, Vector3(2.1, 0.75, 4.2), Vector3.ZERO, color)
    _box(c, Vector3(1.65, 0.65, 2.0), Vector3(0, 0.68, -0.25), Color(0.12, 0.20, 0.25))
