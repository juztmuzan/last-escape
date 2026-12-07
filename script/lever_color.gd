extends Area2D

signal activated(color: StringName)
signal deactivated(color: StringName)

@export var color: StringName
@export var active_texture: Texture2D
# Tulisan yang muncul di atas player saat mendekati tuas
@export var prompt_text: String = "Tekan E"
# true = tuas pegas: tiap tekan E kirim "activated" sekali, lalu tuas balik sendiri
@export var spring_back: bool = false
# Berapa detik tuas pegas tertarik sebelum balik ke posisi awal
@export var spring_back_time: float = 0.3
# true = tuas puzzle Dekomposisi: muncul "?" dan tidak bisa dipakai sampai player tiba di area puzzle
@export var locked_until_puzzle: bool = false
# true = cukup ditarik sekali, setelah itu tidak bisa dimatikan lagi
@export var one_shot: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var original_texture: Texture2D = sprite.texture

# Player yang sedang berdiri di dekat tuas (null = tidak ada)
var player: Node2D = null
var is_activated: bool = false
# Diisi oleh lift: true selama lift bergerak, jadi tuas tidak bisa dipakai
var locked: bool = false
# Jadi true saat player sampai di area puzzle (lewat open_puzzle)
var puzzle_open: bool = false
# true = tuas ini sedang menampilkan tulisan di atas player
var prompt_shown: bool = false

func _ready() -> void:
	if locked_until_puzzle:
		add_to_group("puzzle_lever")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_clear_prompt()
		player = null

func _process(_delta: float) -> void:
	if player == null or locked or _waiting_for_puzzle():
		return
	if one_shot and is_activated:
		return
	if not Input.is_action_just_pressed("interact"):
		return
	if spring_back:
		_pull()
	else:
		_toggle()
	_update_prompt()

# Dipanggil untuk semua tuas di grup "puzzle_lever" saat player sampai di area puzzle
func open_puzzle() -> void:
	puzzle_open = true
	_update_prompt()

func _waiting_for_puzzle() -> bool:
	return locked_until_puzzle and not puzzle_open

# Pilih tulisan di atas player sesuai keadaan tuas.
# Player menghitung berapa tuas yang sedang memakai tulisan, jadi setiap
# show_interaction_prompt harus dibalas tepat satu hide_interaction_prompt.
func _update_prompt() -> void:
	if player == null:
		return
	_clear_prompt()
	if one_shot and is_activated:
		return
	if _waiting_for_puzzle():
		player.show_interaction_prompt("?")
	else:
		player.show_interaction_prompt(prompt_text)
	prompt_shown = true

func _clear_prompt() -> void:
	if prompt_shown and player != null:
		player.hide_interaction_prompt()
	prompt_shown = false

# Tuas biasa (Level 1): tekan sekali nyala, tekan lagi mati
func _toggle() -> void:
	is_activated = not is_activated
	if is_activated:
		_show_pulled()
		activated.emit(color)
	else:
		_show_normal()
		deactivated.emit(color)

# Tuas pegas (lift): tarik, kirim 1 perintah, lalu balik sendiri
func _pull() -> void:
	if is_activated:
		return # masih tertarik, tunggu balik dulu
	is_activated = true
	_show_pulled()
	activated.emit(color)
	await get_tree().create_timer(spring_back_time).timeout
	_show_normal()
	is_activated = false

func _show_pulled() -> void:
	if active_texture:
		sprite.texture = active_texture
	else:
		sprite.flip_h = true

func _show_normal() -> void:
	sprite.texture = original_texture
	sprite.flip_h = false
