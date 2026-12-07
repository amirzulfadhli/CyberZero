extends CanvasLayer

@onready var player = get_tree().get_first_node_in_group("player")
@onready var main_panel: PanelContainer = $MainPanel
@onready var message_panel: PanelContainer = $MessagePanel
@onready var messages: ItemList = $MessagePanel/MarginContainer/VBoxContainer/MessageList
@onready var reader_panel: PanelContainer = $MessageReaderPanel
@onready var sender: Label = $MessageReaderPanel/MarginContainer/VBoxContainer/SenderLabel
@onready var topic: Label = $MessageReaderPanel/MarginContainer/VBoxContainer/TopicLabel
@onready var message: RichTextLabel = $MessageReaderPanel/MarginContainer/VBoxContainer/MessageBody

var message_list: Array = [
	{
		"sender" : "anonymous",
		"topic" : "emergency",
		"body" : "If you can read this, they haven't erased me yet. Find the machine that never sleeps. — ECHO",
		"is_read" : false
	}
]

func _ready() -> void:
	load_messages()
	hide()

func open_menu() -> void:
	player.can_move = false
	main_panel.show()
	message_panel.hide()
	reader_panel.hide()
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
	main_panel.hide()
