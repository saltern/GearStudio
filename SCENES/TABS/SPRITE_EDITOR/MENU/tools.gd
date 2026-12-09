extends PopupMenu

enum Options {
	BATCH_PROCESSING,
	FIND_CELLS,
	MEMORY_USAGE,
}

@export var batch_dialog: BasicDialog
@export var memory_dialog: BasicDialog
@export var cells_dialog: BasicDialog


func _ready() -> void:
	add_item("BATCH_PROCESSING")
	add_item("FIND_CELLS")
	add_item("MEMORY_USAGE")
	index_pressed.connect(on_index_pressed)


func on_index_pressed(index: int) -> void:
	match index:
		Options.BATCH_PROCESSING:
			batch_dialog.show()
		Options.FIND_CELLS:
			cells_dialog.show()
		Options.MEMORY_USAGE:
			memory_dialog.show()
