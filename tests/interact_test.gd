extends Node

func _ready() -> void:
	var scene = load("res://scenes/Main.tscn").instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout

	# furniture: bed
	scene.player.position = Vector2(262, 205)
	print("PROMPT furniture: ", scene._nearest_candidate().get("label", "none"))
	scene._try_interact()
	await get_tree().create_timer(0.2).timeout
	print("BED dialogue active: ", scene.dialogue.active)
	scene.dialogue._close()

	# npc: Basil
	scene.player.position = Vector2(120, 172)
	print("PROMPT npc: ", scene._nearest_candidate().get("label", "none"))
	scene._try_interact()
	await get_tree().create_timer(0.2).timeout
	print("NPC dialogue active: ", scene.dialogue.active)
	scene.dialogue._close()

	# door -> world switch
	scene.player.position = Vector2(160, 100)
	print("PROMPT door: ", scene._nearest_candidate().get("label", "none"))
	scene._try_interact()
	await get_tree().create_timer(1.0).timeout
	print("WORLD after door: ", scene.current_world)

	# real-world object: boxes
	scene.player.position = Vector2(85, 185)
	print("PROMPT object: ", scene._nearest_candidate().get("label", "none"))
	scene._try_interact()
	await get_tree().create_timer(0.2).timeout
	print("OBJECT dialogue active: ", scene.dialogue.active)
	scene.dialogue._close()

	await get_tree().create_timer(0.2).timeout
	get_tree().quit()
