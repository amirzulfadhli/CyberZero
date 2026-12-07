extends CanvasLayer

@onready var player = get_tree().get_first_node_in_group("player")
@onready var main_panel: PanelContainer = $MainPanel 
@onready var inspection_panel: PanelContainer = $InspectionPanel
@onready var maintenance_panel: PanelContainer = $MaintenancePanel
@onready var device_log_panel : PanelContainer = $DeviceLogPanel
@onready var terminal_output: RichTextLabel = $MaintenancePanel/MarginContainer/VBoxContainer/TerminalOutput 
@onready var access_code_input: LineEdit = $MaintenancePanel/MarginContainer/VBoxContainer/AccessCodeInput
@onready var attemps_label: Label = $MaintenancePanel/MarginContainer/VBoxContainer/AttempsLabel
@onready var authenticate_button: Button= $MaintenancePanel/MarginContainer/VBoxContainer/AutenthicationButton
@onready var access_level: Label = $MainPanel/MarginContainer/VBoxContainer/DeviceInfoGrid/AccessValue
@onready var terminal_status = $MaintenancePanel/MarginContainer/VBoxContainer/Status
@onready var device_log_output : RichTextLabel = $DeviceLogPanel/MarginContainer/VBoxContainer/DeviceLogOutput

var failed_attempts: int = 0
var is_authenticated: bool = false

var device_log: Array = [
	{
		"time": "08:00:12",
		"level": "INFO",
		"message": "Device startup completed."
	},
	{
		"time": "08:14:32",
		"level": "INFO",
		"message": "Inventory synchronised."
	},
	{
		"time": "09:21:07",
		"level": "WARN",
		"message": "Maintenance credential rotation incomplete."
	},
	{
		"time": "09:21:08",
		"level": "DEBUG",
		"message": "Recovery fragment A: 73"
	},
	{
		"time": "10:32:17",
		"level": "INFO",
		"message": "Temperature within operating range."
	},
	{
		"time": "11:42:16",
		"level": "INFO",
		"message": "Payment service operational."
	},
	{
		"time": "14:05:32",
		"level": "ERROR",
		"message": "Inventory sensor timeout."
	}
]

const ACCESS_CODE: String = "733887"
const MAX_ATTEMPTS: int = 3

func _ready() -> void:
	terminal_log("[color=#4ADE80][+] Terminal initialized[/color]")
	update_attemps()
	display_device_logs()
	hide()
	print(player != null)

func open_menu() -> void:
	player.can_move = false
	main_panel.show()
	inspection_panel.hide()
	maintenance_panel.hide()
	device_log_panel.hide()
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

func _on_maintenance_button_pressed() -> void:
	if !GameState.ghost_message_read:
		print("not yet")
		return
	main_panel.hide()
	maintenance_panel.show()

func terminal_log(message: String) -> void:
	terminal_output.append_text("\n" + message)

func update_attemps() -> void:
	var remaining = MAX_ATTEMPTS - failed_attempts
	attemps_label.text = "Attempts remaining: %d/%d" % [remaining, MAX_ATTEMPTS]
	
	if failed_attempts >= MAX_ATTEMPTS:
		authenticate_button.disabled = true
		access_code_input.editable = false
		terminal_log("[color=#F87171][-] Terminal locked[/color]")

func _on_autenthication_button_pressed() -> void:
	if failed_attempts >= MAX_ATTEMPTS:
		terminal_log("[color=#F87171][-] Terminal locked[/color]")
		return
	
	var entered_code: String = access_code_input.text
	
	if entered_code == ACCESS_CODE:
		terminal_status.text = "[color=#4ADE80][+] Connection established\n[+] Maintenance service detected\n[+] Authentication successful[/color]"
		terminal_log("[color=#4ADE80][+] Access granted[/color]")
		is_authenticated = true
		access_level.text = "Maintenance"
		access_level.modulate = Color("#4ADE80")
		authenticate_button.disabled = true
		access_code_input.editable = false
		reveal_transmission()
	else:
		terminal_log("[color=#F87171][-] Access denied[/color]")
		failed_attempts += 1
		update_attemps()
		print(failed_attempts)

func _on_maintenance_return_button_pressed() -> void:
	main_panel.show()
	maintenance_panel.hide()

func display_device_logs() -> void:
	device_log_output.clear()
	
	for log in device_log:
		var color = get_log_color(log["level"])
		var message = "%s [%s] %s" % [
			log["time"],
			log["level"],
			log["message"]
		]
		device_log_output.append_text("[color=%s]%s[/color]\n"  %[color, message])

func reveal_transmission() -> void:
	if !GameState.transmission_discovered:
		terminal_log("Hidden transmission detected")
		terminal_log("Relay ID: RLY-07")
		terminal_log("Location: Sector 09 Service Alley")
		GameState.transmission_discovered = true
		GameState.set_objective("Locate Relay 07 in Sector 09")

func _on_view_log_button_pressed() -> void:
	main_panel.hide()
	maintenance_panel.hide()
	device_log_panel.show()

func get_log_color(level:String) -> String:
	match level:
		"INFO":
			return "#94A3B8"
		"WARN":
			return "#FBBF24"
		"ERROR":
			return "#F87171"
		"DEBUG":
			return "#2DD4BF"
		_:
			return "#FFFFFF"

func _on_log_return_pressed() -> void:
	device_log_panel.hide()
	main_panel.show()
