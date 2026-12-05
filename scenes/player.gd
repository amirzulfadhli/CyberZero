extends CharacterBody2D

var can_move = true
const SPEED = 50.0

func _ready() -> void:
	print(DialogUi.is_dialog_active)
	if GameState.target_spawn != "":
		var spawn = get_parent().get_node_or_null(GameState.target_spawn)
		
		if spawn is Marker2D:
			global_position = spawn.global_position
			GameState.target_spawn = ""

func get_input():
	var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_direction*SPEED

func _physics_process(_delta):
	if not is_movement_enabled():
		velocity = Vector2.ZERO
		return
	else:
		get_input()
		move_and_slide()

func is_movement_enabled() -> bool:
	return can_move and not DialogUi.is_dialog_active

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_T:
			DialogUi.start_dialog([
				{
					"entity": "ZERO",
					"text": "something feel different"
				},
				{
					"entity": "ECHO",
					"text": "can you hear me"
				},
			])
