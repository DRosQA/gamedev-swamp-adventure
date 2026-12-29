class_name Player extends Node

signal player_croaked

enum Animations {
	IDLE,
	WALK,
	JUMP,
	JUMP_END,
	CROAK,
}

const _max_camera_offset_y: int = 50
const _camera_movement_speed: float = 2
const _jump_sounds: Array[String] = [
	"uid://dpmdlcjcilgpk",
	"uid://cr5oxnj5bc54g",
	"uid://8qrceivqwt6k",
	"uid://dg1f68x3s686e",
	"uid://d34p72uft1wh4",
	]
const croak_sfx_uid: String = "uid://8lq58mwfijsw"
const death_sfx_uid: String = "uid://jsdr6cdgcw3u"

@export_category("Components")
@export var JUMP_COMPONENT: JumpComponent
@export var GRAVITY_COMPONENT: GravityComponent
@export var MOVEMENT_COMPONENT: MovementComponent
@export var INPUT_COMPONENT: InputComponent
@export var ANIMATION_COMPONENT: AnimationComponent
@export var CHARACTER_BODY: CharacterBody2D
@export var SPRITE: AnimatedSprite2D

var _can_move: bool = false
var _is_airborne: bool = false
var _should_reverb: bool = false
var _target_camera_offset: int = 0
var _sprint_toggle: bool = false
var _is_sprinting: bool = false

@onready var CAMERA: Camera2D = %Camera2D


func _ready() -> void:
	GRAVITY_COMPONENT.set_jump_gravity(
		JUMP_COMPONENT.JUMP_MAX_HEIGHT,
		JUMP_COMPONENT.jump_time_to_apex,
	)
	GRAVITY_COMPONENT.set_fall_gravity(
		JUMP_COMPONENT.JUMP_MAX_HEIGHT,
		JUMP_COMPONENT.jump_time_to_desc,
	)
	_connect_component_signals()
	add_to_group("players")
	_can_move = true


func _process(_delta: float) -> void:
	if _can_move:
		if _sprint_toggle and INPUT_COMPONENT.get_sprint_input(_sprint_toggle):
			print("sprint toggled")
			_is_sprinting = not _is_sprinting
			print(_is_sprinting)
		_handle_croaking(INPUT_COMPONENT.get_interaction_input())
		ANIMATION_COMPONENT.handle_animations(
			CHARACTER_BODY.velocity,
			INPUT_COMPONENT.get_jump_input())
	_handle_looking_down(INPUT_COMPONENT.get_down_input_hold())
	_handle_camera_offset(_target_camera_offset)


func _physics_process(delta: float) -> void:
	_is_airborne = _check_if_airborne()
	JUMP_COMPONENT.handle_landing(_is_airborne)
	GRAVITY_COMPONENT.handle_gravity(CHARACTER_BODY, delta)
	if _can_move:
		MOVEMENT_COMPONENT.handle_movement(
		CHARACTER_BODY,
		INPUT_COMPONENT.input_horizontal_direction,
		_is_airborne,
		_is_sprinting or INPUT_COMPONENT.get_sprint_input(_sprint_toggle)
		)
		JUMP_COMPONENT.handle_jump(CHARACTER_BODY, _is_airborne, INPUT_COMPONENT.get_jump_input())
		CHARACTER_BODY.move_and_slide()


func set_camera_limits(limits_array: Array[int]) -> void:
	CAMERA.set_limit(SIDE_LEFT, limits_array[0])
	CAMERA.set_limit(SIDE_TOP, limits_array[1])
	CAMERA.set_limit(SIDE_RIGHT, limits_array[2])
	CAMERA.set_limit(SIDE_BOTTOM, limits_array[3])


func _connect_component_signals()-> void:
	JUMP_COMPONENT.has_jumped.connect(_on_player_jumped)
	JUMP_COMPONENT.landed.connect(_on_player_landed)


func _on_player_landed() -> void:
	ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.JUMP_END)


func _on_player_jumped() -> void:
	ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.JUMP)
	AudioManager.play_sound(_jump_sounds.pick_random())


func _check_if_airborne() -> bool:
	return not CHARACTER_BODY.is_on_floor() or CHARACTER_BODY.velocity.y < 0


func _handle_croaking(want_to_croak: bool) -> void:
	if _is_airborne or CAMERA.offset.y != 0:
		return
	if want_to_croak and _can_move:
		_can_move = false
		CHARACTER_BODY.velocity.x = 0.0
		AudioManager.play_sound(croak_sfx_uid)
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.CROAK)
		await SPRITE.animation_finished
		player_croaked.emit()
		_can_move = true


func _handle_looking_down(is_looking_down: bool) -> void:
	if _is_airborne:
		return
	if not is_looking_down and CAMERA.offset.y != 0:
		_target_camera_offset = 0
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.IDLE, true)
		_can_move = true
	if is_looking_down:
		_can_move = false
		_target_camera_offset = _max_camera_offset_y
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.LOOK_DOWN)


func _handle_camera_offset(target_offset: int) -> void:
	CAMERA.offset.y = move_toward(CAMERA.offset.y, target_offset, _camera_movement_speed)
