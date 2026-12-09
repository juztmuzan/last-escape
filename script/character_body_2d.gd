extends CharacterBody2D


const SPEED = 150
const JUMP_VELOCITY = -350.0
const ACCEL = 600
const FRICTION = 1000
@onready var player_ui: AnimatedSprite2D = $AnimatedSprite2D
var interaction_label: Label
var spawn_position: Vector2
var is_dead: bool = false
var respawn_freeze_timer: float = 0.0
var interaction_count: int = 0
# true selama cutscene: player tidak bisa digerakkan (gravitasi tetap jalan)
var input_locked: bool = false

# Coyote time: boleh lompat sebentar setelah keluar platform.
@export var coyote_time: float = 0.1
var coyote_timer: float = 0.0
# Jump buffer: ingat tekan lompat sebentar sebelum menyentuh tanah.
@export var jump_buffer_time: float = 0.1
var jump_buffer_timer: float = 0.0

func _ready() -> void:
	spawn_position = global_position
	if Controller.has_checkpoint:
		global_position = Controller.checkpoint_position
	add_to_group("player")
	interaction_label = get_node_or_null("InteractionLabel")
	if interaction_label:
		interaction_label.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		var pause_layer := CanvasLayer.new()
		pause_layer.layer = 10
		pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		var menu: Control = load("res://scene/pause_menu.tscn").instantiate()
		get_tree().current_scene.add_child(pause_layer)
		pause_layer.add_child(menu)
		menu.show()
		get_tree().paused = true
		# Tombol ini sudah dipakai untuk membuka pause, jangan sampai ikut menutupnya lagi
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:

	if respawn_freeze_timer > 0.0:
		respawn_freeze_timer -= delta
		velocity = Vector2.ZERO
		return

	if velocity.x > 0 or velocity.x < 0:
		player_ui.animation = "run"
	else:
		player_ui.animation = "idle"
	

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		player_ui.animation = "jump"

	# Coyote time: reset timer saat di tanah, hitung mundur saat di udara.
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)

	# Jump buffer: simpan tekanan tombol lalu jalankan saat menyentuh tanah
	# atau masih dalam coyote time.
	if not input_locked and Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta
		if is_on_floor() or coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			jump_buffer_timer = 0.0

	# Variable jump height: lepaskan tombol saat naik untuk melompat lebih rendah.
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := 0.0 if input_locked else Input.get_axis("move_left", "move_right")
	var target_velocity := direction * SPEED
	if direction != 0:
		player_ui.flip_h = direction < 0
		velocity.x = move_toward(velocity.x, target_velocity, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, target_velocity, FRICTION * delta)

	move_and_slide()

func die() -> void:
	# Cegah nyawa berkurang dua kali saat kena dua spike di frame yang sama.
	if is_dead:
		return
	is_dead = true
	if Controller.lose_life():
		call_deferred("_respawn")
	else:
		call_deferred("_show_game_over")

func _show_game_over() -> void:
	var game_over_layer := CanvasLayer.new()
	game_over_layer.layer = 10
	game_over_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var menu: Control = load("res://scene/game_over_menu.tscn").instantiate()
	get_tree().current_scene.add_child(game_over_layer)
	game_over_layer.add_child(menu)
	get_tree().paused = true

func _respawn() -> void:
	if Controller.has_checkpoint:
		global_position = Controller.checkpoint_position
	else:
		global_position = spawn_position
	velocity = Vector2.ZERO
	is_dead = false
	respawn_freeze_timer = 0.4
	Controller.player_respawned.emit()

func show_interaction_prompt(text: String) -> void:
	if not interaction_label:
		return
	interaction_count += 1
	if interaction_count == 1:
		interaction_label.text = text
		interaction_label.visible = true

func hide_interaction_prompt() -> void:
	if not interaction_label:
		return
	interaction_count -= 1
	if interaction_count <= 0:
		interaction_label.visible = false

# Ganti tulisan yang sedang tampil (contoh: pesan portal) tanpa mengubah hitungan.
func set_interaction_text(text: String) -> void:
	if interaction_label and interaction_label.visible:
		interaction_label.text = text
