extends Control
# Layar "Kontrol Player": tampil setelah cerita pembuka, sebelum level 1.
# Tekan E / Spasi / klik untuk mulai main.

@export_file("*.tscn") var next_scene: String = "res://scene/last_escape.tscn"
## Jeda sebelum tombol diterima, supaya tekanan E/Spasi dari cerita sebelumnya
## tidak langsung melewati layar ini.
@export var jeda_masuk: float = 0.8

const LAMA_FADE := 0.35

@onready var petunjuk: Label = $Petunjuk
@onready var fade: ColorRect = $Fade

var waktu: float = 0.0
var selesai: bool = false

func _ready() -> void:
	petunjuk.visible = false
	fade.color.a = 1.0
	create_tween().tween_property(fade, "color:a", 0.0, LAMA_FADE)

func _process(delta: float) -> void:
	waktu += delta
	# Petunjuk muncul setelah jeda, lalu berkedip
	petunjuk.visible = waktu >= jeda_masuk and fmod(waktu, 1.0) < 0.7

func _unhandled_input(event: InputEvent) -> void:
	if selesai or waktu < jeda_masuk:
		return
	var tekan_klik: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or tekan_klik:
		get_viewport().set_input_as_handled()
		_mulai()

func _mulai() -> void:
	selesai = true
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, LAMA_FADE)
	await tween.finished
	get_tree().change_scene_to_file(next_scene)
