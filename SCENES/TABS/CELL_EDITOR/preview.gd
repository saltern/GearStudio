extends ZoomablePreview

@export var reference: Marker2D
@export var box_preview: Control

@onready var editor: CellEditor = owner

var drawing: bool = false


func _ready() -> void:
	editor.box_drawing_toggled.connect(on_box_drawing_toggled)


func mouse_button(event: InputEventMouseButton) -> void:
	if not event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		return
	
	if not editor.box_drawing and event.pressed:
		editor.box_deselect_all()
		return
	
	drawing = event.pressed
	
	if not drawing:
		box_preview.hide()
		box_commit()
	else:
		box_preview.show()
		box_preview.point_a = reference.get_local_mouse_position()
		box_preview.point_b = box_preview.point_a


func mouse_motion(_event: InputEventMouseMotion) -> void:
	if not drawing:
		return
	
	box_preview.point_b = reference.get_local_mouse_position()
	box_preview.queue_redraw()


func box_commit() -> void:
	pass


func on_box_drawing_toggled(toggled_on: bool) -> void:
	if toggled_on:
		mouse_default_cursor_shape = Control.CURSOR_CROSS
	else:
		mouse_default_cursor_shape = Control.CURSOR_ARROW
