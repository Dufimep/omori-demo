extends Node2D
class_name NPC

var display_name := "NPC"
var texture_path := "res://assets/characters/samurai.png"
var tint := Color.WHITE
var lines: Array = []
var sprite: Sprite2D

func configure(p_name: String, p_texture: String, p_tint: Color, p_lines: Array) -> void:
	display_name = p_name
	texture_path = p_texture
	tint = p_tint
	lines = p_lines

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load(texture_path)
	sprite.hframes = 4
	sprite.vframes = 7
	# match the player's on-screen height (16px source -> 48px world)
	sprite.scale = Vector2(3, 3)
	sprite.offset = Vector2(0, -8)
	sprite.frame_coords = Vector2i(0, 0)
	sprite.modulate = tint
	add_child(sprite)
