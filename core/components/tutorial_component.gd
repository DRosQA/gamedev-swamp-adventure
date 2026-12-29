extends Node

@export var action: String
@export var delay: float

var _show_tutorials: bool = true

@onready var _image_prompt: TextureRect = $Prompt
@onready var _timer: Timer = $Timer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if action == "":
		push_error("No action set for tutorial prompt!")
		self.queue_free()
	_image_prompt.texture.path = action
	if delay == 0.0:
		delay = randf_range(1.99, 2.3)
	_timer.wait_time = delay
	if not _show_tutorials:
		self.queue_free()
	set_process(false)


func _process(_delta: float) -> void:
	_animate_prompt()
	if Input.is_action_just_pressed(action):
		self.queue_free()


func _on_tutorial_visible() -> void:
	set_process(true)
	_timer.start(0.1)
	_animate_prompt()


func _on_tutorial_not_visible() -> void:
	set_process(false)


func _animate_prompt() -> void:
	await _timer.timeout
	Animate.pulse(_image_prompt, 2, delay)
	_timer.start(delay)
