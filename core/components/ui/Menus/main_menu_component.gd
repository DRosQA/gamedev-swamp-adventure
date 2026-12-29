class_name MainMenuComponent
extends Control

const menu_music_uid: String = "uid://b2au7umkmtcu8"
const game_scene_UID: String = "uid://d0syuhjbojpi4"

@export var credits_scene_packed: PackedScene

var credits_scene: Node
var game_name: String = ProjectSettings.get_setting("application/config/name")


func _ready() -> void:
	%TitleLabel.text = game_name
	%CreditsButton.visible = false
	if credits_scene_packed != null:
		%CreditsButton.visible = true


func _enter_tree() -> void:
	get_tree().paused = false
	AudioManager.play_music(menu_music_uid)
	Animate.fade_from_down(%Menu, 2.0)
	Animate.fade_from_up(%TitlePanel, 2.0)


func _on_quit_button_pressed() -> void:
	if credits_scene != null:
		credits_scene.queue_free()
		return
	get_tree().quit()


## load Credits Scene
func _on_credits_button_pressed() -> void:
	AudioManager.ui_button_clicked()
	credits_scene = credits_scene_packed.instantiate()
	add_child(credits_scene)


## start new game
func _on_start_button_pressed() -> void:
	AudioManager.ui_button_clicked()
	SceneLoader.load_scene(game_scene_UID)


func _on_meta_clicked(meta):
	# `meta` is not guaranteed to be a String, so convert it to a String
	# to avoid script errors at runtime.
	OS.shell_open(str(meta))
