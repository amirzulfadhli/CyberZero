extends CharacterBody2D

var can_move = true
const SPEED = 50.0

func get_input():
	var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_direction*SPEED

func _physics_process(_delta):
	if can_move:
		get_input()
		move_and_slide()
	else:
		velocity = Vector2.ZERO
