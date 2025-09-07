extends CanvasLayer

func _ready() -> void:
	$ColorRect.position.x = -$ColorRect.size.x

func fade_in(callable:Callable = _empty_callable):
	var color_rect = $ColorRect
	color_rect.position.x = -color_rect.size.x
	var tween = get_tree().create_tween()
	tween.tween_property(color_rect, "position:x", 0, 0.5)
	tween.tween_callback(callable)
	tween.tween_callback(fade_out)
	tween.tween_callback(tween.kill)

func fade_out():
	var color_rect = $ColorRect
	var tween = get_tree().create_tween()
	tween.tween_property(color_rect, "position:x", color_rect.size.x, 0.5)

func _empty_callable():
	print_debug("No callable assigned")

func change_scene(scene:String):
	get_tree().change_scene_to_file(scene)
