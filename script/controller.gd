extends Node

var ember: int = 0

var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false

var required_ember: int = 5
var current_level_id: int = 1

var lives: int = 3

signal my_lives(lives : int)

func lose_life() -> bool:
	lives -= 1
	emit_signal("my_lives", lives)
	return lives > 0

func reset_lives() -> void:
	lives = 3
	emit_signal("my_lives", lives)

signal my_ember(ember : int)

func add_ember() -> void:
	ember += 1
	emit_signal("my_ember", ember)

func reset_ember() -> void:
	ember = 0
	emit_signal("my_ember", ember)

func set_checkpoint(pos: Vector2) -> void:
	checkpoint_position = pos
	has_checkpoint = true

func can_open_portal() -> bool:
	return ember >= required_ember

func start_level(level_id: int) -> void:
	has_checkpoint = false
	current_level_id = level_id
	required_ember = 5
	reset_ember()

func go_to_next_level() -> void:
	# Nyawa dibawa ke level berikutnya. Jika masih punya minimal 2 nyawa,
	# dapat bonus tambahan (nyawa_sekarang - 1) bawaan ke level berikutnya.
	if lives >= 2:
		var bonus: int = lives - 1
		lives += bonus
		emit_signal("my_lives", lives)
	var next_id: int = current_level_id + 1
	start_level(next_id)
	match next_id:
		2: get_tree().change_scene_to_file("res://scene/level_2.tscn")

func on_lever_activated(color: StringName) -> void:
	var platforms := get_tree().get_nodes_in_group("lever_platform")
	for platform in platforms:
		if platform.get("color") == color:
			platform.unlock_platform()
