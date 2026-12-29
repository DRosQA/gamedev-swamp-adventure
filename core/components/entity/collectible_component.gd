class_name Collectible extends Node2D

const _01 = preload("uid://cla0u5aklddff")
const _02 = preload("uid://mon4lpltunh3")
const _03 = preload("uid://cgvbfs7kc7rra")
const _04 = preload("uid://bhubtuvyjlqiu")
const _05 = preload("uid://dc8b3y5mllrc4")
const _06 = preload("uid://f8y62s1y0fdb")
const _07 = preload("uid://dr1imkuj0865a")
const _08 = preload("uid://bi71tktj6kjmc")
const _09 = preload("uid://wugmlynr75v0")
const _10 = preload("uid://bkur823a5w51k")
const _11 = preload("uid://dx8ocuh0joo6h")
const _12 = preload("uid://cvr4e87fresaw")
const _13 = preload("uid://cn10abexnvarr")

var sprites: Array[Texture2D] = [
	_01,
	_02,
	_03,
	_04,
	_05,
	_06,
	_07,
	_08,
	_09,
	_10,
	_11,
	_12,
	_13,
]

@onready var _timer: Timer = $Timer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%Sprite2D.texture = sprites.pick_random()


func _process(_delta: float) -> void:
	_wiggle_collectible()


func _wiggle_collectible() -> void:
	await _timer.timeout
	## Animate plugin can only animate Controls, so I put the sprite into a Control node
	Animate.wiggle(%Control, randi_range(1, 2))
	_timer.start(randf_range(2.0, 5.0))


func _on_area_2d_body_entered(body: Node) -> void:
	if (body.is_in_group("players")
			or body.get_parent().is_in_group("players")
			or body.get_parent() is Player):
		EventsBus.item_collected.emit()
		self.queue_free()


func _on_collectible_visible() -> void:
	set_process(true)
	_timer.start(randf_range(0.1, 0.5))
	_wiggle_collectible()


func _on_collectible_invisible() -> void:
	set_process(false)
