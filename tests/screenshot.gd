extends Node

func _ready() -> void:
	var scene = load("res://scenes/Main.tscn").instantiate()
	add_child(scene)
	await get_tree().create_timer(1.2).timeout
	_shot("01_headspace")

	scene._talk(["Basil: Halo! Ini contoh dialog.", "Basil: Tekan E untuk lanjut."])
	await get_tree().create_timer(0.9).timeout
	_shot("02_dialogue")
	scene.dialogue._close()
	await get_tree().create_timer(0.3).timeout

	scene._enter_world("real")
	await get_tree().create_timer(1.0).timeout
	_shot("03_real")

	scene._start_battle()
	await get_tree().create_timer(1.0).timeout
	_shot("04_battle")

	scene.battle._on_action("happy")
	await get_tree().create_timer(1.4).timeout
	_shot("05_battle_happy")

	await get_tree().create_timer(0.3).timeout
	get_tree().quit()

func _shot(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://shots/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())
