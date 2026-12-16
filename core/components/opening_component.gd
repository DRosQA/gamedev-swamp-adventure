extends Node2D

@export var main_menu_UID: String = "uid://dqbue8swtynn7"
## The list of images to show in the opening sequence.
@export var opening_images: Array[Texture2D]


func _ready() -> void:
	#requires a SceneLoader singleton
	SceneLoader.load_scene(main_menu_UID, true)
	#_add_textures_to_container(images)
	#_transition_in()
	await SceneLoader.scene_loaded
	SceneLoader.change_scene_to_loaded()
