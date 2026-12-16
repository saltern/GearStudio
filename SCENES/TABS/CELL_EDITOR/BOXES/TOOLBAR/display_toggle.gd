extends Button

@export var icon_on: Texture2D
@export var icon_off: Texture2D

@onready var editor: CellEditor = owner


func _toggled(toggled_on: bool) -> void:
	editor.boxes_display = toggled_on
	
	if toggled_on:
		icon = icon_on
	else:
		icon = icon_off
