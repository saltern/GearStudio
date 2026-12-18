extends Button

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.box_editing_toggled.connect(on_box_editing_toggled)


func on_box_editing_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on
