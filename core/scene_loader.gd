extends Node

signal progress_changed(new_progress)
signal scene_loaded

const loading_screen_UID: String = "uid://0m4k4dhua4w7"

var _loading_screen_scene: PackedScene = preload(loading_screen_UID)
var _progress_array: Array = []
var _scene_to_load: String
var _loaded_resource: Resource
var _load_silently: bool = false
var _is_loading: bool = false


func _ready() -> void:
	#if loading_screen_UID == null or loading_screen_UID == "":
		#push_error("no loading screen path/UID provided")
		#get_tree().quit()
	#_loading_screen = _loading_screen_scene.instantiate()
	#add_child(_loading_screen)
	set_process(false)


func _process(_delta: float) -> void:
	progress_changed.emit(_progress_array.pop_back())
	match(_get_status()):
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("loading failed")
			set_process(false)
		ResourceLoader.THREAD_LOAD_LOADED:
			_loaded_resource = ResourceLoader.load_threaded_get(_scene_to_load)
			_is_loading = false
			print("loading finished")
			if not _load_silently:
				change_scene_to_loaded()
			scene_loaded.emit()
			set_process(false)


func load_scene(scene_to_load: String, load_silently: bool = false) -> void:
	_scene_to_load = scene_to_load
	_load_silently = load_silently
	if _scene_to_load != null and _scene_to_load != "":
		if ResourceLoader.has_cached(_scene_to_load):
			_loaded_resource = ResourceLoader.load(_scene_to_load)
			if not _load_silently:
				change_scene_to_loaded()
			call_deferred("emit_signal", "scene_loaded")
			return
		var state: Error = ResourceLoader.load_threaded_request(_scene_to_load)
		if state != OK:
			push_error("failed to load scene: %d" % state)
			get_tree().quit()
		if not _load_silently:
			_change_scene_to_loading_screen()
		_is_loading = true
		set_process(true)
		return
	push_error("Scene path is empty")


func get_progress() -> float:
	ResourceLoader.load_threaded_get_status(_scene_to_load, _progress_array)
	return _progress_array.pop_back()


func change_scene_to_loaded() -> void:
	_change_scene_to(_loaded_resource)


func _change_scene_to_loading_screen() -> void:
	get_tree().change_scene_to_packed(_loading_screen_scene)


func get_loaded_resource() -> PackedScene:
	return _loaded_resource


func _get_status() -> ResourceLoader.ThreadLoadStatus:
	return ResourceLoader.load_threaded_get_status(_scene_to_load)


func _change_scene_to(
	target_scene: PackedScene,
	message: String = "failed to change scenes: %d",
) -> void:
	var err = get_tree().change_scene_to_packed(target_scene)
	if err:
		push_error(message % err)
		get_tree().quit()
