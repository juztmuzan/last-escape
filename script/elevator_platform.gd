extends AnimatableBody2D

# Jarak antar lantai dalam pixel (1 tile = 16 px)
@export var floor_height: float = 80.0
# Kecepatan lift dalam pixel per detik
@export var move_speed: float = 100.0
# Lantai paling atas. Lantai paling bawah selalu 0 (posisi awal lift)
@export var max_floor: int = 3
# Jatah tekan tuas. Habis sebelum sampai lantai paling atas = gagal
@export var max_presses: int = 3
# Lama lampu berkedip merah (detik) sebelum lift kembali ke lantai 0
@export var fail_delay: float = 1.0

# Nomor frame di elevator_lamp.png
const LAMP_OFF := 0
const LAMP_ON := 1
const LAMP_FAIL := 2

var start_y: float            # posisi Y lift saat di lantai 0
var current_floor: int = 0    # lantai tujuan lift sekarang
var presses_left: int = 0     # sisa jatah tekan
var is_failing: bool = false  # true selama lampu berkedip merah

@onready var lamps: Array = $Lamps.get_children()

func _ready() -> void:
	start_y = position.y
	presses_left = max_presses
	_update_lamps()
	Controller.player_respawned.connect(_on_player_respawned)

# Tuas kiri: naik 2 lantai
func go_up_2(_color: StringName) -> void:
	_use_press(current_floor + 2)

# Tuas kanan: turun 1 lantai
func go_down_1(_color: StringName) -> void:
	_use_press(current_floor - 1)

# Setiap tekan memakai 1 jatah, walaupun lantainya tidak ada (lift diam)
func _use_press(new_floor: int) -> void:
	if presses_left <= 0:
		return
	presses_left -= 1
	_update_lamps()
	if new_floor >= 0 and new_floor <= max_floor:
		current_floor = new_floor

func _physics_process(delta: float) -> void:
	# Di Godot, makin ke atas Y makin kecil, jadi lantai tinggi = start_y dikurangi
	var target_y := start_y - current_floor * floor_height
	position.y = move_toward(position.y, target_y, move_speed * delta)
	var moving := not is_equal_approx(position.y, target_y)

	# Jatah habis, lift sudah berhenti, tapi belum di lantai paling atas = gagal
	if presses_left == 0 and not moving and current_floor != max_floor and not is_failing:
		_fail()

	# Tuas terkunci saat lift bergerak, saat gagal, atau saat jatah habis
	var locked := moving or is_failing or presses_left == 0
	for child in get_children():
		if "locked" in child:
			child.locked = locked

# Gagal: lampu berkedip merah 3 kali, lalu lift kembali ke lantai 0
func _fail() -> void:
	is_failing = true
	var blink_time := fail_delay / 6.0
	for i in 3:
		_set_all_lamps(LAMP_FAIL)
		await get_tree().create_timer(blink_time, false).timeout
		_set_all_lamps(LAMP_OFF)
		await get_tree().create_timer(blink_time, false).timeout
	_reset()

# Kembali ke lantai 0 dengan jatah penuh (lift turun pelan membawa player)
func _reset() -> void:
	current_floor = 0
	presses_left = max_presses
	is_failing = false
	_update_lamps()

# Lampu menyala sebanyak sisa jatah, mati mulai dari kanan
func _update_lamps() -> void:
	for i in lamps.size():
		lamps[i].frame = LAMP_ON if i < presses_left else LAMP_OFF

func _set_all_lamps(frame: int) -> void:
	for lamp in lamps:
		lamp.frame = frame

# Player respawn: lift langsung kembali ke lantai 0 dengan jatah penuh
func _on_player_respawned() -> void:
	_reset()
	position.y = start_y
	reset_physics_interpolation()
