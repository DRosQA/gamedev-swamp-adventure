extends Node

@export var designer_name: String
@export var level_name: String
@export var collectible: PackedScene

@onready var player_spawn: Marker2D = %PlayerSpawn


func _enter_tree() -> void:
	AudioManager.play_sound(AudioManager.level_ambiance_uid, "Ambiance")
	AudioManager.play_music(AudioManager.level_music_uid)
	_spawn_collectibles()


func get_level_bounds() -> Array[int]:
	var tilemap_rect = %Ground.get_used_rect()
	var tilemap_cell_size = %Ground.tile_set.tile_size
	return [tilemap_rect.position.x * tilemap_cell_size.x,
	tilemap_rect.position.y * tilemap_cell_size.y,
	tilemap_rect.end.x * tilemap_cell_size.x,
	tilemap_rect.end.y * tilemap_cell_size.y]
	# going clockwise, left top right bottom


func _spawn_collectibles() -> void:
	var collectible_markers = %Collectibles.get_children()
	for marker in collectible_markers:
		var item = collectible.instantiate()
		%Collectibles.add_child(item)
		item.position = marker.position
		marker.queue_free()
