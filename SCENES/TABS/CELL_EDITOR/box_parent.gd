extends Control

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.cell_changed.connect(load_boxes)


func load_boxes(_index: int, cell: BinCell) -> void:
	for child: Node in get_children():
		child.queue_free()
	
	var index: int = 0
	
	for box: BinBoxInfo in cell.boxes:
		var new_box: EditableBox = EditableBox.new()
		new_box.editor = editor
		new_box.cell = cell
		new_box.index = index
		new_box.box_info = box
		add_child(new_box)
		
		index += 1
