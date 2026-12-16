extends ZoomablePreview

@onready var editor: CellEditor = owner


func mouse_button(event: InputEventMouseButton) -> void:
	if not event.pressed:
		return
	
	if not event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		return
	
	editor.box_deselect_all()
