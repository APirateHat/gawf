extends Node2D

signal set_ball_position(ball_start_pos:Vector2)
signal set_goal_position(goal_start_pos:Vector2)

@export var tilemap : TileMapLayer
@export var par : int
var ball_start_pos : Vector2

func _ready() -> void:
	ball_start_pos = get_start_tile_position()
	set_ball_position.emit(get_start_tile_position())
	set_goal_position.emit(get_goal_tile_position())

func get_start_tile_position() -> Vector2:
	var pos : Vector2
	for cell in tilemap.get_used_cells():
		var data = tilemap.get_cell_tile_data(cell)
		var custom_data = data.get_custom_data("type")
		if custom_data == "start":
			pos = tilemap.map_to_local(cell)
	return pos

func get_goal_tile_position() -> Vector2:
	var pos : Vector2
	for cell in tilemap.get_used_cells():
		var data = tilemap.get_cell_tile_data(cell)
		var custom_data = data.get_custom_data("type")
		if custom_data == "goal":
			pos = tilemap.map_to_local(cell)
	return pos
