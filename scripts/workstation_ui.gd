extends CanvasLayer

@onready var player = get_tree().get_first_node_in_group("player")
@onready var main_panel: PanelContainer = $MainPanel
@onready var message_panel: PanelContainer = $MessagePanel
@onready var messages: ItemList = $MessagePanel/MarginContainer/VBoxContainer/MessageList
@onready var reader_panel: PanelContainer = $MessageReaderPanel
@onready var sender: Label = $MessageReaderPanel/MarginContainer/VBoxContainer/SenderLabel
@onready var topic: Label = $MessageReaderPanel/MarginContainer/VBoxContainer/TopicLabel
@onready var message: RichTextLabel = $MessageReaderPanel/MarginContainer/VBoxContainer/MessageBody
@onready var terminal_panel: PanelContainer = $TerminalPanel
@onready var teriminal_output: RichTextLabel = $TerminalPanel/MarginContainer/VBoxContainer/TerminalOutput
@onready var command_input: LineEdit = $TerminalPanel/MarginContainer/VBoxContainer/CommandContainer/CommandInput
@onready var command_prompt: Label = $TerminalPanel/MarginContainer/VBoxContainer/CommandContainer/CommandPrompt
@onready var file_manager_panel: PanelContainer = $FileManagerPanel
@onready var storage_selector: OptionButton = $FileManagerPanel/MarginContainer/VBoxContainer/StorageSelector
@onready var file_list: ItemList = $FileManagerPanel/MarginContainer/VBoxContainer/ContentContainer/FilerBrowser/FileList
@onready var file_name: Label = $FileManagerPanel/MarginContainer/VBoxContainer/ContentContainer/FilePreview/FileName
@onready var file_content: RichTextLabel = $FileManagerPanel/MarginContainer/VBoxContainer/ContentContainer/FilePreview/FileContent
@onready var file_info: Label = $FileManagerPanel/MarginContainer/VBoxContainer/ContentContainer/FilePreview/FileInfo
@onready var hidden_files: CheckBox = $FileManagerPanel/MarginContainer/VBoxContainer/ContentContainer/FilerBrowser/ShowHiddenFiles
@onready var network_monitor_panel: PanelContainer = $NetworkMonitorPanel
@onready var device_list: ItemList = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/VBoxContainer/DeviceList
@onready var device_name: Label = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/DeviceDetails/DeviceName
@onready var device_info: RichTextLabel = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/DeviceDetails/DeviceInfo
@onready var network_status: Label = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/VBoxContainer/NetworkStatus
@onready var network_map: GraphEdit = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/NetworkMap
@onready var workstation_node: GraphNode = $NetworkMonitorPanel/MarginContainer/VBoxContainer/ContentContainer/NetworkMap/WorkstationNode

var message_list: Array = [
	{
		"sender" : "anonymous",
		"topic" : "emergency",
		"body" : "If you can read this, they haven't erased me yet. Find the machine that never sleeps. — ECHO",
		"is_read" : false
	}
]

var virtual_files: Dictionary = {
	"readme.txt" : "lsit",
	"system.log" : "[02:13] Network initialized.\n[02:17] Unknown device detected.\n[02:18] Incoming encrypted transmission.\n[02:19] Device identity lookup failed.\n[02:20] Connection terminated.\n[WARNING] Check router access logs.",
	"personal.txt" : "what",
	".session_cache" : ".",
	".deleted_records" : "."
}

var network_devices: Dictionary = {
	"RTR-01" : {
		"type" : "Router",
		"online" : true,
		"locked" : false,
		"files" : {
			"access.log" : "[02:13] CAM-02 authenticated.\n[02:17] DEV-03 authenticated.\n[02:18] Device alias: ECHO_NODE\n[02:19] Transmission delivered to ZERO-WS01.\n[02:20] Remote session terminated.\n[02:21] Device record deletion requested.\n[ERROR] Deletion incomplete.",
			"config.txt" : "Device: RTR-01\nNetwork: Sector 09 Residential\nSecurity: Enabled\nRemote access: Restricted\nLast relay: RLY-07"
		}
	},
	"CAM-02" : {
		"type" : "Security camera",
		"online" : true,
		"locked" : true,
		"files" : {}
	},
	"DEV-03" : {
		"type" : "Unkwown device",
		"online" : false,
		"locked" : true,
		"files" : {}
	}
}

var selected_storage = "local"
var unlocked_storage = GameState.connected_device
var selected_device = ""

func _ready() -> void:
	load_messages()
	hide()

func open_menu() -> void:
	player.can_move = false
	main_panel.show()
	message_panel.hide()
	reader_panel.hide()
	terminal_panel.hide()
	file_manager_panel.hide()
	network_monitor_panel.hide()
	show()

func _on_return_button_pressed() -> void:
	message_panel.hide()
	main_panel.show()

func _on_message_button_pressed() -> void:
	main_panel.hide()
	message_panel.show()

func load_messages() -> void:
	messages.clear()
	
	for message in message_list:
		var text_list = "%s -- %s" % [
			message["sender"],
			message["topic"]
		]
		if not message["is_read"]:
			text_list = "[unread] " + text_list
		messages.add_item(text_list)

func display_message(index: int) -> void:
	var selected_message = message_list[index]
	
	sender.text = selected_message["sender"]
	topic.text = selected_message["topic"]
	message.text = selected_message["body"]
	
	if !GameState.ghost_message_read:
		GameState.ghost_message_read = true
	
	message_is_read(index)
	message_panel.hide()
	reader_panel.show()

func _on_message_list_item_selected(index: int) -> void:
	display_message(index)
	message_is_read(index)

func message_is_read(index: int) -> void:
	var selected_message = message_list[index]
	selected_message["is_read"] = true
	load_messages()

func _on_return_inbox_button_pressed() -> void:
	reader_panel.hide()
	message_panel.show()

func _on_disconnect_button_pressed() -> void:
	player.can_move = true
	hide()

func _on_terminal_button_pressed() -> void:
	main_panel.hide()
	terminal_panel.show()

func _on_command_input_text_submitted(new_text: String) -> void:
	teriminal_output.append_text("zero@" + get_terminal_prompt() + ":~$ " + " " + new_text + "\n\n")
	execute_command(new_text)
	command_prompt.text = ("zero@" + get_terminal_prompt() + ":~$")
	command_input.clear()

func execute_command(command: String) -> void:
	var commands = command
	var parts = commands.split(" ", false)
	
	if parts.size() == 0:
		return
		
	match parts[0]:
		"help":
			teriminal_output.append_text("ls")
			teriminal_output.append_text("ls")
			teriminal_output.append_text("ls")
			teriminal_output.append_text("ls")
			teriminal_output.append_text("ls")
			teriminal_output.append_text("\n\n")
		"ls":
			var files = get_active_files()
			var show_all = false
			
			if parts.size() > 1:
				if parts[1] == "-a":
					show_all = true
			for file in files.keys():
				if !show_all and file.begins_with("."):
					continue
					
				teriminal_output.append_text(file + "\n")
			teriminal_output.append_text("\n\n")
		"whoami":
			teriminal_output.append_text("Username: Zero" )
			teriminal_output.append_text("Role: Standard user" )
			teriminal_output.append_text("Access level: 01" )
			teriminal_output.append_text("\n\n")
		"status":
			if !GameState.connected_device:
				teriminal_output.append_text("Network: Not connected to any device")
			else:
				teriminal_output.append_text(GameState.connected_device)
			teriminal_output.append_text("\n\n")
		"cat":
			if parts.size() < 2:
				teriminal_output.append_text("Usage : cat <filename>")
				return
			
			var file = parts[1]
			var files = get_active_files()
			if files.has(file):
				teriminal_output.append_text(files[file] + "\n")
			else:
				teriminal_output.append_text("no selected file")
			teriminal_output.append_text("\n\n")
			
			if GameState.connected_device == "RTR-01" and file == "access.log" and !GameState.echo_node_discovered:
				GameState.echo_node_discovered = true
				echo_discovery_dialog()
		"scan": 
			for device_id in network_devices.keys():
				var device = network_devices[device_id]
				var status = "online" if device["online"] else "offline"
				var locked = "locked" if device["online"] else "unlock"
				
				teriminal_output.append_text(device_id + "\n")
				teriminal_output.append_text(device["type"] + "\n")
				teriminal_output.append_text(status + "\n\n")
				print(device_id)
				print(device["type"])
				print(status)
				print(locked)
			teriminal_output.append_text("\n\n")
		"intel":
			if GameState.echo_node_discovered:
				teriminal_output.append_text("=== INTELLIGENCE DATABASE ===\n")
				teriminal_output.append_text("INTEL-001 — The Silent Device\nDevice ID: DEV-03\nAlias: ECHO_NODE\nRecipient: ZERO-WS01\nEvidence: Router access.log\nStatus: Discovered")
			else:
				teriminal_output.append_text("No intelligence discovered")
		"connect":
			if parts.size() < 2:
				teriminal_output.append_text("Usage : connect <device_id>" + "\n\n")
				return
			
			var device_id = parts[1]
			var device = connect_to_device(device_id)
			
			teriminal_output.append_text(device + "\n")
			teriminal_output.append_text("\n\n")
		"disconnect":
			var disconnect_device = disconnect_from_device() 
			teriminal_output.append_text(disconnect_device + "\n")
			teriminal_output.append_text("\n\n")
		"clear":
			teriminal_output.clear()
		_:
			teriminal_output.append_text("invalid command")

func get_active_files() -> Dictionary:
	if !GameState.connected_device:
		return virtual_files
	return network_devices[GameState.connected_device]["files"]

func get_terminal_prompt() -> String:
	if GameState.connected_device == "":
		return "cyrberos"
	return GameState.connected_device

func echo_discovery_dialog() -> void:
	var dialog: Array = [
		{"entity" : "ZERO", "text" : "ECHO_NODE... so that's how the message reached me."},
		{"entity" : "ZERO", "text" : "Someone tried to erase its records. But why?"},
		{"entity" : "ZERO", "text" : "I should keep this information. It might be useful later."}
	]
	command_input.release_focus()
	command_input.editable = false
	DialogUi.start_dialog(dialog)
	
	await DialogUi.dialog_finished
	command_input.editable = true
	
	if terminal_panel.visible:
		command_input.grab_focus()

func _on_return_terminal_button_pressed() -> void:
	terminal_panel.hide()
	main_panel.show()

func _on_file_button_pressed() -> void:
	load_storage_option()
	load_files()
	selected_storage = "local"
	file_manager_panel.show()
	main_panel.hide()

func load_files(query: String = "") -> void:
	file_list.clear()
	file_name.text = "No file selected"
	file_content.text = "Select a file to preview its content"
	
	var storage_files = get_storage_files()
	
	for file in storage_files.keys():
		if not hidden_files.button_pressed and file.begins_with("."):
			continue
			
		if query.is_empty() or file.to_lower().contains(query.to_lower()):
			file_list.add_item(file)

func _on_file_list_item_selected(index: int) -> void:
	var selected_file = file_list.get_item_text(index)
	var available_file = get_storage_files()
	
	if !available_file.has(selected_file):
		return
	
	var content = available_file[selected_file]
	
	file_name.text = selected_file
	file_content.text = content
	check_file_discovery(selected_storage, selected_file)

func _on_file_search_text_changed(new_text: String) -> void:
	load_files(new_text)

func load_storage_option() -> void:
	storage_selector.clear()
	storage_selector.add_item("Local — ZERO-WS01")
	
	if GameState.connected_device:
		storage_selector.add_item(GameState.connected_device)

func _on_storage_selector_item_selected(index: int) -> void:
	if index == 0:
		selected_storage = "local"
	else:
		selected_storage = GameState.connected_device
	load_files()

func get_storage_files() ->  Dictionary:
	if selected_storage == "local":
		return virtual_files
	elif selected_storage == GameState.connected_device:
		return network_devices[GameState.connected_device]["files"]
	else:
		return {}

func check_file_discovery(storage_id: String, filename: String) -> void:
	if storage_id == "RTR-01" and filename == "access.log" and !GameState.echo_node_discovered:
		GameState.echo_node_discovered = true
		echo_discovery_dialog()

func _on_show_hidden_files_pressed() -> void:
	load_files()

func _on_manager_return_button_pressed() -> void:
	file_manager_panel.hide()
	main_panel.show()

func _on_network_button_pressed() -> void:
	network_monitor_panel.show()
	main_panel.hide()

func scan_network() -> void:
	device_list.clear()
	
	for device in network_devices.keys():
		device_list.add_item(device)
	selected_device = ""
	device_name.text = "No device is selected"
	device_info.text = "Select a device to view its information"

func _on_scan_button_pressed() -> void:
	generate_graph_node()
	scan_network()

func _on_device_list_item_selected(index: int) -> void:
	selected_device = device_list.get_item_text(index)
	
	if network_devices.has(selected_device):
		var device = network_devices[selected_device]
		device_name.text = selected_device + "\n"
		device_info.text = "Type: " + (device["type"]) + "\n"
		
		var availability = "Online" if device["online"] else "Unavailable"
		var lock = "Locked" if device["locked"] else "Unlock"
		
		device_info.text += "Status: " + availability + "\n" + "Condition: " + lock
		
		var device_id = device_list.get_item_text(index)
		display_node_info(device_id)
		
		for node in network_map.get_children():
			if node is GraphNode:
				node.selected = node.title == selected_device
				print(node.title, " : ", node.selected)

func _on_connect_button_pressed() -> void:
	var connected_device = connect_to_device(selected_device)
	network_status.text = connected_device
	update_connection_activity()

func connect_to_device(device_id: String) -> String:
	if device_id.is_empty():
		return "No device selected"
	if !network_devices.has(device_id):
		return "Device not found"
	if !network_devices[device_id]["online"]:
		return "Connection failed: Device offline"
	if network_devices[device_id]["locked"]:
		return "Access denied"
	GameState.connected_device = device_id
	return "Connection successful"

func disconnect_from_device() -> String:
	if GameState.connected_device.is_empty():
		return "No active connection"
	var connected_device = GameState.connected_device
	GameState.connected_device = "" 
	return "Disconnecting from " + connected_device

func _on_disconnect_device_button_pressed() -> void:
	var disconnect_device = disconnect_from_device()
	network_status.text = disconnect_device
	update_connection_activity()

func generate_graph_node() -> void:
	var y_ofset = 60
	
	network_map.clear_connections()
	
	for child in network_map.get_children():
		if child is GraphNode and child.name != "WorkstationNode":
			child.queue_free()
	
	for device in network_devices:
		var new_node = GraphNode.new()
		new_node.title = device
		new_node.position_offset = Vector2(340, y_ofset)
		new_node.custom_minimum_size = Vector2(160, 80)
		new_node.set_slot_enabled_left(0, true)
		
		network_map.add_child(new_node)
		network_map.connect_node(workstation_node.name, 0, new_node.name, 0)
		
		var type = Label.new()
		type.text = network_devices[device]["type"]
		new_node.add_child(type)
		
		var availability = Label.new()
		availability.text = "Available" if network_devices[device]["online"] else "Unavailable"
		availability.modulate = Color.GREEN if network_devices[device]["online"] else Color.RED
		new_node.add_child(availability)
		
		y_ofset += 140

func update_connection_activity() -> void:
	for node in network_map.get_children():
			if node is GraphNode and node != workstation_node:
				var activity = 1.0 if node.title == GameState.connected_device else 0.0
				
				network_map.set_connection_activity(workstation_node.name, 0, node.name, 0, activity)

func _on_network_map_node_selected(node: Node) -> void:
	if node is GraphNode and node != workstation_node:
		var node_id = node.title
		display_node_info(node_id)
 
func display_node_info(node_id: String) -> void:
	if not network_devices.has(node_id):
		return
	selected_device = node_id
	var device = network_devices[selected_device]
	
	device_name.text = selected_device + "\n"
	device_info.text = "Type: " + (device["type"]) + "\n"
	
	var availability = "Online" if device["online"] else "Unavailable"
	var lock = "Locked" if device["locked"] else "Unlock"
	
	device_info.text += "Status: " + availability + "\n" + "Condition: " + lock
	
	for i in range(device_list.item_count):
		if device_list.get_item_text(i) == selected_device:
			device_list.select(i)
			break

func _on_return_network_button_pressed() -> void:
	network_monitor_panel.hide()
	main_panel.show()
