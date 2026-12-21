class_name GameManager extends Node

@onready var _level_manager: Node = %LevelManager
@onready var _ui_manager: Node = %UILayer


func _ready() -> void:
	_connect_component_signals()
	#launch_level(0)
	await launch_level(1)


func _process(_delta: float) -> void:
	_ui_manager.update_level_score(_level_manager.current_score)
	_ui_manager.update_level_time(_level_manager.current_time)


func launch_level(level_id: int = 1) -> void:
	_level_manager.load_level(level_id)
	await _level_manager.level_loaded
	_ui_manager.update_level_data(
		_level_manager.current_level_author,
		_level_manager.current_level_name
	)


func _on_game_paused(should_pause: bool) -> void:
	_level_manager.toggle_pause_current_level(should_pause)


func _on_level_restarted() -> void:
	_level_manager.reload_current_level()
	_ui_manager.resume_game()


func _connect_component_signals()-> void:
	_ui_manager.game_paused.connect(_on_game_paused.bind())
	EventsBus.level_restarted.connect(_on_level_restarted)
