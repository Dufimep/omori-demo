extends CharacterBody2D
class_name Player

const SPEED := 70.0
const WALK_FPS := 10.0
const WALK_FRAMES := 6

var sprite: Sprite2D
var facing := Vector2.DOWN
var walk_time := 0.0
var can_move := true
var step_timer := 0.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 1
	collision_mask = 1

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.0
	shape.shape = circle
	shape.position = Vector2(0, -1)
	add_child(shape)

	var shadow := Sprite2D.new()
	shadow.texture = _make_shadow_texture()
	shadow.modulate = Color(1, 1, 1, 0.3)
	shadow.z_index = -1
	add_child(shadow)

	sprite = Sprite2D.new()
	sprite.texture = preload("res://assets/characters/sunny.png")
	sprite.hframes = 7
	sprite.vframes = 4
	# 48px source at 4/3 -> 4 screen px per source px (crisp at 3x).
	sprite.scale = Vector2(4.0 / 3.0, 4.0 / 3.0)
	# feet sit at the node origin
	sprite.offset = Vector2(0, -19)
	sprite.z_index = 1
	add_child(sprite)
	_update_frame()

func _make_shadow_texture() -> Texture2D:
	var img := Image.create(16, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 8:
		for x in 16:
			var dx := (x - 7.5) / 7.5
			var dy := (y - 3.5) / 3.5
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 1))
	return ImageTexture.create_from_image(img)

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_update_frame()
		return

	var dir := Vector2.ZERO
	if Input.is_action_pressed("move_left"):
		dir.x -= 1.0
	if Input.is_action_pressed("move_right"):
		dir.x += 1.0
	if Input.is_action_pressed("move_up"):
		dir.y -= 1.0
	if Input.is_action_pressed("move_down"):
		dir.y += 1.0

	if dir != Vector2.ZERO:
		dir = dir.normalized()
		facing = dir
		velocity = dir * SPEED
		walk_time += delta
		step_timer -= delta
		if step_timer <= 0.0:
			AudioManager.sfx("step", randf_range(0.9, 1.15))
			step_timer = 0.26
	else:
		velocity = Vector2.ZERO
		walk_time = 0.0

	move_and_slide()
	_update_frame()

func _update_frame() -> void:
	if sprite == null:
		return
	var row := _dir_row(facing)
	var col := 0
	if velocity.length() > 0.1:
		col = 1 + int(walk_time * WALK_FPS) % WALK_FRAMES
	sprite.frame_coords = Vector2i(col, row)

func _dir_row(d: Vector2) -> int:
	# sheet rows: 0=south, 1=north, 2=east, 3=west
	if absf(d.x) > absf(d.y):
		return 2 if d.x > 0.0 else 3
	return 0 if d.y > 0.0 else 1
