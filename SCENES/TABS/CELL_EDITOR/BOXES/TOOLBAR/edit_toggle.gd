extends Button

@export var icon_on: Texture2D
@export var icon_off: Texture2D

@onready var editor: CellEditor = owner


func _ready() -> void:
	toggle_mode = true
	button_pressed = false
	
	editor.boxes_display_toggled.connect(on_boxes_display_toggled)


func _toggled(toggled_on: bool) -> void:
	editor.boxes_editable = toggled_on
	
	if toggled_on:
		icon = icon_on
	else:
		icon = icon_off


func on_boxes_display_toggled(toggled_on: bool) -> void:
	if not toggled_on:
		button_pressed = false
	
	disabled = !toggled_on
