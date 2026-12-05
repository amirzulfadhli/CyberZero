extends CanvasLayer
signal dialog_finished

@onready var dialog_panel: PanelContainer = $DialogPanel
@onready var entity_name: Label = $DialogPanel/MarginContainer/VBoxContainer/EntityName
@onready var dialog_text: RichTextLabel = $DialogPanel/MarginContainer/VBoxContainer/DialogText
@onready var characters_per_second = 20.0

var is_dialog_active = false
var current_index = 0
var text_tween: Tween
var dialog_lines: Array = [
	{
		"entity": "ZERO",
		"text": "another quite night"
	},
	{
		"entity": "SYSTEM",
		"text": "unknown transmission detected"
	},
	{
		"entity": "ZERO",
		"text": "if you can read this, they havent erased me yet"
	},
	{
		"entity": "ECHO",
		"text": "who are you"
	},
	{
		"entity": "SYSTEM",
		"text": "find the machine that never sleeps"
	},
]

func _ready() -> void:
	start_dialog([])
	hide()
	dialog_finished.connect(test_dialog_finished)

func display_dialog() -> void:
	if text_tween and text_tween.is_running():
		text_tween.kill()
	
	var line = dialog_lines[current_index]
	
	entity_name.text = line["entity"]
	dialog_text.text = line["text"]
	dialog_text.visible_characters = 0
	
	var character = dialog_text.get_total_character_count()
	var duration = character/characters_per_second
	
	text_tween = create_tween()
	text_tween.tween_property(dialog_text,
		"visible_characters",
		dialog_text.get_total_character_count(),
		duration
		)

func start_dialog(lines: Array) -> void:
	if lines.is_empty():
		return
	dialog_lines = lines
	current_index = 0
	is_dialog_active = true
	show()
	display_dialog()

func next_dialog() -> void:
	if current_index < dialog_lines.size() -1:
		if	is_dialog_active:
			current_index += 1
			display_dialog()
	else:
		is_dialog_active = false
		dialog_panel.hide()
		dialog_finished.emit()

func test_dialog_finished() -> void:
	print("complete")

func _input(event: InputEvent) -> void:
	if is_dialog_active and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if text_tween and text_tween.is_running():
			text_tween.kill()
			dialog_text.visible_characters = -1
			return
		next_dialog()
