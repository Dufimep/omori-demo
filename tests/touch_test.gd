extends Node

func _ready() -> void:
	var scene = load("res://scenes/Main.tscn").instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout

	var right = null
	var ebtn = null
	for c in scene.touch_layer.get_children():
		if c is Button:
			if c.text == "▶":
				right = c
			elif c.text == "E":
				ebtn = c

	var x0: float = scene.player.position.x
	if right:
		right.emit_signal("button_down")
		await get_tree().create_timer(0.4).timeout
		right.emit_signal("button_up")
	print("TOUCH_MOVE ", x0, " -> ", scene.player.position.x)

	scene.player.position = Vector2(262, 205)
	if ebtn:
		ebtn.emit_signal("button_down")
		await get_tree().create_timer(0.15).timeout
		ebtn.emit_signal("button_up")
	print("TOUCH_INTERACT dialogue=", scene.dialogue.active)

	await get_tree().create_timer(0.2).timeout
	get_tree().quit()
