extends Node

enum state {DIR, POWER, WAIT, WIN}
var current_state : state

var has_selected_direction = false
var has_selected_power = false

var wind_speed = 1

var shots = 0
var course_scores : Array[int]

var audio_manager = AudioManager.new()

var current_level : Node

var main : Node

@onready var scoreboard = load("res://scenes/ui/scoretable.tscn")

signal direction_wheel_vector(direction:Vector2)
signal set_power(power:float)
signal button_pressed
signal direction_button
signal ball_in_hole
signal show_shot_information(text:String)

func _ready() -> void:
	ball_in_hole.connect(goal)
	add_child(audio_manager)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("shoot"):
		match current_state:
			state.DIR:
				direction_button.emit()
			state.POWER:
				button_pressed.emit()
				shots += 1
			#current_state += 1
			#button_pressed.emit()
	#if Input.is_action_just_pressed("ui_cancel"):
		#restart_game()

func goal():
	audio_manager.play_audio(load("res://audio/sfx/applause.ogg"), 0.0, false)
	current_state = state.WIN
	print("Shots ", shots)
	check_score()
	await get_tree().create_timer(5).timeout
	course_scores.append(shots)
	shots = 0
	if main.level_index < main.levels.size():
		Transition.fade_in(main.set_level)
	else:
		Transition.fade_in(Transition.change_scene.bind("res://scenes/ui/scoretable.tscn"))
		#var scoreboard = scoreboard.instantiate()
		#main.add_child(scoreboard)
		#scoreboard.
		#restart_game()

func check_score():
	var string : String
	if shots != 1:
		if shots == current_level.par:
			string = "Par"
			print("Par")
		elif shots == current_level.par -1:
			string = "Birdie"
			print("Birdie")
		elif shots == current_level.par -2:
			string = "Eagle"
			print("Eagle")
		elif shots == current_level.par +1:
			string = "Bogey"
			print("Bogey")
		elif shots == current_level.par +2:
			string = "Double Bogey"
			print("Double Bogey")
		elif shots == current_level.par +3:
			string = "Triple Bogey"
			print("Triple Bogey")
		elif shots > current_level.par +3:
			string = "You eventually did it..."
			print("You eventually did it")
	else:
		string = "Hole-In-One!"
		print("Hole-In-One!")
	show_shot_information.emit(string)

func restart_game():
	#main.level_index = 0
	course_scores.clear()
	shots = 0
	current_state = state.DIR
	#Transition.fade_in(main.set_level)
