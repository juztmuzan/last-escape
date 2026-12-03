extends Control

func _ready() -> void:
	visible = false

func _on_btn_resume_pressed() -> void:
	get_tree().paused = false
	get_parent().queue_free()

func _on_btn_menu_pressed() -> void:
	get_tree().paused = false
	get_parent().queue_free()
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
