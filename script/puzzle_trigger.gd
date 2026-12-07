extends Area2D

# Potongan jembatan yang ditunjukkan saat cutscene, berkedip sesuai urutan ini
@export var pieces: Array[Node2D] = []
# Titik tengah jurang yang dilihat kamera saat cutscene (posisi global)
@export var view_center: Vector2 = Vector2(-124, -64)
# Zoom kamera saat cutscene. Makin kecil = makin jauh. Zoom normal level ini 3.5
@export var view_zoom: float = 2.4

# Cutscene cukup sekali. Kalau game over, scene dimuat ulang dan ini kembali false
var played: bool = false

func _on_body_entered(body: Node2D) -> void:
	if played or not body.is_in_group("player"):
		return
	played = true
	await _play_cutscene(body)
	# Setelah pemain melihat jembatan yang pecah, tuas "?" jadi bisa dipakai
	get_tree().call_group("puzzle_lever", "open_puzzle")

func _play_cutscene(player: Node2D) -> void:
	var cam := get_viewport().get_camera_2d()
	var normal_zoom := cam.zoom
	player.input_locked = true
	cam.cutscene_focus = view_center
	cam.in_cutscene = true
	await _zoom_to(cam, Vector2(view_zoom, view_zoom))
	for piece in pieces:
		await _blink(piece)
	await get_tree().create_timer(0.5, false).timeout
	cam.in_cutscene = false
	await _zoom_to(cam, normal_zoom)
	player.input_locked = false

func _zoom_to(cam: Camera2D, target: Vector2) -> void:
	var tween := create_tween()
	tween.tween_property(cam, "zoom", target, 0.8).set_trans(Tween.TRANS_SINE)
	await tween.finished

# Potongan menyala terang 3 kali
func _blink(piece: Node2D) -> void:
	for i in 3:
		piece.modulate = Color(2, 2, 2)
		await get_tree().create_timer(0.12, false).timeout
		piece.modulate = Color.WHITE
		await get_tree().create_timer(0.12, false).timeout
