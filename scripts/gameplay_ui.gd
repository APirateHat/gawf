extends Control

var club_types = ["Putter", "Iron", "Wedge", "Driver"]
var club_index = 0

@export var wind_icons : Array[TextureRect]

signal shoot(club_index)
signal send_direction(direction:int)
signal ball_direction(direction:Vector2)


func _ready() -> void:
	display_club()
	for button in %DirectionButtonContainer.get_children():
		button.pressed.connect(_on_direction_pressed.bind(button))

func _on_button_shoot_pressed() -> void:
	shoot.emit(club_index)


func _on_button_next_pressed() -> void:
	if club_index < club_types.size() - 1:
		club_index += 1
	else:
		club_index = 0
	
	display_club()

func display_club() -> void:
	%Label.text = club_types[club_index]


func _on_direction_pressed(button:Button) -> void:
	print(button.name)
	if button.name == "Left":
		send_direction.emit(-1)
	if button.name == "Right":
		send_direction.emit(1)

func set_wind_ui():
	for wind in wind_icons:
		wind.hide()
	for i in GameManager.wind_speed:
		wind_icons[i].show()
		
