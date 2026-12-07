extends Camera2D

@onready var player: CharacterBody2D = get_parent().get_node("CharacterBody2D")

@export var min_x: float = -3526.0
@export var max_x: float = 2500.0
@export var min_y: float = -600.0
@export var max_y: float = 2000.0
@export var smoothing_speed: float = 8.0

## Jarak cek tanah di bawah player. Kalau jatuh dan tidak ada tanah sejauh ini, kamera berhenti turun.
@export var ground_check_distance: float = 300.0

var target_y: float = 0.0
var was_dead: bool = false
# Diisi oleh cutscene: selama true, kamera melihat cutscene_focus, bukan player
var in_cutscene: bool = false
var cutscene_focus: Vector2 = Vector2.ZERO

func _ready() -> void:
	target_y = clamp(player.global_position.y, min_y, max_y)

func _physics_process(delta: float) -> void:
	var target_x: float = clamp(player.global_position.x, min_x, max_x)

	if player.is_dead:
		was_dead = true
	else:
		var falling: bool = player.velocity.y > 0.0 and not player.is_on_floor()
		if not falling or _has_ground_below():
			target_y = clamp(player.global_position.y, min_y, max_y)

	var target_position: Vector2 = Vector2(target_x, target_y)
	if in_cutscene:
		target_position = cutscene_focus

	if was_dead:
		was_dead = false
		global_position = Vector2(target_x, target_y)
		reset_smoothing()
		reset_physics_interpolation()
		return

	global_position = global_position.lerp(target_position, smoothing_speed * delta)

func _has_ground_below() -> bool:
	var from: Vector2 = player.global_position
	var to: Vector2 = from + Vector2(0.0, ground_check_distance)
	var query := PhysicsRayQueryParameters2D.create(from, to, player.collision_mask, [player.get_rid()])
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()
