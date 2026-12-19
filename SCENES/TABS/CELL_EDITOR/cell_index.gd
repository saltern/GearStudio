extends SteppingSpinBox

@onready var editor: CellEditor = owner


func _ready() -> void:
	max_value = editor.object.get_cell_count() - 1
	value_changed.connect(on_value_changed)
	
	editor.cell_forced.connect(on_cell_forced)


func on_value_changed(new_value: float) -> void:
	editor.cell_load(new_value)


func on_cell_forced(cell_index: int) -> void:
	get_line_edit().release_focus()
	set_value_no_signal(cell_index)
