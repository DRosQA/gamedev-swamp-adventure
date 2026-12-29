extends Node

const main_menu_uid: String = "uid://dqbue8swtynn7"

@onready var author: Node = %Author
@onready var level_name: Node = %Level
@onready var minutes: Node = %Minutes
@onready var seconds: Node = %Seconds
@onready var score: Node = %Score

#
#func _enter_tree() -> void:
	#_animate_in()
	#_pause_game(true)
#
#
#func _exit_tree() -> void:
	#await _animate_out()
	#_pause_game(false)


func _animate_in() -> Signal:
	#AudioManager.pause_music()
	Animate.fade_in(%Overlay)
	return Animate.fade_from_right(%InfoContainer)


func _animate_out() -> Signal:
	AudioManager.resume_music()
	Animate.fade_out(%Overlay)
	return Animate.fade_to_left(%InfoContainer)


func pause_game() -> void:
	_animate_in()
	get_tree().paused = true
	print("pausing")


func resume_game() -> void:
	await _animate_out()
	get_tree().paused = false
	print("resuming")
	get_parent().remove_child(self)


func _on_resume_pressed() -> void:
	AudioManager.ui_button_clicked()
	resume_game()


func _on_quit_pressed() -> void:
	AudioManager.ui_button_clicked()
	get_tree().quit()


func _on_main_menu_pressed() -> void:
	AudioManager.ui_button_clicked()
	SceneLoader.load_scene(main_menu_uid)


func _on_restart_pressed() -> void:
	AudioManager.ui_button_clicked()
	EventsBus.level_restarted.emit()
	resume_game()
