extends Control

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.cell_changed.connect(queue_redraw.unbind(2))
	editor.preview_outdated.connect(queue_redraw)


func _draw() -> void:
	var cell: BinCell = editor.this_cell
	
	var t: int = Settings.box_thickness
	
	for box: BinBoxInfo in cell.boxes:
		if not box.is_region():
			continue
		
		var color: Color = Settings.get_box_color(box)
		
		# Top
		draw_rect(Rect2i(box.x_offset, box.y_offset, box.width, t), color)

		# Bottom
		draw_rect(
			Rect2i(box.x_offset, box.y_offset + box.height - t, box.width, t),
			color
		)
		
		# Left
		draw_rect(Rect2i(box.x_offset, box.y_offset, t, box.height), color)
		
		# Right
		draw_rect(
			Rect2i(box.x_offset + box.width - t, box.y_offset, t, box.height),
			color
		)
