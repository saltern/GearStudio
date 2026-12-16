extends SteppingSpinBox

@onready var editor: CellEditor = owner


func _ready() -> void:
	max_value = editor.object.get_sprite_count() - 1
	
	value_changed.connect(on_value_changed)
	editor.cell_changed.connect(on_cell_changed)


func on_value_changed(new_value: float) -> void:
	editor.sprite_set_index(new_value)


func on_cell_changed(_index: int, cell: BinCell) -> void:
	set_value_no_signal(cell.sprite_index)
