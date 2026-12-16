extends SteppingSpinBox

enum Axis {
	X,
	Y,
}

@export var axis: Axis

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.cell_changed.connect(on_cell_changed)
	value_changed.connect(on_value_changed)


func on_value_changed(new_value: float) -> void:
	match axis:
		Axis.X:
			editor.sprite_set_offset(new_value)
		Axis.Y:
			editor.sprite_set_offset(new_value, true)


func on_cell_changed(_index: int, new_cell: BinCell) -> void:
	match axis:
		Axis.X:
			set_value_no_signal(new_cell.sprite_x_offset)
		Axis.Y:
			set_value_no_signal(new_cell.sprite_y_offset)
