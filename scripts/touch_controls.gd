extends CanvasLayer
## Touch controls for phones/tablets. Buttons simulate the same InputMap
## actions as the keyboard, so no gameplay logic needs to change.

func _ready() -> void:
	layer = 11  # above dialogue (10), below battle (12) and fade (20)

	# D-pad (bottom-left)
	_make("▲", Vector2(104, 500), Vector2(66, 66), "move_up")
	_make("◀", Vector2(32, 568), Vector2(66, 66), "move_left")
	_make("▶", Vector2(176, 568), Vector2(66, 66), "move_right")
	_make("▼", Vector2(104, 636), Vector2(66, 66), "move_down")

	# Action buttons (bottom-right)
	_make("E", Vector2(792, 580), Vector2(80, 80), "interact")
	_make("⇄", Vector2(874, 580), Vector2(80, 80), "toggle_world")

	var label := Label.new()
	label.position = Vector2(20, 684)
	label.text = "D-pad: jalan    E: interaksi/lanjut    ⇄: ganti dunia"
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

func _make(text: String, pos: Vector2, size: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.09, 0.08, 0.15, 0.62)
	normal.border_color = Color(1, 1, 1, 0.65)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	b.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate()
	hover.bg_color = Color(0.22, 0.2, 0.32, 0.8)
	b.add_theme_stylebox_override("hover", hover)

	var pressed_style := normal.duplicate()
	pressed_style.bg_color = Color(0.55, 0.45, 0.85, 0.9)
	b.add_theme_stylebox_override("pressed", pressed_style)

	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_outline_color", Color.BLACK)
	b.add_theme_constant_override("outline_size", 3)
	add_child(b)

	b.button_down.connect(func(): _send(action, true))
	b.button_up.connect(func(): _send(action, false))

func _send(action: String, pressed: bool) -> void:
	# parse_input_event generates a real InputEventAction, so
	# is_action_just_pressed() works for E / Tab (action_press alone doesn't).
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)
