extends Control

@onready var editor: CellEditor = owner


func _ready() -> void:
	hide()
	editor.box_drawing_toggled.connect(on_box_drawing_toggled)


func on_box_drawing_toggled(toggled_on: bool) -> void:
	visible = toggled_on
