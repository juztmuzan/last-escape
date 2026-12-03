extends Control

@onready var count_label: Label = $HBoxContainer/Label

func get_lives(lives: int) -> void:
	count_label.text = "x" + str(lives)

func _ready() -> void:
	Controller.connect("my_lives", get_lives)
	get_lives(Controller.lives)
