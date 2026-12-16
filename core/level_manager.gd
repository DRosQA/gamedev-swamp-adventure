extends Node

const LEVELS_UIDS: Dictionary = {
	1: "uid://fpdsorj2260",
}
const PLAYER_UID: String = "uid://diu4m4xbplxs"

var _player: Node
var _current_level: Node
var _level: Node


func _ready() -> void:
	_player = load(PLAYER_UID).instantiate()


func init_level(level_to_load: int) -> void:
	SceneLoader.load_scene(LEVELS_UIDS[level_to_load], true)
	await SceneLoader.scene_loaded
	_level = SceneLoader.get_loaded_resource().instantiate()
	add_child(_level)
	add_player_to_level()
	_current_level = _level
	_level = null


func end_level() -> void:
	_current_level.remove_child(_player)
	_current_level.queue_free()


func add_player_to_level() -> void:
	_level.add_child(_player)
	_player.position = _level.player_spawn.position
	_player.set_camera_limits(_level.get_level_bounds())
