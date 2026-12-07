extends Control

const LAMA_MUNCUL := 0.4

func _ready() -> void:
	# Muncul pelan setelah pemain kehabisan nyawa
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, LAMA_MUNCUL)

func _on_btn_ulang_pressed() -> void:
	Controller.reset_lives()
	Controller.start_level(Controller.current_level_id)
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_btn_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
