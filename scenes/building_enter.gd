extends Area2D

@export_file("*.tscn") var target_scene: String
@export var target_spawn: String
@export var required_transmission: bool

var player_nearby = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_nearby = true
		print(player_nearby)

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_nearby = false
		print(player_nearby)

func _unhandled_input(event: InputEvent) -> void:
	if player_nearby:
		if Input.is_action_just_pressed("interact"):
			GameState.target_spawn = target_spawn
			print(GameState.target_spawn)
			get_tree().change_scene_to_file("res://scenes/building_corridor.tscn")
