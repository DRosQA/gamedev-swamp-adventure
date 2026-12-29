extends Control

## Maps the names of input actions to readable names for users.
@export var action_name_map: Dictionary[StringName, String]
## Maximum number of inputs per action
@export_range(1, 5) var max_inputs_per_action: int = 2
## The header to each input group.
@export var action_group_names: Array[String]
## Plugin used to get icons for inputs. I used ControllerIcons addon
@export var input_icons: GDScript

@onready var input_action_names: Array[StringName] = action_name_map.keys()
@onready var readable_action_names: Array[String] = action_name_map.values()

var _action_button_map: Dictionary = {}
var _button_readable_input_map: Dictionary = {}
var _editing_action_name: String = ""
var _editing_action_group: int = 0
var _last_input_readable_name

const BUTTON_NAME_GROUP_STRING: String = "%s:%d"

signal already_assigned(action_name: String, input_name: String)
signal button_clicked(action_name: String, readable_input_name: String)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _get_action_inputs() -> void:
	for action_name in input_action_names:
		var input_events = InputMap.action_get_events(action_name)
		if input_events.size() < 1:
			continue
		var readable_name: String = action_name_map[action_name]
		_add_action_options(action_name, readable_name, input_events)


func _add_action_options(
	action_name: String,
	readable_action_name: String,
	input_events: Array[InputEvent],
) -> void:
	var new_action_box = %ActionBoxContainer.duplicate()
	new_action_box.visible = true
	new_action_box.get_child(0).text = readable_action_name
	for group_iter in range(max_inputs_per_action):
		var input_event: InputEvent
		if group_iter < input_events.size():
			input_event = input_events[group_iter]
		var text = input_event.as_text()
		var icon: Texture
		if input_icons:
			icon = _set_controller_icon(text)
		var content = icon if icon else text
		var button: Button = _add_new_button(content, new_action_box)
		_connect_button_and_add_to_maps(button, text, action_name, group_iter)
	%ParentBoxContainer.add_child(new_action_box)


func _set_controller_icon(input: String) -> Texture:
	var icon = ControllerIconTexture.new()
	icon.path = input
	return icon


func _add_new_button(content: Variant, container: Control) -> Button:
	var new_button := Button.new()
	#if button_minimum_size.x > 0:
		#new_button.custom_minimum_size.x = button_minimum_size.x
		#new_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	#else:
	new_button.size_flags_horizontal = SIZE_EXPAND_FILL
	#if button_minimum_size.y > 0:
		#new_button.custom_minimum_size.y = button_minimum_size.y
		#new_button.size_flags_vertical = SIZE_SHRINK_CENTER
	#else:
	new_button.size_flags_vertical = SIZE_EXPAND_FILL
	new_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	new_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if content is Texture:
		new_button.icon = content
	elif content is String:
		new_button.text = content
	container.add_child(new_button)
	return new_button


func _connect_button_and_add_to_maps(
	button: Button,
	input_name: String,
	action_name: String,
	group_iter: int,
) -> void:
	button.pressed.connect(_on_button_pressed.bind(action_name, group_iter))
	_button_readable_input_map[button] = input_name
	_add_to_action_button_map(action_name, group_iter, button)


func _on_button_pressed(action_name: String, action_group: int) -> void:
	_editing_action_name = action_name
	_editing_action_group = action_group
	var button = _get_button_by_action(action_name, action_group)
	var readable_input_name: String
	if button and button in _button_readable_input_map:
		readable_input_name = _button_readable_input_map[button]
	_replace_action(action_name, readable_input_name)


func _add_to_action_button_map(
	action_name: String,
	action_group: int,
	button_node: BaseButton,
) -> void:
	var key_string: String = BUTTON_NAME_GROUP_STRING % [action_name, action_group]
	_action_button_map[key_string] = button_node


func _get_button_by_action(action_name: String, action_group: int) -> Button:
	var key_string: String = BUTTON_NAME_GROUP_STRING % [action_name, action_group]
	if key_string in _action_button_map:
		return _action_button_map[key_string]
	return null


func _replace_action(action_name: String, readable_input_name: String = "") -> void:
	var readable_action_name = tr(action_name_map[action_name])
	button_clicked.emit(readable_action_name, readable_input_name)
