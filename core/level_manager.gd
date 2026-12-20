extends Node

signal level_initialized

const LEVELS_UIDS: Dictionary = {
	0: "uid://cuc8bmtorro5r",
	1: "uid://fpdsorj2260",
}

@export var player_packed: PackedScene

var _player: Node
var current_level_packed: PackedScene
var current_level: Node
var current_level_name: String
var current_level_author: String
var current_score: int
var current_time: float


func _ready() -> void:
	_player = player_packed.instantiate()
	current_time = 0
	EventsBus.item_collected.connect(_on_item_collected)


func _process(delta: float) -> void:
	if not get_tree().paused:
		current_time += delta


func load_level(level_to_load: int) -> void:
	SceneLoader.load_scene(LEVELS_UIDS[level_to_load], true)
	await SceneLoader.scene_loaded
	current_level_packed = SceneLoader.get_loaded_resource()
	current_level = _init_level()
	_set_level_author()
	_set_level_name(level_to_load)
	level_initialized.emit()


func _init_level() -> Node:
	var level = current_level_packed.instantiate()
	add_child(level)
	_add_player_to_level(level)
	return level


func end_level() -> void:
	current_level.remove_child(_player)
	current_level.queue_free()
	current_level = null


func _on_item_collected() -> void:
	current_score += 1


func _add_player_to_level(level: Node) -> void:
	level.add_child(_player)
	_player.position = level.player_spawn.position
	_player.set_camera_limits(level.get_level_bounds())


func toggle_pause_current_level(pause: bool) -> void:
	get_tree().paused = pause


func reload_current_level() -> void:
	var reloaded = _init_level()
	current_level.queue_free()
	current_level = reloaded


func _set_level_name(loaded_level: int) -> void:
	if current_level.level_name == "":
		current_level_name = current_level.level_name
		return
	current_level_name = str(loaded_level)


func _set_level_author() -> void:
	if current_level.designer_name == "":
		current_level_author = ProjectSettings.get_setting("global/author")
		return
	current_level_author = current_level.designer_name
