extends Control

func _on_btn_ulang_pressed() -> void:
	Controller.reset_lives()
	Controller.start_level(Controller.current_level_id)
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_btn_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
