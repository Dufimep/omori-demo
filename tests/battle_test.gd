extends Node

func _ready() -> void:
	print("TEST: start")
	var B = load("res://scripts/battle.gd")
	var b = B.new()
	add_child(b)
	b.ended.connect(_on_ended)
	b.start_battle()
	await get_tree().create_timer(0.3).timeout
	print("TEST: attack")
	b._on_action("attack")
	await get_tree().create_timer(1.2).timeout
	print("TEST: happy")
	b._on_action("happy")
	await get_tree().create_timer(1.2).timeout
	print("TEST: heal")
	b._on_action("heal")
	await get_tree().create_timer(1.2).timeout
	print("TEST: run")
	b._on_action("run")
	await get_tree().create_timer(3.0).timeout
	print("TEST: timeout quit")
	get_tree().quit()

func _on_ended(result: String) -> void:
	print("TEST: ended=", result)
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()
