extends TextureRect

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.cell_changed.connect(on_cell_changed.unbind(1))
	editor.box_selection_updated.connect(on_box_selection_updated)
	hide()


func on_cell_changed(cell_index: int) -> void:
	var sprite: BinSprite = editor.object.get_cell_sprite(cell_index)
	texture = sprite.get_texture()


func on_box_selection_updated() -> void:
	visible = editor.box_selection_has_region()
