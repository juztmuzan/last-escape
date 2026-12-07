extends Control

const LAMA_FADE := 0.35

@onready var fade: ColorRect = $Fade

func _ready() -> void:
	# Masuk pelan dari layar hitam, supaya tidak muncul mendadak
	fade.color.a = 1.0
	create_tween().tween_property(fade, "color:a", 0.0, LAMA_FADE)

func _unhandled_input(event: InputEvent) -> void:
	# Tombol Esc juga bisa dipakai untuk kembali ke menu
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_btn_kembali_pressed()

func _on_btn_kembali_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
