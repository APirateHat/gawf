extends RigidBody2D

enum club {PUTTER, IRON, WEDGE, DRIVER}
@export var current_club : club

#var direction = -1
var direction : Vector2
var strength = 500
var surface_strengths = {
	"sand": 300,
	"grass": 500
}

var has_been_hit = false

var reset = false

var tilemap : TileMapLayer
var current_tile : String

var audio_manager = AudioManager.new()

func _ready() -> void:
	#tilemap = call_deferred("get_parent").current_level.tilemap
	GameManager.direction_wheel_vector.connect(apply_direction)
	GameManager.set_power.connect(hit_ball)
#	hit_ball()
	add_child(audio_manager)

func _physics_process(delta: float) -> void:
	if GameManager.current_state == GameManager.state.WAIT and has_been_hit:
		var magnitude = self.linear_velocity.length()
		#print(magnitude)
		if magnitude < 5:
			GameManager.current_state = GameManager.state.DIR
			has_been_hit = false


func _process(delta: float) -> void:
	var coord = tilemap.local_to_map(self.position + Vector2(0, 32))
	var data = tilemap.get_cell_tile_data(coord)
	var magnitude = self.linear_velocity.length()
	if data != null:
		current_tile = data.get_custom_data("type")
		#print(data.get_custom_data("type"))
		if data.get_custom_data("type") == "sand":
			self.angular_damp = 100
			strength = surface_strengths["sand"]
		else:
			self.angular_damp = 25
			strength = surface_strengths["grass"]
#func hit_ball():
	#match current_club:
		#club.PUTTER:
			#putter_shot()
		#club.IRON:
			#iron_shot()
		#club.WEDGE:
			#wedge_shot()
		#club.DRIVER:
			#driver_shot()
#
#func putter_shot():
	#apply_impulse(Vector2(250 * direction, 0))
#
#func iron_shot():
	#apply_impulse(Vector2(500 * direction, 1000))
#
#func wedge_shot():
	#apply_impulse(Vector2(100 * direction, 600))
#
#func driver_shot():
	#apply_impulse(Vector2(1200 * direction, 1000))


#func on_gameplay_ui_shoot(index) -> void:
	#current_club = index
	#hit_ball()

func apply_direction(dir: Vector2):
	direction = dir
	print(dir)

func hit_ball(power:float):
	audio_manager.play_audio_2d(load("res://audio/sfx/ball_hit.ogg"), self.position, 0.0, false, 1 + power * 5)
	print("Hitting ball with power of ", power, " and ", direction)
	apply_impulse(direction * power * strength)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	has_been_hit = true


func _on_body_entered(body: Node) -> void:
	pass # Replace with function body.
	var body_tilemap : TileMapLayer
	body_tilemap = body
	##var rid = tilemap.get_cell_tile_data(tilemap.local_to_map(self.position))
	##print(get_parent().tilemap.local_to_map(self.position))
	##tilemap.set_cell(tilemap.local_to_map(self.position + Vector2(0, 32)), 3, Vector2i(2, 0))
	var coord = body_tilemap.local_to_map(self.position + Vector2(0, 32))
	var data = body_tilemap.get_cell_tile_data(coord)
	if data != null:
		#if abs(self.linear_velocity.y) > 0.5:
		var clamped_volume = clampf(abs(self.linear_velocity.y) / 100, 0, 1)
		audio_manager.play_audio_2d(load("res://audio/sfx/ball_land.ogg"), self.position, linear_to_db(clamped_volume))
		if data.get_custom_data("type") == "sand":
			##self.linear_velocity = Vector2.ZERO
			#self.angular_damp = 100
			$CPUParticles2D.emitting = true
		#else:
			#self.angular_damp = 0
