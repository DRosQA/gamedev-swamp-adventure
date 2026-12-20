class_name Player extends Node

enum Animations {
	IDLE,
	WALK,
	JUMP,
	JUMP_END,
	CROAK,
}

const _max_camera_offset_y: float = 50
const _camera_movement_speed: float = 2

@export_category("Components")
@export var JUMP_COMPONENT: JumpComponent
@export var GRAVITY_COMPONENT: GravityComponent
@export var MOVEMENT_COMPONENT: MovementComponent
@export var INPUT_COMPONENT: InputComponent
@export var ANIMATION_COMPONENT: AnimationComponent
@export var CHARACTER_BODY: CharacterBody2D
@export var SPRITE: AnimatedSprite2D

var jump_sfx_uid: String = "uid://dkbb1j7xiso5h"
var croak_sfx_uid: String = "uid://dhgywv4kdhkpd"
var death_sfx_uid: String = "uid://jsdr6cdgcw3u"
var _can_move: bool = false
var _is_airborne: bool = false
var _should_reverb: bool = false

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
	_handle_croaking(INPUT_COMPONENT.get_interaction_input())
	_handle_looking_down(
		INPUT_COMPONENT.get_down_input_hold(),
		INPUT_COMPONENT.get_down_input_release(),
	)
	ANIMATION_COMPONENT.handle_animations(
		CHARACTER_BODY.velocity,
		INPUT_COMPONENT.get_jump_input())


func _physics_process(delta: float) -> void:
	_is_airborne = _check_if_airborne()
	JUMP_COMPONENT.handle_landing(_is_airborne)
	GRAVITY_COMPONENT.handle_gravity(CHARACTER_BODY, delta)
	MOVEMENT_COMPONENT.handle_movement(
		CHARACTER_BODY,
		_can_move,
		INPUT_COMPONENT.input_horizontal_direction,
		_is_airborne,
		INPUT_COMPONENT.get_sprint_input()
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
	AudioManager.play_sound(jump_sfx_uid)


func _check_if_airborne() -> bool:
	return not CHARACTER_BODY.is_on_floor() or CHARACTER_BODY.velocity.y < 0


func _handle_croaking(want_to_croak: bool) -> void:
	if want_to_croak and not _is_airborne:
		_can_move = false
		CHARACTER_BODY.velocity.x = 0.0
		AudioManager.play_sound(croak_sfx_uid)
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.CROAK)
		await SPRITE.animation_finished
		_can_move = true


func _handle_looking_down(is_looking_down: bool, straighten_up: bool) -> void:
	if is_looking_down and not _is_airborne:
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.LOOK_DOWN)
	if straighten_up:
		ANIMATION_COMPONENT.animate_sprite(ANIMATION_COMPONENT.Animations.IDLE, true)
	_handle_camera_movement(is_looking_down)


func _handle_camera_movement(looking_down: bool) -> void:
	if looking_down and not _is_airborne:
		CAMERA.offset.y = move_toward(CAMERA.offset.y, _max_camera_offset_y, _camera_movement_speed)
		return
	CAMERA.offset.y = move_toward(CAMERA.offset.y, 0, _camera_movement_speed)
