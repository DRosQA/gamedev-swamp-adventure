extends Node

var show_tutorials: bool = true
var _tutorials: Array[Node]
var _tutorials_on_screen: Dictionary[Node, bool]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_tutorials = get_tree().get_nodes_in_group("tutorial_prompts")
	_toggle_tutorials_visibility(show_tutorials)
	if show_tutorials:
		_add_vis_check_for_tutorials()


func _process(_delta: float) -> void:
	_hide_completed_tutorials()


func _toggle_tutorials_visibility(display: bool) -> void:
	for prompt in _tutorials:
		prompt.visible = display


func _add_vis_check_for_tutorials() -> void:
	for node in _tutorials:
		var vis_check = VisibleOnScreenNotifier2D.new()
		node.add_child(vis_check)
		vis_check.screen_entered.connect(_on_tutorial_visible.bind(node))
		vis_check.screen_exited.connect(_on_tutorial_not_visible.bind(node))


func _on_tutorial_visible(prompt: Node) -> void:
	_tutorials_on_screen[prompt] = true
	while _tutorials_on_screen[prompt] and prompt.visible:
			Animate.pulse(prompt, 2, 1)
			await get_tree().create_timer(3.0).timeout


func _on_tutorial_not_visible(prompt: Node) -> void:
	_tutorials_on_screen[prompt] = false


func _hide_completed_tutorials() -> void:
	for prompt in _tutorials_on_screen:
		if _check_for_tutorial_input(prompt.texture.path):
			prompt.visible = false


func _check_for_tutorial_input(prompt_interaction: String) -> bool:
	return Input.is_action_just_pressed(prompt_interaction)
