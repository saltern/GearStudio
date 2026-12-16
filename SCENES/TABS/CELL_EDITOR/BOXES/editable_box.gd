class_name EditableBox extends Control


var editor: CellEditor
var cell: BinCell
var index: int
var box_info: BinBoxInfo
var selected: bool = false
var dragging: bool = false


func _ready() -> void:
	position.x = box_info.x_offset
	position.y = box_info.y_offset
	size.x = box_info.width
	size.y = box_info.height
	
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	editor.box_all_deselected.connect(deselect)
	editor.box_selected.connect(on_box_selected)


func _process(_delta: float) -> void:
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		handle_drag(event)
		return
	
	if not event is InputEventMouseButton:
		return
	
	var click: InputEventMouseButton = event
	
	if not click.pressed:
		match click.button_index:
			MouseButton.MOUSE_BUTTON_LEFT:
				if dragging:
					dragging = false
					editor.box_drag_finished()
				else:
					editor.box_select(self, click.shift_pressed)
				
				get_viewport().set_input_as_handled()
	
	else:
		match click.button_index:
			MouseButton.MOUSE_BUTTON_LEFT:
				if selected:
					dragging = true


func handle_drag(movement: InputEventMouseMotion) -> void:
	if not dragging:
		return
	
	editor.box_drag(movement.relative)


func _draw() -> void:
	var color: Color = Settings.get_box_color(box_info)
	var t: int = Settings.box_thickness
	
	if selected:
		color.a = abs(sin(Engine.get_physics_frames() / 10.0))
	
	# Region preview
	if box_info.is_region() and selected:
		draw_region_preview()
		
	# Top, bottom, left, right
	draw_rect(Rect2i(0, 0, size.x, t), color)
	draw_rect(Rect2i(0, size.y - t, size.x, t), color)
	draw_rect(Rect2i(0, 0, t, size.y), color)
	draw_rect(Rect2i(size.x - t, 0, t, size.y), color)


func draw_region_preview() -> void:
	var color: Color = Settings.get_box_color(box_info)
	color.a = 0.50
	
	var at: Vector2i = box_info.get_region_offset()
	at.x += cell.sprite_x_offset
	at.y += cell.sprite_y_offset
	at += BinCell.BASE_SPRITE_OFFSET
	
	var t: int = Settings.box_thickness
	
	# Top, bottom, left, right
	draw_rect(Rect2i(at.x, at.y, size.x, t), color)
	draw_rect(Rect2i(at.x, at.y + size.y - t, size.x, t), color)
	draw_rect(Rect2i(at.x, at.y, t, size.y), color)
	draw_rect(Rect2i(at.x + size.x - t, at.y, t, size.y), color)


func deselect() -> void:
	selected = false


func on_box_selected(box: EditableBox, is_selected: bool) -> void:
	if not box == self:
		return
	
	selected = is_selected
