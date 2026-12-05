extends CanvasLayer

@onready var objective_text: Label = $ObjectivePanel/MarginContainer/VBoxContainer/ObjectiveText

func update_objective(new_objective: String) -> void:
	objective_text.text = new_objective

func _ready() -> void:
	GameState.objective_changed.connect(update_objective)
	update_objective(GameState.current_objective)
