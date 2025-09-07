extends Control

var power_value = 0
var direction = 1
var set_power = false

var gm = GameManager
	
func _ready() -> void:
	reset_powerbar()
	GameManager.button_pressed.connect(select_power)
	GameManager.direction_button.connect(reset_powerbar)

func fill_power_bar(delta):
	if gm.current_state == gm.state.POWER:
		power_value += 1*delta * direction
		if power_value > 1:
			direction = -1
		if power_value <= 0 and direction == -1:
			print("Missed the shot!")
			#GameManager.set_power.emit(0.1)
			direction = 1
			#gm.current_state = gm.state.WAIT
		%PowerBar.material.set_shader_parameter("progress", power_value)
	if gm.current_state == gm.state.DIR:
		%PowerBar.material.set_shader_parameter("progress", 0)

func _process(delta: float) -> void:
	fill_power_bar(delta)

func reset_powerbar():
	direction = 1
	power_value = 0
	%PowerBar.material.set_shader_parameter("progress", 0)


func select_power():
	if gm.current_state == gm.state.POWER:
		GameManager.set_power.emit(power_value)
		gm.current_state = gm.state.WAIT
