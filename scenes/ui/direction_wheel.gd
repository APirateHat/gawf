extends Control

var direction : Vector2
var wheel_speed = 250
var wind_speeds = {
	1: 1,
	2: 1.5,
	3: 2
}

func _ready() -> void:
	GameManager.direction_button.connect(select_direction)

func _process(delta: float) -> void:
	if GameManager.current_state == GameManager.state.DIR:
		spin_arrow(delta)
	
func spin_arrow(delta):
	%Arrow.rotation_degrees += wheel_speed*(wind_speeds[GameManager.wind_speed])*delta
	if %Arrow.rotation_degrees >= 360:
		%Arrow.rotation_degrees = 0
	
	#direction = Vector2.from_angle(%Arrow.rotation)#Vector2(cos(%Arrow.rotation), sin(%Arrow.rotation))

func select_direction():
	direction = Vector2.from_angle(%Arrow.rotation + deg_to_rad(-90))
	GameManager.direction_wheel_vector.emit(direction.normalized())
	GameManager.current_state = GameManager.state.POWER
	
#func _input(event: InputEvent) -> void:
	#if Input.is_action_just_pressed("ui_accept"):
		#GameManager.current_state = GameManager.state.POWER
		#direction = Vector2.from_angle(%Arrow.rotation + deg_to_rad(-90))
		#GameManager.direction_wheel_vector.emit(direction.normalized())
		#print(direction.normalized())
