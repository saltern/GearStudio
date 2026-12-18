extends Button

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.box_editing_toggled.connect(on_box_editing_toggled)


func _toggled(toggled_on: bool) -> void:
	editor.box_drawing = toggled_on


func on_box_editing_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on
