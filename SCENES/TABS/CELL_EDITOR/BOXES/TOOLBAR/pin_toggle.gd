extends Button

@export var button_edit: Button

@onready var editor: CellEditor = owner


func _ready() -> void:
	button_edit.toggled.connect(on_edit_toggled)


func _toggled(toggled_on: bool) -> void:
	editor.boxes_pinned = toggled_on


func on_edit_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on
