class_name AnimationComponent extends Node2D

enum Animations {
	IDLE,
	WALK,
	RUN,
	JUMP,
	JUMP_END,
	CROAK,
	LOOK_DOWN,
}

@export var sprite: AnimatedSprite2D
# @export var silhouette_shaderUID = "uid://caibwgdf8urke"
#
#var silhouette: AnimatedSprite2D
#var apply_silhouette: bool = false
#
# @onready var silhouette_shader: Shader = load(silhouette_shaderUID)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#if not silhouette_shaderUID.is_empty():
		#silhouette = sprite.duplicate()
		#silhouette.name = "SilhouetteSprite"
		#silhouette.z_index = 5
		#sprite.add_child(silhouette)
		## silhouette.material = ShaderMaterial.new()
		## silhouette.material.shader = silhouette_shader
		#apply_silhouette = true
	sprite.animation = Animations.keys()[Animations.LOOK_DOWN]


func _get_animation(velocity: Vector2, has_jumped: bool) -> Animations:
	if has_jumped:
		sprite.frame = 0
		return Animations.JUMP
	if abs(velocity.y) == 0 and abs(velocity.x) > 100:
		return Animations.RUN
	if abs(velocity.y) == 0 and velocity.x != 0.0:
		return Animations.WALK
	return Animations.IDLE


func handle_animations(
	velocity: Vector2,
	has_jumped: bool
) -> void:
	## flip the sprite according to x velocity IF the velocity is not 0
	## at 0, leave flip as it is, i.e. the last direction the sprite was facing
	sprite.flip_h = sprite.flip_h if velocity.x == 0 else velocity.x < 0
	var target_animation = _get_animation(velocity, has_jumped)
	animate_sprite(target_animation)


func animate_sprite(target_animation: Animations, force_idle: bool = false) -> void:
	if target_animation == Animations.IDLE and not force_idle:
		await sprite.animation_finished
	sprite.play(Animations.keys()[target_animation])
	#if apply_silhouette: silhouette.play(Animations.keys()[target_animation])
