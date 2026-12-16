class_name EditableBoxResizer extends TextureRect

const FULL_SIZE: int = 12
const HALF_SIZE: int = 6

enum Type {
	TOP_LEFT,
	TOP,
	TOP_RIGHT,
	LEFT,
	RIGHT,
	BOTTOM_LEFT,
	BOTTOM,
	BOTTOM_RIGHT,
}

var type: Type

@onready var editor: CellEditor = owner


func _ready() -> void:
	type = get_index() as Type
	
	match type:
		Type.TOP_LEFT, Type.BOTTOM_RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		Type.TOP, Type.BOTTOM:
			mouse_default_cursor_shape = Control.CURSOR_VSIZE
		Type.LEFT, Type.RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_HSIZE
		Type.BOTTOM_LEFT, Type.TOP_RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE
	
	editor.preview.zoom_changed.connect(on_zoom_changed)
	editor.box_all_deselected.connect(hide)
	editor.box_selected.connect(on_box_selected.unbind(2))
	editor.boxes_dragged.connect(update.unbind(1))
	
	visible = false


func update() -> void:
	var min_x: int = INT64_MAX
	var min_y: int = INT64_MAX
	var max_x: int = INT64_MIN
	var max_y: int = INT64_MIN
	
	for box: EditableBox in editor.boxes_selected:
		var box_info: BinBoxInfo = box.box_info
		
		min_x = mini(min_x, box_info.x_offset)
		min_y = mini(min_y, box_info.y_offset)
		max_x = maxi(max_x, box_info.x_offset + box_info.width)
		max_y = maxi(max_y, box_info.y_offset + box_info.height)
	
	# L - R
	match type:
		Type.TOP_LEFT, Type.LEFT, Type.BOTTOM_LEFT:
			position.x = min_x
			position.x -= FULL_SIZE * scale.x
		Type.TOP, Type.BOTTOM:
			position.x = min_x + (max_x - min_x) / 2
			position.x -= HALF_SIZE * scale.x
		Type.TOP_RIGHT, Type.RIGHT, Type.BOTTOM_RIGHT:
			position.x = max_x
	
	# U - D
	match type:
		Type.TOP_LEFT, Type.TOP, Type.TOP_RIGHT:
			position.y = min_y
			position.y -= FULL_SIZE * scale.x
		Type.LEFT, Type.RIGHT:
			position.y = min_y + (max_y - min_y) / 2
			position.y -= HALF_SIZE * scale.x
		Type.BOTTOM_LEFT, Type.BOTTOM, Type.BOTTOM_RIGHT:
			position.y = max_y


func on_zoom_changed(factor: float) -> void:
	scale = Vector2.ONE / factor


func on_box_selected() -> void:
	if editor.boxes_selected.is_empty():
		hide()
		return
	
	show()
	update()
