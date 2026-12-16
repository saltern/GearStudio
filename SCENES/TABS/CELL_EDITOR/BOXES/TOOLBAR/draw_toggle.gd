extends Button

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.boxes_editable_toggled.connect(on_boxes_editable_toggled)


func _toggled(toggled_on: bool) -> void:
	editor.boxes_drawing = toggled_on


func on_boxes_editable_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on
