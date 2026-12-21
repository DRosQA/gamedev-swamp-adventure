extends Node

signal resume_pressed

const main_menu_uid: String = "uid://dqbue8swtynn7"

@onready var author: Node = %Author
@onready var level_name: Node = %Level
@onready var minutes: Node = %Minutes
@onready var seconds: Node = %Seconds
@onready var score: Node = %Score


func _enter_tree() -> void:
	Animate.fade_in(%Overlay)
	Animate.fade_from_right(%InfoContainer)


func _exit_tree() -> void:
	Animate.fade_out(%Overlay)
	await Animate.fade_to_left(%InfoContainer)


func _on_resume_pressed() -> void:
	resume_pressed.emit()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_main_menu_pressed() -> void:
	SceneLoader.load_scene(main_menu_uid)


func _on_restart_pressed() -> void:
	EventsBus.level_restarted.emit()
