extends Node

signal level_initialized

const LEVELS_UIDS: Dictionary = {
	0: "uid://cuc8bmtorro5r",
	1: "uid://fpdsorj2260",
}
const _item_collection_sounds: Array[String] = [
"uid://b6joy5ar3fjrr",
"uid://bd6gsq0208yw",
"uid://dyjhp7cj7l115",
"uid://bbu2m1nknlthk",
"uid://bbiigyjdm7ywa",
"uid://b8883s165p2j4",
"uid://b7uic1oxqpgqa",
"uid://d1pdpjd33efyx",
"uid://wg7p57o76ec3",
]

@export var player_packed: PackedScene

var _player: Node
var current_level_packed: PackedScene
var current_level: Node
var current_level_name: String
var current_level_author: String
var current_score: int
var current_time: float


func _ready() -> void:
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
	# -1 for reloads
	if level_to_load != -1:
		_set_level_author()
		_set_level_name(level_to_load)


func _init_level() -> Node:
	var level = current_level_packed.instantiate()
	add_child(level)
	level.add_player(player_packed.instantiate())
	level_initialized.emit()
	return level


func end_level() -> void:
	current_level.remove_child(_player)
	current_level.queue_free()
	current_level = null


func _on_item_collected() -> void:
	current_score += 1
	AudioManager.play_sound(_item_collection_sounds.pick_random())


func toggle_pause_current_level(pause: bool) -> void:
	get_tree().paused = pause


func reload_current_level() -> void:
	current_level.queue_free()
	current_score = 0
	current_time = 0
	current_level = _init_level()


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
