extends Node2D

#@export var noise : NoiseTexture2D
var tilemap : TileMapLayer

@export var balls : PackedScene
var ball : RigidBody2D

var tilemap_coords = {
	"start": Vector2i(3,0),
	"goal": Vector2i(0,1),
	"ground": Vector2i(1,0),
}

var assigned_tiles : Array

var start_coord : Vector2i

@export var levels : Array[PackedScene]
var current_level : Node

var level_index  = 0

func _ready() -> void:
	GameManager.main = self
	GameManager.show_shot_information.connect(display_squiggly_text)
	set_level()
	#spawn_level(1)
	#assign_ground_tiles()
	#assign_start()
	#assign_goal()
	#ball.position = tilemap.map_to_local(start_coord) + Vector2(0, -64)
	#ball.position = get_start_tile_position()
	#$Flag.position = get_goal_tile_position()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_up"):
		#restart()
		GameManager.current_state = GameManager.state.DIR
		if level_index < levels.size():
			level_index += 1
			spawn_level(level_index)

func assign_ground_tiles():
	var tiles : Array
	var ground_tiles : Array
	var count : int
	var sides = ["left", "right", "bottom"]
	var number_list : Array
	for tile in tilemap.get_used_cells():
		#print(tile)
		var data = tilemap.get_cell_tile_data(tile)
		tiles.append(tile)
		if data.get_custom_data("type") == "temp":
			ground_tiles.append(tile)
	while count < ground_tiles.size() /2:
		#count += 1
		var random_number = randi_range(0, tiles.size()-1)
		if !number_list.has(random_number):
			#count += 1
			#number_list.append(random_number)
			var random_tile = tiles[random_number]
			var data = tilemap.get_cell_tile_data(random_tile)
			if return_neighbour_cell_data(random_tile, "top") != null:
				#number_list.append(random_number)
				if return_neighbour_cell_data(random_tile, "top").get_custom_data("type") != "border" and data.get_custom_data("type") != "border":
					for side in sides:
						if return_neighbour_cell_data(random_tile, side) != null:
							if return_neighbour_cell_data(random_tile, side).get_custom_data("type") == "border" or return_neighbour_cell_data(random_tile, side).get_custom_data("type") == "ground":
								#if return_neighbour_cell_data(random_tile, side).get_custom_data("type") == "ground":
								tilemap.set_cell(random_tile, 3, tilemap_coords.ground)
								assigned_tiles.append(random_tile)
								count += 1
								number_list.append(random_number)
								#count += 1


func assign_start():
	while true:
		var random_number = randi_range(0, assigned_tiles.size()-1)
		var random_tile = assigned_tiles[random_number]
		if return_neighbour_cell_data(random_tile, "top").get_custom_data("type") != "ground":
			tilemap.set_cell(random_tile, 3, tilemap_coords.start)
			start_coord = random_tile
			break

func assign_goal():
	var sides = ["bottom", "top"]
	while true:
		var random_number = randi_range(0, assigned_tiles.size()-1)
		var random_tile = assigned_tiles[random_number]
		var data = tilemap.get_cell_tile_data(random_tile)
		if return_neighbour_cell_data(random_tile, "top").get_custom_data("type") != "ground":
			#for side in sides:
			#	print(side)
			if return_neighbour_cell(start_coord, "bottom") != random_tile:
				if data.get_custom_data("type") != "start":
					tilemap.set_cell(random_tile, 3, tilemap_coords.goal)
					break
	

func return_neighbour_cell(tile:Vector2i, side:String) -> Vector2i:
	var cell : Vector2i
	match side:
		"top":
			cell = tilemap.get_neighbor_cell(tile,TileSet.CELL_NEIGHBOR_TOP_SIDE)
		"left":
			cell = tilemap.get_neighbor_cell(tile,TileSet.CELL_NEIGHBOR_LEFT_SIDE)
		"right":
			cell = tilemap.get_neighbor_cell(tile,TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
		"bottom":
			cell = tilemap.get_neighbor_cell(tile,TileSet.CELL_NEIGHBOR_BOTTOM_SIDE)
	return cell

func return_neighbour_cell_data(tile:Vector2i, side:String) -> TileData:
	var data = tilemap.get_cell_tile_data(return_neighbour_cell(tile, side))
	return data

func spawn_ball(pos:Vector2):
	var b = balls.instantiate()
	b.position = pos + Vector2(0, -42)
	add_child(b)
	ball = b

func clear_ball():
	if ball != null:
		ball.queue_free()
	#PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D.IDENTITY.translated(start_pos))
	#ball.reset = true
	#PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	
func restart():
	pass
	clear_ball()
	spawn_ball(current_level.ball_start_pos)
	#for i in assigned_tiles:
		#tilemap.set_cell(i, 3, Vector2i(2, 0))
	#assigned_tiles.clear()
	#assign_ground_tiles()
	#assign_start()
	#assign_goal()
	#reset_ball()


func _on_gameplay_ui_shoot(club_index: Variant) -> void:
	ball.on_gameplay_ui_shoot(club_index)


func _on_gameplay_ui_send_direction(direction: int) -> void:
	ball.direction = direction


#func _level_set_ball_position(ball_start_pos: Vector2) -> void:
	#reset_ball()
	#await get_tree().process_frame
	#await get_tree().process_frame
	#ball.position = ball_start_pos
	#await get_tree().process_frame
	#ball.tilemap = current_level.tilemap

func _level_set_flag_position(flag_start_pos: Vector2) -> void:
	$Flag.position = flag_start_pos

func spawn_level(level_number:int) -> void:
	clear_ball()
	GameManager.wind_speed = randi_range(1, 3)
	var index = level_number - 1
	for level in $Levels.get_children():
		level.queue_free()
	var l = levels[index].instantiate()
	#l.set_ball_position.connect(_level_set_ball_position)
	l.set_goal_position.connect(_level_set_flag_position)
	$Levels.add_child(l)
	current_level = l
	GameManager.current_level = l
	%SquigglyText.hide()
	%GameplayUI.set_wind_ui()
	await get_tree().create_timer(0.1).timeout
	spawn_ball(l.ball_start_pos)
	#ball.position = l.ball_start_pos
	#await get_tree().process_frame
	ball.tilemap = l.tilemap

func set_level():
	GameManager.current_state = GameManager.state.DIR
	if level_index < levels.size():
		level_index += 1
		spawn_level(level_index)

func display_squiggly_text(text:String):
	%SquigglyText.show()
	%SquigglyText.text_to_animate = text
	%SquigglyText.play = true
