class_name CellEditorPreview extends ZoomablePreview

signal drawing_started
signal drawing_ended

@export var reference: Marker2D

@onready var editor: CellEditor = owner

var point_a: Vector2i
var point_b: Vector2i
var drawing: bool = false


func _ready() -> void:
	editor.box_drawing_toggled.connect(on_box_drawing_toggled)


func mouse_button(event: InputEventMouseButton) -> void:
	if not event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		return
	
	if not editor.box_drawing:
		if not event.pressed:
			editor.box_deselect_all()
		return
	
	if not event.pressed:
		if drawing:
			drawing = false
			box_commit()
			drawing_ended.emit()
		else:
			drawing = true
			point_a = reference.get_local_mouse_position()
			point_b = point_a
			drawing_started.emit()


func mouse_motion(_event: InputEventMouseMotion) -> void:
	if not drawing:
		return
	
	point_b = reference.get_local_mouse_position()


func box_commit() -> void:
	var new_box: BinBoxInfo = BinBoxInfo.new()
	
	var from: Vector2i = Vector2i(
		min(point_a.x, point_b.x),
		min(point_a.y, point_b.y),
	)
	
	var to: Vector2i = Vector2i(
		max(point_a.x, point_b.x),
		max(point_a.y, point_b.y),
	)
	
	new_box.x_offset = from.x
	new_box.y_offset = from.y
	new_box.width = to.x - from.x
	new_box.height = to.y - from.y
	new_box.type = BinBoxInfo.Type.HITBOX_ALT # Type 0 for now
	new_box.crop_x_offset = 0
	new_box.crop_y_offset = 0
	
	editor.box_add(new_box)


func on_box_drawing_toggled(toggled_on: bool) -> void:
	if toggled_on:
		mouse_default_cursor_shape = Control.CURSOR_CROSS
	else:
		mouse_default_cursor_shape = Control.CURSOR_ARROW
