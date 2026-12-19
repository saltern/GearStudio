class_name EditableBox extends Control


var editor: CellEditor
var cell: BinCell
var index: int
var box_info: BinBoxInfo


func _ready() -> void:
	position = box_info.get_position()
	size = box_info.get_size()
	
	#mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	editor.preview_outdated.connect(on_preview_outdated)
	editor.box_editing_toggled.connect(update_interactability.unbind(1))
	editor.box_drawing_toggled.connect(update_interactability.unbind(1))
	editor.box_selection_updated.connect(on_box_selection_updated)
	#editor.box_force_select.connect(on_box_force_select)
	editor.box_display_types_changed.connect(check_visibility)
	
	check_visibility()
	update_interactability()


func _process(_delta: float) -> void:
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MouseButton.MOUSE_BUTTON_LEFT:
				if not event.pressed:
					if not editor.box_selection_is_changing:
						editor.box_select(index, event.shift_pressed)
		

func _draw() -> void:
	var color: Color = Settings.get_box_color(box_info)
	var t: int = Settings.box_thickness
	
	#if selected:
	if editor.box_is_selected(index):
		color.a = abs(sin(Engine.get_physics_frames() / 10.0))
	
	# Region preview
	if box_info.is_region() and editor.box_is_selected(index):
		draw_region_preview()
		
	# Top, bottom, left, right
	draw_rect(Rect2i(0, 0, size.x, t), color)
	draw_rect(Rect2i(0, size.y - t, size.x, t), color)
	draw_rect(Rect2i(0, t, t, size.y - 2 * t), color)
	draw_rect(Rect2i(size.x - t, t, t, size.y - 2 * t), color)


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


func check_visibility() -> void:
	var type: BinBoxInfo.Type = box_info.type
	
	if type > BinBoxInfo.Type.SPECIAL:
		visible = editor.box_display_is_type_enabled(BinBoxInfo.Type.UNKNOWN)
	else:
		visible = editor.box_display_is_type_enabled(box_info.type)


func update_interactability() -> void:
	# Drawing on
	if editor.box_drawing:
		mouse_filter = MOUSE_FILTER_IGNORE
	# Editing on, drawing off
	elif editor.box_editing:
		mouse_filter = MOUSE_FILTER_PASS
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Editing off
	else:
		mouse_filter = MOUSE_FILTER_IGNORE
		mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN


func on_box_selection_updated() -> void:
	if not editor.box_is_selected(index):
		return
	
	if not editor.box_selection_is_changing:
		return
	
	var target: Rect2 = editor.box_get_transformed_rect(self)
	
	position = target.position
	size = target.size


func on_preview_outdated() -> void:
	position = box_info.get_position()
	size = box_info.get_size()


#func on_box_force_select(box_index: int) -> void:
#	if box_index != index:
#		return
#	
#	editor.box_select(index, true)
