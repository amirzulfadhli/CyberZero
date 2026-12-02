extends CanvasLayer

@onready var player = $"../Player"

func _ready() -> void:
	hide()

func open_menu() -> void:
	player.can_move = false
	show()

func _on_purchase_button_pressed() -> void:
	print("Pressed!!")

func _on_disconnect_button_pressed() -> void:
	player.can_move = true
	hide()

func _on_inpect_button_pressed() -> void:
	print("inspcet")
