class_name GameManager extends Node

@onready var level_manager: Node = %LevelManager


func _ready() -> void:
	load_level(1)


func load_level(level_id: int = 1) -> void:
	level_manager.init_level(level_id)
