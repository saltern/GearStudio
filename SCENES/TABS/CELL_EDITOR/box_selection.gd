class_name CellEditorBoxSelection extends Control

const FULL_OFFSET: int = 12
const HALF_OFFSET: int = 6

var top_left: Vector2i
var bottom_right: Vector2i

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.box_selected.connect(on_box_selected.unbind(2))


func get_width() -> int:
	return bottom_right.x - top_left.x


func get_height() -> int:
	return bottom_right.y - top_left.y


func on_box_selected() -> void:
	if editor.box_selection.is_empty():
		top_left = Vector2i.ZERO
		bottom_right = Vector2i.ZERO
		return
	
	top_left = Vector2i(INT64_MAX, INT64_MAX)
	bottom_right = Vector2i(INT64_MIN, INT64_MIN)
	
	for box: EditableBox in editor.box_selection:
		var info: BinBoxInfo = box.box_info
		top_left.x = mini(top_left.x, info.x_offset)
		top_left.y = mini(top_left.y, info.y_offset)
		bottom_right.x = maxi(bottom_right.x, info.x_offset + info.width)
		bottom_right.y = maxi(bottom_right.y, info.y_offset + info.height)


func get_resizer_position(type: EditableBoxResizer.Type) -> Vector2i:
	var t := SelectionResizer.Type
	
	var pos: Vector2i = Vector2i.ZERO
	
	# L - R
	match type:
		t.TOP_LEFT, t.LEFT, t.BOTTOM_LEFT:
			pos.x = top_left.x - FULL_OFFSET
		t.TOP, t.BOTTOM:
			pos.x = top_left.x + get_width() / 2 - HALF_OFFSET
		t.TOP_RIGHT, t.RIGHT, t.BOTTOM_RIGHT:
			pos.x = bottom_right.x
	
	# U - D
	match type:
		t.TOP_LEFT, t.TOP, t.TOP_RIGHT:
			pos.y = top_left.y - FULL_OFFSET
		t.LEFT, t.RIGHT:
			pos.y = top_left.y + get_height() / 2 - HALF_OFFSET
		t.BOTTOM_LEFT, t.BOTTOM, t.BOTTOM_RIGHT:
			pos.y = bottom_right.y
	
	return pos
