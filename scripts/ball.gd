extends CharacterBody2D

enum club {PUTTER, IRON, DRIVER}
@export var current_club : club

var acceleration = 5

var ball_hit = false

func _process(delta: float) -> void:
	hit_ball()
	if acceleration > 0:
		acceleration -= 5 * delta
	else:
		acceleration = 0
	print(acceleration)
	velocity.y += 500
	#velocity = get_wall_normal()
	move_and_slide()

func hit_ball():
	match current_club:
		club.PUTTER:
			putter_shot()
		club.IRON:
			iron_shot()
		club.DRIVER:
			pass

func putter_shot():
	velocity.x = 25 * pow(acceleration, 2)

func iron_shot():
	velocity.x = 100 * pow(acceleration, 2)
	velocity.y = -50 * pow(acceleration, 2)
