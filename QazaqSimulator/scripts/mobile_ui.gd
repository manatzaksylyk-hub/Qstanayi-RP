extends CanvasLayer

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    var title := Label.new()
    title.text = "QAZAQ SIMULATOR • КОСТАНАЙ"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "Исследуй город • Прототип 0.3"
    subtitle.position = Vector2(24, 50)
    subtitle.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(subtitle)
    _button(root, "▲", Vector2(105, -290), "ui_up")
    _button(root, "▼", Vector2(105, -185), "ui_down")
    _button(root, "◀", Vector2(52, -237), "ui_left")
    _button(root, "▶", Vector2(158, -237), "ui_right")

func _button(root: Control, caption: String, offset: Vector2, action: String) -> void:
    var b := TouchScreenButton.new()
    var shape := CircleShape2D.new()
    shape.radius = 35
    b.shape = shape
    b.position = Vector2(105, get_viewport().get_visible_rect().size.y - 115) + offset
    b.action = action
    root.add_child(b)
    var l := Label.new()
    l.text = caption
    l.position = b.position - Vector2(13, 19)
    l.add_theme_font_size_override("font_size", 24)
    l.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(l)
