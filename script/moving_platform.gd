extends AnimatableBody2D

@export var travel: Vector2 = Vector2(80, 0)
@export var duration: float = 2.5
@export var needs_lever: bool = true
@export var color: StringName
@export var target_position: Vector2 = Vector2(0, 0)

var start: Vector2
var timer: float = 0.0
var going: bool = true
var unlocked: bool = false

func _ready() -> void:
	start = global_position
	if needs_lever:
		unlocked = false
		add_to_group("lever_platform")
	else:
		unlocked = true

func _process(delta: float) -> void:
	if not unlocked:
		return
	timer += delta
	var t := timer / duration
	if t >  1.0:
		t = 1.0
	elif t < 0.0:
		t = 0.0
	if not going:
		t = 1.0 - t
	global_position = start + travel * t
	if timer >= duration:
		timer = 0.0
		going = not going

func unlock_platform(_color: StringName) -> void:
	unlocked = true

func lock_platform(_color: StringName) -> void:
	unlocked = false

func reposition(_color: StringName) -> void:
	global_position = target_position
