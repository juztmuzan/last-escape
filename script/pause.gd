extends Control

const LAMA_MUNCUL := 0.15

func _ready() -> void:
	visible = false
	# Muncul pelan supaya tidak kaget
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, LAMA_MUNCUL)

func _unhandled_input(event: InputEvent) -> void:
	# Tekan Esc / P lagi = lanjut main
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_on_btn_resume_pressed()

func _on_btn_resume_pressed() -> void:
	get_tree().paused = false
	get_parent().queue_free()

func _on_btn_menu_pressed() -> void:
	get_tree().paused = false
	get_parent().queue_free()
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
