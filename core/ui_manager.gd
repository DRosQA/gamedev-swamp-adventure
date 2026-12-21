extends Node

signal game_paused(paused: bool)

@export var pause_menu_packed: PackedScene
@export var level_ui_packed: PackedScene

var main_menu_uid: String = "uid://dqbue8swtynn7"
var _pause_menu: Node
var _level_ui: Node
var _current_level_author: String
var _current_level_name: String
var _current_level_score: int
var _current_level_time: float
var _current_time_minutes: int
var _current_time_seconds: int


func _ready() -> void:
	_pause_menu = pause_menu_packed.instantiate()
	_level_ui = level_ui_packed.instantiate()
	add_child(_level_ui)
	_connect_component_singals()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	_handle_pausing()
	_update_level_ui()


func update_level_data(level_author: String, level_name: String) -> void:
	_current_level_name = level_name
	_current_level_author = level_author


func update_level_score(score: int) -> void:
	_current_level_score = score


func update_level_time(time: float) -> void:
	_current_level_time = time
	_current_time_minutes = floor(_current_level_time / 60)
	_current_time_seconds = floor(_current_level_time - (_current_time_minutes * 60))


func _update_level_ui()-> void:
	if _current_level_score > int(_level_ui.score.text):
		Animate.wiggle(_level_ui.score, -10)
		Animate.pulse(_level_ui.score)
		Animate.wiggle(_level_ui.score_image, 10)
	_level_ui.score.text = str(_current_level_score)
	if _current_time_minutes > int(_level_ui.minutes.text):
		Animate.pulse(_level_ui.minutes)
	_level_ui.minutes.text = str(_current_time_minutes).pad_zeros(2)
	_level_ui.seconds.text = str(_current_time_seconds).pad_zeros(2)


func _handle_pausing() -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if not _pause_menu.is_inside_tree():
			_pause_game()
			_update_pause_menu()


func _update_pause_menu() -> void:
	_pause_menu.level_name.text = _current_level_name
	_pause_menu.author.text = _current_level_author
	_pause_menu.minutes.text = str(_current_time_minutes).pad_zeros(2)
	_pause_menu.seconds.text = str(_current_time_seconds).pad_zeros(2)
	_pause_menu.score.text = str(_current_level_score)


func _on_main_menu_button_pressed() -> void:
	SceneLoader.load_scene(main_menu_uid)


func _pause_game() -> void:
	game_paused.emit(true)
	self.add_child(_pause_menu)


func resume_game() -> void:
	game_paused.emit(false)
	_pause_menu._exit_tree()
	self.remove_child(_pause_menu)
	#self.call_deferred("remove_child", _pause_menu)


func _quit_to_main() -> void:
	SceneLoader.load_scene(main_menu_uid)


func _connect_component_singals() -> void:
	_pause_menu.resume_pressed.connect(resume_game)
	_pause_menu.main_menu_pressed.connect(_quit_to_main)
