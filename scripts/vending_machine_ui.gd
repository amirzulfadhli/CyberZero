extends CanvasLayer

@onready var player = $"../Player"
@onready var main_panel: PanelContainer = $MainPanel 
@onready var inspection_panel: PanelContainer = $InspectionPanel

func _ready() -> void:
	hide()

func open_menu() -> void:
	player.can_move = false
	main_panel.show()
	inspection_panel.hide()
	show()

func _on_purchase_button_pressed() -> void:
	print("Pressed!!")

func _on_disconnect_button_pressed() -> void:
	player.can_move = true
	hide()

func _on_inpect_button_pressed() -> void:
	main_panel.hide()
	inspection_panel.show()
	print("inspcet")

func _on_return_button_pressed() -> void:
	main_panel.show()
	inspection_panel.hide()
