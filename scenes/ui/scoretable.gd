extends Control

var test = [1, 4,8,0,6,8,1,6,8,2,4,5,6,7]
func _ready() -> void:
	var scores = GameManager.course_scores
	assign_scores(scores)
	fade_in_music()

func assign_scores(array:Array):
	var num : int
	for panel in %Scoreboard.get_children():
		for label in panel.get_children():
			if label.name != "HeaderLabel":
				num += 1
				if num - 1 < array.size():
					print(num - 1)
					array[num - 1]
					label.text = str(array[num - 1])
					print(label.name)


func _on_button_retry_pressed() -> void:
	GameManager.restart_game()
	fade_out_music()
	Transition.fade_in(Transition.change_scene.bind("res://scenes/main.tscn"))
	#queue_free()

func fade_in_music():
	var asp = $AudioStreamPlayer
	#asp.volume_db = linear_to_db(0)
	var tween = get_tree().create_tween()
	tween.tween_property(asp, "volume_db", -6.0, 0.3)

func fade_out_music():
	var asp = $AudioStreamPlayer
	#asp.volume_db = linear_to_db(0)
	var tween = get_tree().create_tween()
	tween.tween_property(asp, "volume_db", -80, 0.5)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("shoot"):
		$CenterContainer/MarginContainer/ButtonRetry.grab_focus()
