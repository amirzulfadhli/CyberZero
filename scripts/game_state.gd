extends Node
signal objective_changed(new_objective: String)

var transmission_discovered = false
var target_spawn:String = ""
var required_transmission = false
var current_objective = "Check your workstation"
var ghost_message_read = false
var connected_device:String = ""
var echo_node_discovered = false

func can_leave_building() -> bool:
	return transmission_discovered

func set_objective(new_objective: String) -> void:
	current_objective = new_objective
	objective_changed.emit(current_objective)
