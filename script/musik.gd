extends AudioStreamPlayer

# Musik latar (autoload BackSound). Tiap scene punya lagu sendiri.
# Saat pindah scene, lagu lama memudar lalu lagu baru masuk.
# Kalau lagunya sama (misal menu -> kredit, atau ulang level setelah game over),
# lagu tetap jalan dan tidak diulang dari awal.
const LAGU := {
	"res://scene/main_menu.tscn": preload("res://assets/Music/musik_menu.wav"),
	"res://scene/kredit_menu.tscn": preload("res://assets/Music/musik_menu.wav"),
	"res://scene/intro.tscn": preload("res://assets/Music/musik_cerita_awal.wav"),
	"res://scene/last_escape.tscn": preload("res://assets/Music/musik_level1.wav"),
	"res://scene/cerita_level2.tscn": preload("res://assets/Music/musik_cerita_level2.wav"),
	"res://scene/level_2.tscn": preload("res://assets/Music/musik_level2.wav"),
	"res://scene/cerita_ending.tscn": preload("res://assets/Music/musik_ending.wav"),
}
const LAMA_PUDAR := 0.6
const VOLUME_DIAM := -40.0

var tween: Tween

func _ready() -> void:
	get_tree().scene_changed.connect(_ganti_lagu)
	# scene pertama (main menu) sudah ada sebelum sinyal sempat terpasang
	_ganti_lagu.call_deferred()

func _ganti_lagu() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var lagu: AudioStream = LAGU.get(scene.scene_file_path)
	if lagu == null or lagu == stream:
		return
	if tween:
		tween.kill()
	tween = create_tween()
	if playing:
		tween.tween_property(self, "volume_db", VOLUME_DIAM, LAMA_PUDAR)
	tween.tween_callback(_mulai.bind(lagu))
	tween.tween_property(self, "volume_db", 0.0, LAMA_PUDAR)

func _mulai(lagu: AudioStream) -> void:
	stream = lagu
	volume_db = VOLUME_DIAM
	play()
