extends Node2D
	
func animate_flag():
	var flag = $Flag
	var flag_original_pos = flag.position
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(flag, "position:y", flag.position.y - 20, 0.1)
	tween.tween_property(flag, "position", flag_original_pos, 0.2)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if GameManager.current_state != GameManager.state.WIN:
		GameManager.ball_in_hole.emit()
		animate_flag()
