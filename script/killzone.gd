extends Area2D

@onready var timer: Timer = $Timer

var dead_body: Node2D = null

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		dead_body = body
		timer.start()

func _on_timer_timeout() -> void:
	if dead_body != null:
		dead_body.die()
		dead_body = null
