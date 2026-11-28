extends Node2D

const PlayerScript := preload("res://scripts/player.gd")
const NPCScript := preload("res://scripts/npc.gd")
const DialogueScript := preload("res://scripts/dialogue.gd")
const BattleScript := preload("res://scripts/battle.gd")
const TouchControlsScript := preload("res://scripts/touch_controls.gd")

const ROOM_HEADSPACE := preload("res://assets/rooms/headspace_room.png")
const ROOM_REAL := preload("res://assets/rooms/real_room.png")

var world: Node2D
var furniture: Node2D
var bg: Sprite2D
var player
var npc
var dialogue
var battle
var fade: ColorRect
var hint: Label
var hint_bar: ColorRect
var prompt: Label
var touch_layer: CanvasLayer
var interactables: Array = []
var prompt_time := 0.0
var active_prompt: Dictionary = {}

var current_world := "headspace"
var battle_active := false
var npc_defeated := false
var transition := false

func _ready() -> void:
	_build_world()
	_build_ui()
	_enter_world("headspace")
	AudioManager.play_music("dream")

func _build_world() -> void:
	world = Node2D.new()
	world.scale = Vector2(3, 3)
	add_child(world)

	bg = Sprite2D.new()
	bg.centered = false
	bg.texture = ROOM_HEADSPACE
	bg.z_index = -10
	world.add_child(bg)

	furniture = Node2D.new()
	world.add_child(furniture)

	_add_wall(Rect2(0, 0, 320, 96))
	_add_wall(Rect2(0, 232, 320, 8))
	_add_wall(Rect2(0, 0, 8, 240))
	_add_wall(Rect2(312, 0, 8, 240))

	player = PlayerScript.new()
	player.position = Vector2(160, 190)
	player.z_index = 5
	world.add_child(player)

func _add_wall(r: Rect2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = r.size
	shape.shape = rs
	shape.position = r.position + r.size / 2.0
	body.add_child(shape)
	world.add_child(body)

func _add_furniture(r: Rect2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = r.size
	shape.shape = rs
	shape.position = r.position + r.size / 2.0
	body.add_child(shape)
	furniture.add_child(body)

func _clear_furniture() -> void:
	for c in furniture.get_children():
		c.queue_free()

func _add_interactable(pos: Vector2, label: String, lines: Array, radius := 34.0, action := "") -> void:
	interactables.append({
		"pos": pos,
		"label": label,
		"lines": lines,
		"radius": radius,
		"action": action,
	})

func _clear_interactables() -> void:
	interactables.clear()
	active_prompt = {}
	if prompt != null:
		prompt.visible = false

func _nearest_candidate() -> Dictionary:
	var best: Dictionary = {}
	var best_dist := INF
	if npc != null and is_instance_valid(npc):
		var nd: float = player.position.distance_to(npc.position)
		if nd < 38.0:
			best = {"kind": "npc", "pos": npc.position, "label": npc.display_name, "dist": nd}
			best_dist = nd
	for it in interactables:
		var d: float = player.position.distance_to(it["pos"])
		if d <= float(it["radius"]) and d < best_dist:
			best = it.duplicate()
			best["kind"] = "object"
			best["dist"] = d
			best_dist = d
	return best

func _update_prompt(delta: float) -> void:
	prompt_time += delta
	if dialogue.active or battle_active or transition:
		prompt.visible = false
		active_prompt = {}
		return
	active_prompt = _nearest_candidate()
	if active_prompt.is_empty():
		prompt.visible = false
		return
	var world_pos: Vector2 = active_prompt["pos"]
	# float the hint above the player's head so it never covers the sprite
	var screen: Vector2 = player.position * 3.0 + Vector2(0, -168 + sin(prompt_time * 4.0) * 3.0)
	prompt.text = "E  ·  " + str(active_prompt["label"])
	prompt.position = screen - Vector2(130, 13)
	prompt.visible = true

func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)

	hint_bar = ColorRect.new()
	hint_bar.position = Vector2.ZERO
	hint_bar.size = Vector2(960, 36)
	hint_bar.color = Color(0, 0, 0, 0.42)
	hint_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hint_bar)

	hint = Label.new()
	hint.position = Vector2(16, 7)
	hint.text = "WASD / panah: gerak     E: interaksi     Tab: ganti dunia"
	hint.add_theme_font_size_override("font_size", 17)
	hint.add_theme_color_override("font_color", Color(1, 1, 1))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	hint.add_theme_constant_override("outline_size", 3)
	hud.add_child(hint)

	prompt = Label.new()
	prompt.size = Vector2(260, 26)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 18)
	prompt.add_theme_color_override("font_color", Color(1, 1, 1))
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.visible = false
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(prompt)

	dialogue = DialogueScript.new()
	add_child(dialogue)
	dialogue.finished.connect(_on_dialogue_finished)

	touch_layer = TouchControlsScript.new()
	add_child(touch_layer)

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	fade = ColorRect.new()
	fade.position = Vector2.ZERO
	fade.size = Vector2(960, 720)
	fade.color = Color(0, 0, 0, 1)
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade)

func _enter_world(world_name: String) -> void:
	current_world = world_name
	if npc != null and is_instance_valid(npc):
		npc.queue_free()
	npc = null

	_clear_furniture()
	_clear_interactables()
	if world_name == "headspace":
		bg.texture = ROOM_HEADSPACE
		bg.modulate = Color(1, 1, 1)
		_add_furniture(Rect2(230, 112, 84, 86))   # bed
		_add_furniture(Rect2(0, 145, 100, 90))    # desk
		_add_furniture(Rect2(56, 108, 46, 40))    # plant
		_add_interactable(Vector2(160, 100), "Pintu", [], 30.0, "door")
		_add_interactable(Vector2(262, 205), "Kasur", [
			"Kasur ini terasa hangat.",
			"Bantalnya masih berbau matahari."
		], 46.0)
		_add_interactable(Vector2(88, 178), "Komputer", [
			"Komputer tua. Layarnya menampilkan pixel yang berkedip.",
			"Ada folder bernama 'JANGAN DIBUKA'."
		], 44.0)
		_add_interactable(Vector2(243, 112), "Rak buku", [
			"Rak penuh buku cerita.",
			"Salah satunya berjudul 'Petualangan di Headspace'."
		], 42.0)
		_add_interactable(Vector2(79, 158), "Tanaman", [
			"Tanaman hijau yang tumbuh subur.",
			"Daunnya bergerak pelan, seolah bernapas."
		], 34.0)
		_add_interactable(Vector2(160, 190), "Karpet", [
			"Karpet bundar yang lembut.",
			"Kalau berdiri di sini, rasanya dunia jadi tenang."
		], 26.0)
		_add_interactable(Vector2(22, 128), "Jendela", [
			"Langit Headspace selalu cerah.",
			"Awan berbentuk aneh melayang pelan."
		], 30.0)
		player.position = Vector2(160, 190)
		_spawn_npc("Basil", "res://assets/characters/ninja.png", Color(1, 1, 1), [
			"Basil: Halo! Selamat datang di Headspace.",
			"Basil: Ruangan ini aman... untuk sekarang.",
			"Basil: Pintu di atas menuju dunia nyata.",
			"Basil: Tapi hati-hati, ada 'Sesuatu' di sana."
		], Vector2(120, 150))
		AudioManager.play_music("dream")
	else:
		bg.texture = ROOM_REAL
		bg.modulate = Color(1.55, 1.55, 1.65)
		_add_furniture(Rect2(190, 130, 108, 104))  # bed
		_add_furniture(Rect2(205, 96, 95, 70))     # dresser
		_add_furniture(Rect2(0, 155, 78, 80))      # boxes
		_add_furniture(Rect2(42, 100, 40, 48))     # plant
		_add_interactable(Vector2(160, 100), "Pintu", [], 30.0, "door")
		_add_interactable(Vector2(240, 208), "Kasur", [
			"Kasur yang tidak pernah dirapikan.",
			"Ada bekas cekungan di sana."
		], 48.0)
		_add_interactable(Vector2(235, 175), "Lemari", [
			"Lemari berdebu.",
			"Isinya pakaian yang sudah tidak muat."
		], 44.0)
		_add_interactable(Vector2(265, 178), "Rak", [
			"Rak tinggi di sudut kamar.",
			"Raknya kosong, kecuali satu foto yang terbalik."
		], 40.0)
		_add_interactable(Vector2(85, 185), "Kardus", [
			"Kardus-kardus berisi barang lama.",
			"Tulisan di salah satunya: 'JANGAN DIBUKA'."
		], 44.0)
		_add_interactable(Vector2(62, 158), "Tanaman", [
			"Tanaman yang hampir layu.",
			"Masih ada satu daun hijau."
		], 34.0)
		_add_interactable(Vector2(85, 104), "Jendela", [
			"Di luar hanya gelap.",
			"Bulan terlihat sendirian."
		], 28.0)
		_add_interactable(Vector2(230, 104), "Jendela", [
			"Jendela kedua. Bintangnya tidak bergerak.",
			"Seperti gambar yang ditempel."
		], 28.0)
		player.position = Vector2(160, 190)
		_spawn_npc("Sesuatu", "res://assets/characters/samurai.png", Color(0.4, 0.32, 0.55), [
			"Sesuatu: ...",
			"Sesuatu: Kamu tidak bisa lari dari ini.",
			"Sesuatu: Hadapi aku."
		], Vector2(160, 137))
		AudioManager.play_music("plain")

func _spawn_npc(p_name: String, tex: String, tint: Color, lines: Array, pos: Vector2) -> void:
	npc = NPCScript.new()
	npc.configure(p_name, tex, tint, lines)
	npc.position = pos
	npc.z_index = 4
	world.add_child(npc)

func _process(delta: float) -> void:
	_update_prompt(delta)
	if transition or battle_active:
		return
	if Input.is_action_just_pressed("interact"):
		if dialogue.active:
			dialogue.advance()
		else:
			_try_interact()
	elif Input.is_action_just_pressed("toggle_world"):
		if not dialogue.active:
			_switch_world()

func _try_interact() -> void:
	var c := _nearest_candidate()
	if c.is_empty():
		return
	if c.get("kind", "") == "npc":
		if current_world == "real" and not npc_defeated:
			_start_battle()
		else:
			_talk(npc.lines)
		return
	if c.get("action", "") == "door":
		_switch_world()
		return
	_talk(c.get("lines", []))

func _talk(lines: Array) -> void:
	player.can_move = false
	dialogue.show_lines(lines)

func _on_dialogue_finished() -> void:
	player.can_move = true

func _switch_world() -> void:
	if transition:
		return
	transition = true
	AudioManager.sfx("door")
	var t := create_tween()
	t.tween_property(fade, "modulate:a", 1.0, 0.3)
	await t.finished
	var next := "real" if current_world == "headspace" else "headspace"
	_enter_world(next)
	var t2 := create_tween()
	t2.tween_property(fade, "modulate:a", 0.0, 0.3)
	await t2.finished
	transition = false

func _start_battle() -> void:
	if battle_active:
		return
	battle_active = true
	player.can_move = false
	hint.visible = false
	hint_bar.visible = false
	touch_layer.visible = false
	AudioManager.play_music("battle")
	battle = BattleScript.new()
	add_child(battle)
	battle.ended.connect(_on_battle_ended)
	battle.start_battle()

func _on_battle_ended(result: String) -> void:
	battle_active = false
	if battle != null and is_instance_valid(battle):
		battle.queue_free()
	battle = null
	hint.visible = true
	hint_bar.visible = true
	touch_layer.visible = true
	if result == "win":
		npc_defeated = true
		if npc != null and is_instance_valid(npc):
			npc.queue_free()
		npc = null
		player.can_move = true
		AudioManager.play_music("plain")
		_talk(["Sesuatu menghilang...", "Kamu merasa sedikit lebih tenang."])
	elif result == "flee":
		player.can_move = true
		AudioManager.play_music("plain")
		_talk(["Kamu mundur selangkah..."])
	else:
		npc_defeated = false
		_enter_world("headspace")
		player.can_move = true
		AudioManager.play_music("dream")
		_talk(["Kamu terbangun di Headspace...", "Coba lagi saat siap."])
