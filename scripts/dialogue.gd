extends CanvasLayer
class_name DialogueBox

signal finished

var panel: Panel
var name_label: Label
var text_label: Label
var hint_label: Label
var lines: Array = []
var index := 0
var active := false
var typing := false
var tween: Tween

func _ready() -> void:
	layer = 10
	visible = false

	panel = Panel.new()
	panel.position = Vector2(60, 500)
	panel.size = Vector2(840, 190)
	var sb := StyleBoxTexture.new()
	sb.texture = preload("res://assets/ui/dialog_panel.png")
	sb.set_texture_margin_all(14)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	name_label = Label.new()
	name_label.position = Vector2(26, 16)
	name_label.add_theme_color_override("font_color", Color(0.25, 0.15, 0.3))
	name_label.add_theme_font_size_override("font_size", 24)
	panel.add_child(name_label)

	text_label = Label.new()
	text_label.position = Vector2(26, 58)
	text_label.size = Vector2(788, 104)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
	text_label.add_theme_font_size_override("font_size", 26)
	panel.add_child(text_label)

	hint_label = Label.new()
	hint_label.position = Vector2(742, 156)
	hint_label.add_theme_color_override("font_color", Color(0.45, 0.45, 0.5))
	hint_label.add_theme_font_size_override("font_size", 16)
	panel.add_child(hint_label)

func show_lines(arr: Array) -> void:
	lines = arr
	index = 0
	active = true
	visible = true
	_show_current()

func _show_current() -> void:
	if index < 0 or index >= lines.size():
		_close()
		return
	var raw: String = str(lines[index])
	var speaker := ""
	var text := raw
	var colon := raw.find(":")
	if colon > 0 and colon < 20:
		speaker = raw.substr(0, colon)
		text = raw.substr(colon + 1).strip_edges()
	name_label.text = speaker
	name_label.visible = speaker != ""
	text_label.text = text
	hint_label.text = "E  ▶" if index < lines.size() - 1 else "E  ■"

	if tween != null and tween.is_valid():
		tween.kill()
	text_label.visible_ratio = 0.0
	typing = true
	var dur := clampf(float(text.length()) * 0.018, 0.12, 0.9)
	tween = create_tween()
	tween.tween_property(text_label, "visible_ratio", 1.0, dur)
	tween.finished.connect(_on_typed)

func _on_typed() -> void:
	typing = false

func advance() -> void:
	if not active:
		return
	if typing:
		if tween != null and tween.is_valid():
			tween.kill()
		text_label.visible_ratio = 1.0
		typing = false
		return
	index += 1
	if index >= lines.size():
		_close()
	else:
		_show_current()

func _close() -> void:
	active = false
	visible = false
	lines = []
	finished.emit()
