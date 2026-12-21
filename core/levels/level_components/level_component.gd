extends Node

const level_music_uid: String = "uid://b3jk32t1a73nj"
const level_ambiance_uid: String = "uid://8xfvvdn27dp5"

@export var designer_name: String
@export var level_name: String
@export var collectible: PackedScene

var _player: Node
var _collectible_markers: Array[Node]


func _enter_tree() -> void:
	AudioManager.play_ambiance(level_ambiance_uid)
	AudioManager.play_music(level_music_uid)
	_collectible_markers = %Markers.get_children()
	_add_vis_check_for_collectibles()


func add_player(player: Node) -> void:
	_player = player
	add_child(_player)
	_player.position = %PlayerSpawn.position
	_player.set_camera_limits(_get_level_bounds())


func _on_collectible_spawn_visible(marker: Node2D) -> void:
	var item = collectible.instantiate()
	%Collectibles.add_child(item)
	item.position = marker.position
	marker.queue_free()


func _add_vis_check_for_collectibles() -> void:
	for marker in _collectible_markers:
		var vis_check = VisibleOnScreenNotifier2D.new()
		marker.add_child(vis_check)
		vis_check.screen_entered.connect(_on_collectible_spawn_visible.bind(marker))


func _get_level_bounds() -> Array[int]:
	var tilemap_rect = %Ground.get_used_rect()
	var tilemap_cell_size = %Ground.tile_set.tile_size
	return [tilemap_rect.position.x * tilemap_cell_size.x,
	tilemap_rect.position.y * tilemap_cell_size.y,
	tilemap_rect.end.x * tilemap_cell_size.x,
	tilemap_rect.end.y * tilemap_cell_size.y]
	# going clockwise, left top right bottom
