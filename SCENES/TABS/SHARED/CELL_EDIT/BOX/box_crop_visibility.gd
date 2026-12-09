extends HBoxContainer

@onready var cell_edit: CellEdit = get_owner()


func _ready() -> void:
	cell_edit.cell_updated.connect(on_cell_update)
	cell_edit.box_updated.connect(on_box_update)
	cell_edit.box_selected.connect(on_box_update)
	#cell_edit.box_deselected_all.connect(hide)


func on_cell_update(_cell: BinCell) -> void:
	$value.editable = false


func on_box_update(box: BinBoxInfo) -> void:
	if !box.is_region():
		$value.editable = false
	else:
		$value.editable = true
