extends CanvasLayer
class_name Battle

signal ended(result: String)

const PixelBarScript := preload("res://scripts/pixel_bar.gd")
const PANEL_TEX := preload("res://assets/ui/battle_panel.png")

const EM_NEUTRAL := 0
const EM_HAPPY := 1
const EM_SAD := 2
const EM_ANGRY := 3

const EM_NAME := ["Netral", "Senang", "Sedih", "Marah"]
const EM_COLOR := [Color(0.82, 0.82, 0.86), Color(1.0, 0.86, 0.25), Color(0.5, 0.7, 1.0), Color(1.0, 0.45, 0.4)]

var player_hp := 40
var player_max_hp := 40
var player_juice := 20
var player_max_juice := 20
var player_emotion := EM_NEUTRAL

var enemy_hp := 60
var enemy_max_hp := 60
var enemy_emotion := EM_NEUTRAL

var busy := false
var player_turn := false
var over := false

var enemy_sprite: Sprite2D
var enemy_shadow: Sprite2D
var log_label: Label
var player_hp_bar
var player_juice_bar
var enemy_hp_bar
var player_emotion_label: Label
var enemy_emotion_label: Label
var hp_text: Label
var juice_text: Label
var turn_label: Label
var flash_rect: ColorRect
var buttons := {}

func _ready() -> void:
	layer = 12
	visible = false
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.position = Vector2.ZERO
	dim.size = Vector2(960, 720)
	dim.color = Color(0.035, 0.025, 0.07, 1.0)
	add_child(dim)

	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.14, 0.08, 0.24))
	gradient.set_color(1, Color(0.02, 0.02, 0.05))
	var gt := GradientTexture2D.new()
	gt.gradient = gradient
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	var bg := TextureRect.new()
	bg.texture = gt
	bg.position = Vector2.ZERO
	bg.size = Vector2(960, 720)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	enemy_shadow = Sprite2D.new()
	enemy_shadow.texture = _radial_texture(64, Color(0.0, 0.0, 0.0, 0.8))
	enemy_shadow.position = Vector2(480, 352)
	enemy_shadow.scale = Vector2(2.8, 0.8)
	add_child(enemy_shadow)

	enemy_sprite = Sprite2D.new()
	enemy_sprite.texture = load("res://assets/characters/sesuatu.png")
	enemy_sprite.position = Vector2(480, 232)
	enemy_sprite.scale = Vector2(4, 4)
	add_child(enemy_sprite)
	var bob := create_tween().set_loops()
	bob.tween_property(enemy_sprite, "position:y", 240.0, 1.1).set_trans(Tween.TRANS_SINE)
	bob.tween_property(enemy_sprite, "position:y", 232.0, 1.1).set_trans(Tween.TRANS_SINE)

	# enemy info card
	var info_panel := Panel.new()
	info_panel.position = Vector2(320, 18)
	info_panel.size = Vector2(320, 84)
	info_panel.add_theme_stylebox_override("panel", _card_style())
	add_child(info_panel)

	enemy_emotion_label = _make_label(Vector2(340, 26), "", 20)
	add_child(enemy_emotion_label)
	enemy_hp_bar = _make_bar(Vector2(340, 60), 280, 16, Color(0.9, 0.32, 0.38))
	add_child(enemy_hp_bar)
	var enemy_hp_text := _make_label(Vector2(340, 78), "HP", 13)
	enemy_hp_text.add_theme_color_override("font_color", Color(0.75, 0.72, 0.8))
	add_child(enemy_hp_text)

	log_label = _make_label(Vector2(90, 366), "", 27)
	log_label.size = Vector2(780, 80)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(log_label)

	# bottom hud card
	var hud_panel := Panel.new()
	hud_panel.position = Vector2(40, 452)
	hud_panel.size = Vector2(880, 214)
	hud_panel.add_theme_stylebox_override("panel", _card_style())
	add_child(hud_panel)

	var help := _make_label(Vector2(70, 618), "Senang > Marah > Sedih > Senang   ·   emosi unggul = 1.5× damage", 15)
	help.add_theme_color_override("font_color", Color(0.66, 0.63, 0.74))
	help.add_theme_constant_override("outline_size", 0)
	add_child(help)

	add_child(_make_label(Vector2(70, 470), "Sunny", 28))
	player_hp_bar = _make_bar(Vector2(70, 514), 280, 18, Color(0.32, 0.86, 0.46))
	add_child(player_hp_bar)
	hp_text = _make_label(Vector2(362, 512), "", 17)
	add_child(hp_text)

	player_juice_bar = _make_bar(Vector2(70, 546), 280, 12, Color(0.38, 0.62, 1.0))
	add_child(player_juice_bar)
	juice_text = _make_label(Vector2(362, 540), "", 16)
	add_child(juice_text)

	player_emotion_label = _make_label(Vector2(70, 574), "", 20)
	add_child(player_emotion_label)

	var defs := [["attack", "Serang"], ["happy", "Senang"], ["sad", "Sedih"],
		["angry", "Marah"], ["heal", "Pulih"], ["run", "Kabur"]]
	var i := 0
	for pair in defs:
		var b := Button.new()
		b.text = str(pair[1])
		var col := i % 3
		var row := int(i / 3.0)
		b.position = Vector2(590 + col * 108, 500 + row * 70)
		b.size = Vector2(100, 54)
		_style_button(b)
		var act: String = str(pair[0])
		b.pressed.connect(func(): _on_action(act))
		add_child(b)
		buttons[act] = b
		i += 1

	turn_label = _make_label(Vector2(590, 466), "PILIH AKSI", 15)
	turn_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	add_child(turn_label)

	flash_rect = ColorRect.new()
	flash_rect.position = Vector2.ZERO
	flash_rect.size = Vector2(960, 720)
	flash_rect.color = Color(1, 0.2, 0.2, 0.0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)

func _card_style() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = PANEL_TEX
	sb.set_texture_margin_all(14)
	return sb

func _style_button(b: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.92, 0.88)
	sb.border_color = Color(0.12, 0.12, 0.15)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	var hover := sb.duplicate()
	hover.bg_color = Color(1.0, 0.93, 0.66)
	hover.border_color = Color(0.45, 0.3, 0.1)
	var pressed := sb.duplicate()
	pressed.bg_color = Color(0.8, 0.75, 0.58)
	var disabled := sb.duplicate()
	disabled.bg_color = Color(0.42, 0.42, 0.46)
	disabled.border_color = Color(0.2, 0.2, 0.24)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
	b.add_theme_color_override("font_hover_color", Color(0.1, 0.1, 0.12))
	b.add_theme_color_override("font_pressed_color", Color(0.1, 0.1, 0.12))
	b.add_theme_color_override("font_disabled_color", Color(0.26, 0.26, 0.3))
	b.add_theme_font_size_override("font_size", 21)

func _radial_texture(sz: int, color: Color) -> Texture2D:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := (sz - 1) / 2.0
	for y in sz:
		for x in sz:
			var d := Vector2(x - c, y - c).length() / c
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(color.r, color.g, color.b, color.a * a * a))
	return ImageTexture.create_from_image(img)

func _make_bar(pos: Vector2, w: int, h: int, color: Color):
	var bar = PixelBarScript.new()
	bar.setup(w, h, color)
	bar.position = pos
	return bar

func _make_label(pos: Vector2, text: String, size_: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.text = text
	l.add_theme_font_size_override("font_size", size_)
	l.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	return l

func start_battle() -> void:
	visible = true
	over = false
	busy = false
	player_turn = true
	_update_ui()
	_log("Sesuatu menghadangmu!")
	AudioManager.sfx("battle_start")
	_set_buttons(true)

func _on_action(action: String) -> void:
	if not player_turn or busy or over:
		return
	busy = true
	player_turn = false
	_set_buttons(false)
	await _do_player_action(action)
	if over:
		return
	if enemy_hp <= 0:
		await _win()
		return
	_update_ui()
	await get_tree().create_timer(0.55).timeout
	await _do_enemy_action()
	if over:
		return
	if player_hp <= 0:
		await _lose()
		return
	_update_ui()
	busy = false
	player_turn = true
	_set_buttons(true)

func _do_player_action(action: String) -> void:
	match action:
		"attack":
			var dmg := _damage(8, player_emotion, enemy_emotion)
			enemy_hp = max(0, enemy_hp - dmg)
			AudioManager.sfx("hit")
			_log("Sunny menyerang! %d damage." % dmg)
			_flash_enemy()
		"happy", "sad", "angry":
			var em := EM_HAPPY
			if action == "sad":
				em = EM_SAD
			elif action == "angry":
				em = EM_ANGRY
			player_emotion = em
			AudioManager.sfx("emotion")
			_log("Sunny merasa %s!" % EM_NAME[em])
		"heal":
			if player_juice >= 5:
				player_juice -= 5
				player_hp = min(player_max_hp, player_hp + 16)
				AudioManager.sfx("heal")
				_log("Sunny memulihkan 16 HP.")
			else:
				_log("Juice tidak cukup!")
		"run":
			AudioManager.sfx("door")
			_log("Sunny kabur dari pertarungan...")
			await get_tree().create_timer(0.8).timeout
			over = true
			_finish("flee")
			return
	_update_ui()
	await get_tree().create_timer(0.35).timeout

func _flash_enemy() -> void:
	var t := create_tween()
	t.tween_property(enemy_sprite, "modulate", Color(1.0, 0.55, 0.55), 0.06)
	t.tween_property(enemy_sprite, "modulate", Color(1, 1, 1), 0.16)

func _flash_screen() -> void:
	flash_rect.color.a = 0.28
	var t := create_tween()
	t.tween_property(flash_rect, "color:a", 0.0, 0.25)

func _do_enemy_action() -> void:
	if randf() < 0.3 and enemy_hp > 0:
		enemy_emotion = _counter_to(player_emotion)
		AudioManager.sfx("emotion", 0.8)
		_log("Sesuatu berubah menjadi %s!" % EM_NAME[enemy_emotion])
		_update_ui()
		await get_tree().create_timer(0.7).timeout
		return
	var dmg := _damage(7, enemy_emotion, player_emotion)
	player_hp = max(0, player_hp - dmg)
	AudioManager.sfx("hit", 0.9)
	_log("Sesuatu menyerang! %d damage." % dmg)
	_flash_screen()
	_update_ui()

func _counter_to(em: int) -> int:
	match em:
		EM_HAPPY:
			return EM_SAD
		EM_SAD:
			return EM_ANGRY
		EM_ANGRY:
			return EM_HAPPY
		_:
			return [EM_HAPPY, EM_SAD, EM_ANGRY][randi() % 3]

func _beats(a: int, b: int) -> bool:
	return (a == EM_HAPPY and b == EM_ANGRY) or (a == EM_ANGRY and b == EM_SAD) or (a == EM_SAD and b == EM_HAPPY)

func _damage(base: int, atk_em: int, def_em: int) -> int:
	var mult := 1.0
	if _beats(atk_em, def_em):
		mult *= 1.5
	elif _beats(def_em, atk_em):
		mult *= 0.6
	match atk_em:
		EM_HAPPY:
			mult *= 1.15
		EM_ANGRY:
			mult *= 1.3
		EM_SAD:
			mult *= 0.9
	if def_em == EM_SAD:
		mult *= 0.85
	elif def_em == EM_ANGRY:
		mult *= 1.1
	return max(1, int(round(base * mult)))

func _win() -> void:
	over = true
	AudioManager.sfx("victory")
	_log("Sesuatu memudar... Kemenangan!")
	var t := create_tween()
	t.tween_property(enemy_sprite, "modulate:a", 0.0, 1.2)
	await get_tree().create_timer(1.6).timeout
	_finish("win")

func _lose() -> void:
	over = true
	AudioManager.sfx("defeat")
	_log("Sunny kehabisan tenaga...")
	await get_tree().create_timer(1.8).timeout
	_finish("lose")

func _finish(result: String) -> void:
	visible = false
	ended.emit(result)

func _update_ui() -> void:
	player_hp_bar.set_value(player_hp, player_max_hp)
	player_juice_bar.set_value(player_juice, player_max_juice)
	enemy_hp_bar.set_value(enemy_hp, enemy_max_hp)
	hp_text.text = "HP  %d / %d" % [player_hp, player_max_hp]
	juice_text.text = "JUICE  %d / %d" % [player_juice, player_max_juice]
	player_emotion_label.text = "Emosi: %s" % EM_NAME[player_emotion]
	player_emotion_label.add_theme_color_override("font_color", EM_COLOR[player_emotion])
	enemy_emotion_label.text = "Sesuatu — %s" % EM_NAME[enemy_emotion]
	enemy_emotion_label.add_theme_color_override("font_color", EM_COLOR[enemy_emotion])

func _log(t: String) -> void:
	log_label.text = t

func _set_buttons(enabled: bool) -> void:
	for b in buttons.values():
		b.disabled = not enabled
	turn_label.text = "PILIH AKSI" if enabled else "..."
	turn_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5) if enabled else Color(0.6, 0.58, 0.65))
