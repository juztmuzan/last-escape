extends Control

@onready var count_label: Label = $HBoxContainer/Count

func get_ember(ember: int) -> void:
	count_label.text = str(ember) + "/5"

func _ready() -> void:
	count_label.text = "0/5"
	Controller.connect("my_ember", get_ember)
