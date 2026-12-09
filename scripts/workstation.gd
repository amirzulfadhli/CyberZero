extends Area2D

var player_nearby = false
@onready var interaction_prompt: Label = $InteractionPrompt
@onready var workstation_ui: CanvasLayer = $"../WorkstationUI"

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		interaction_prompt.show()
		player_nearby = true
		print(player_nearby)

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		interaction_prompt.hide()
		player_nearby = false
		print(player_nearby)

func _process(_delta: float) -> void:
	if player_nearby:
		if workstation_ui.visible:
			return
		if Input.is_action_just_pressed("interact"):
			interaction_prompt.hide()
			workstation_ui.open_menu()

func _ready() -> void:
	interaction_prompt.hide()
