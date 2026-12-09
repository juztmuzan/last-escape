extends Node2D

@onready var base: AnimatedSprite2D = $Base
@onready var active: AnimatedSprite2D = $Active
@onready var fire: Sprite2D = $Fire

# Player yang sedang berdiri di depan portal (null kalau tidak ada)
var player: CharacterBody2D = null

func _ready() -> void:
	base.play("default")
	update_portal_state()

func _process(delta: float) -> void:
	update_portal_state()
	if player and Input.is_action_just_pressed("interact"):
		try_open()

func update_portal_state() -> void:
	var progress := float(Controller.ember) / float(Controller.required_ember)
	if Controller.can_open_portal():
		fire.visible = false
		base.visible = false
		active.visible = true
		active.play("default")
	else:
		active.visible = false
		base.visible = true
		fire.visible = false
		fire.modulate.a = 1.0 - progress

func try_open() -> void:
	if Controller.can_open_portal():
		Controller.go_to_next_level()
	else:
		# Pesan muncul di tulisan atas kepala player (tempat "Tekan E").
		# Font ARCADECLASSIC tidak punya ":" dan "/", dan spasinya tipis,
		# jadi pakai kata "dari" dan spasi dobel.
		player.set_interaction_text("Api  belum  padam  %d  dari  %d" % [Controller.ember, Controller.required_ember])

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player = body
		body.show_interaction_prompt("Tekan E")

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		player = null
		body.hide_interaction_prompt()
