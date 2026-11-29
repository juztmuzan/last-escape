extends Control

func _on_btn_kembali_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
