extends Node

const VERSION_SETTING: String = "application/config/version"

var show_debug = false


func _ready() -> void:
	_add_version_to_info_label()
	self.visible = show_debug


func _process(_delta: float) -> void:
	_toggle_debug()
	# don't update invisible debug overlay
	if self.visible:
		_set_fps_label()
		_reset_input_label()
		_set_node_label()


# add to built-in _input method to catch inputs
func _input(event) -> void:
	if self.visible:
		%InputValue.set_text(str(event.as_text()))


func _add_version_to_info_label() -> void:
	var version_str: String = ProjectSettings.get_setting(VERSION_SETTING)
	%VersionInfo.text += version_str


func _set_fps_label() -> void:
	%FpsValue.set_text(str(Engine.get_frames_per_second()))


func _set_node_label() -> void:
	%NodeValue.set_text(str(get_tree().get_node_count()))


# reset label when nothing is pressed
func _reset_input_label() -> void:
	if not Input.is_anything_pressed():
		%InputValue.set_text("")


func _toggle_debug():
	if Input.is_action_just_pressed("debug_toggle"):
		self.visible = not self.visible
		print("toggled to ", self.visible)
