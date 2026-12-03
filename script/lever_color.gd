extends Area2D

signal activated(color: StringName)
signal deactivated(color: StringName)

@export var color: StringName
@export var active_texture: Texture2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var original_texture: Texture2D = sprite.texture

var player_near: bool = false
var is_activated: bool = false

func _ready() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		body.show_interaction_prompt("Tekan E")

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		body.hide_interaction_prompt()

func _process(delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		is_activated = not is_activated
		if is_activated:
			if active_texture:
				sprite.texture = active_texture
			else:
				sprite.flip_h = true
			activated.emit(color)
		else:
			sprite.texture = original_texture
			sprite.flip_h = false
			deactivated.emit(color)
