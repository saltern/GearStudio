class_name CellEditor extends MarginContainer

signal cell_changed
signal cell_forced
signal preview_outdated

signal box_display_toggled
signal box_editing_toggled
signal box_selection_updated
signal box_force_select

@export var preview: ZoomablePreview
@export var sprite_display: SpriteDisplay
@export var box_parent: Control

var session		: Session
var object		: BinScriptable
var undo_redo	: UndoRedo = UndoRedo.new()

var cell_index	: int = 0
var this_cell	: BinCell

var box_display	: bool = true:
	set(value):
		box_display = value
		box_display_toggled.emit(value)

var box_editing	: bool = false:
	set(value):
		box_editing = value
		box_editing_toggled.emit(value)

var box_nodes		: Array[EditableBox]
var box_selection	: PackedInt32Array
var box_selection_rect: Rect2
var box_selection_rect_to: Rect2
var box_selection_is_changing: bool = false

var box_drawing	: bool = false
var box_pinned	: bool = false


func _ready() -> void:
	visibility_changed.connect(register_action_history)
	
	box_display = true
	box_editing = false
	
	cell_load(0)


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed_by_event("ui_undo", event, true):
		undo()
	if Input.is_action_just_pressed_by_event("ui_redo", event, true):
		redo()


func initialize(p_session: Session, p_object: BinScriptable) -> void:
	session = p_session
	object = p_object


# For when a different cell has been loaded
func notify_cell_changed(index: int, cell: BinCell) -> void:
	cell_changed.emit(index, cell)


func notify_preview_outdated() -> void:
	preview_outdated.emit()


func notify_selection_updated() -> void:
	box_selection_updated.emit()


#region Undo/Redo
func register_action_history() -> void:
	if not is_visible_in_tree():
		return
	
	ActionHistory.set_undo_redo(undo_redo)


func status_register_action(action_text: String) -> void:
	var undo_text: String = TranslationServer.translate("ACTION_UNDO").format({
		"action": action_text
	})
	
	undo_redo.add_do_method(Status.set_status.bind(action_text))
	undo_redo.add_undo_method(Status.set_status.bind(undo_text))


func undo() -> void:
	if not is_visible_in_tree():
		return
	
	if not undo_redo.has_undo():
		Status.set_status("ACTION_NO_UNDO")
		return
	
	print(undo_redo.get_version())
	undo_redo.undo()


func redo() -> void:
	if not is_visible_in_tree():
		return
	
	if not undo_redo.has_redo():
		Status.set_status("ACTION_NO_REDO")
		return
	
	undo_redo.redo()
#endregion


func cell_load(index: int) -> void:
	cell_index = index
	this_cell = object.get_cell(cell_index)
	box_load()
	box_selection.clear()
	notify_cell_changed(cell_index, this_cell)


func cell_ensure_selected(index: int) -> void:
	cell_forced.emit(index)
	if cell_index != index:
		cell_load(index)


func sprite_set_index(index: int) -> void:
	var action_text: String = tr("ACTION_CELL_EDIT_SPRITE_INDEX").format({
		"index": cell_index
	})
	
	undo_redo.create_action(action_text, UndoRedo.MERGE_ENDS)
	
	# Ensure cell selected before making changes
	undo_redo.add_do_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_do_property(this_cell, "sprite_index", index)
	undo_redo.add_do_method(notify_preview_outdated)
	
	undo_redo.add_undo_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_undo_property(this_cell, "sprite_index", this_cell.sprite_index)
	undo_redo.add_undo_method(notify_preview_outdated)
	
	status_register_action(action_text)
	undo_redo.commit_action()


func sprite_set_offset(value: int, y_axis: bool = false) -> void:
	var action: String
	var property: String
	
	if y_axis:
		action = "ACTION_CELL_EDIT_SPRITE_OFFSET_Y"
		property = "sprite_y_offset"
	else:
		action = "ACTION_CELL_EDIT_SPRITE_OFFSET_X"
		property = "sprite_x_offset"
	
	var action_text: String = tr(action).format({"index": cell_index})
	
	undo_redo.create_action(action_text, UndoRedo.MERGE_ENDS)
	
	undo_redo.add_do_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_do_property(this_cell, property, value)
	undo_redo.add_do_method(notify_preview_outdated)
	
	undo_redo.add_undo_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_undo_property(this_cell, property, this_cell.get(property))
	undo_redo.add_undo_method(notify_preview_outdated)
	
	status_register_action(action_text)
	undo_redo.commit_action()


func box_load() -> void:
	box_nodes.clear()
	
	for child: Node in box_parent.get_children():
		child.queue_free()
	
	for box: BinBoxInfo in this_cell.boxes:
		var new_box: EditableBox = EditableBox.new()
		new_box.editor = self
		new_box.cell = this_cell
		new_box.index = box_nodes.size()
		new_box.box_info = box
		
		box_nodes.append(new_box)
		box_parent.add_child(new_box)


func box_select(index: int, additive: bool = false) -> void:
	var action_text: String = "<LOC!> Select box"
	
	#var old: PackedInt32Array
	
	#for box: EditableBox in box_selection:
	
	var old: PackedInt32Array = box_selection.duplicate()
	var new: PackedInt32Array = box_selection.duplicate()
	
	if additive:
		if new.has(index):
			new.remove_at(new.find(index))
		else:
			new.append(index)
	else:
		new = [index]
	
	undo_redo.create_action(action_text)
	
	undo_redo.add_do_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_do_method(box_select_commit.bind(new.duplicate()))
	undo_redo.add_do_method(box_selection_update)
	
	undo_redo.add_undo_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_undo_method(box_select_commit.bind(old.duplicate()))
	undo_redo.add_undo_method(box_selection_update)
	
	status_register_action(action_text)
	undo_redo.commit_action()


func box_select_commit(new: PackedInt32Array) -> void:
	box_selection = new.duplicate()


func box_selection_update() -> void:
	if box_selection.is_empty():
		box_selection_rect = Rect2(Vector2.ZERO, Vector2.ZERO)
	
	else:
		# Update selection boundaries
		var min_x: int = INT64_MAX
		var min_y: int = INT64_MAX
		var max_x: int = INT64_MIN
		var max_y: int = INT64_MIN
		
		for idx: int in box_selection:
			#var box_info: BinBoxInfo = item.box_info
			var box_info: BinBoxInfo = box_nodes[idx].box_info
			
			min_x = mini(min_x, box_info.x_offset)
			min_y = mini(min_y, box_info.y_offset)
			max_x = maxi(max_x, box_info.x_offset + box_info.width)
			max_y = maxi(max_y, box_info.y_offset + box_info.height)
		
		box_selection_rect.position = Vector2(min_x, min_y)
		box_selection_rect.end = Vector2(max_x, max_y)
	
	box_selection_rect_to = box_selection_rect
	notify_selection_updated()


func box_deselect_all() -> void:
	if box_selection.is_empty():
		return
	
	var action_text: String = "<LOC!> Clear selection"
	
	var new: PackedInt32Array = []
	var old: PackedInt32Array = box_selection.duplicate()
	
	undo_redo.create_action(action_text)
	
	undo_redo.add_do_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_do_method(box_select_commit.bind(new))
	undo_redo.add_do_method(box_selection_update)
	
	undo_redo.add_undo_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_undo_method(box_select_commit.bind(old))
	undo_redo.add_undo_method(box_selection_update)
	
	undo_redo.commit_action()


func box_is_selected(index: int) -> bool:
	return box_selection.has(index)


func box_selection_change_start() -> void:
	box_selection_is_changing = true


func box_selection_change_end() -> void:
	box_selection_is_changing = false
	
	if box_selection_rect != box_selection_rect_to:
		box_apply_transformations()
		box_selection_rect = box_selection_rect_to
		notify_selection_updated()


func box_selection_move(relative: Vector2) -> void:
	box_selection_rect_to.position += relative
	notify_selection_updated()


func box_selection_resize(
	type: SelectionResizer.Type, relative: Vector2
) -> void:
	# Enum shorthand
	var t := SelectionResizer.Type

	var source: Rect2 = box_selection_rect
	var target: Rect2 = box_selection_rect_to

	# L - R
	match type:
		t.TOP_LEFT, t.LEFT, t.BOTTOM_LEFT:
			target.position.x += relative.x
			target.end.x -= relative.x
			
		t.TOP_RIGHT, t.RIGHT, t.BOTTOM_RIGHT:
			target.end.x += relative.x
	
	# U - D
	match type:
		t.TOP_LEFT, t.TOP, t.TOP_RIGHT:
			target.position.y += relative.y
			target.end.y -= relative.y
			
		t.BOTTOM_LEFT, t.BOTTOM, t.BOTTOM_RIGHT:
			target.end.y += relative.y
	
	target.position.x = minf(target.position.x, source.end.x)
	target.position.y = minf(target.position.y, source.end.y)
	target.size.x = maxf(target.size.x, 0)
	target.size.y = maxf(target.size.y, 0)
	
	box_selection_rect_to = target
	
	notify_selection_updated()


func box_get_transformed_rect(box: EditableBox) -> Rect2i:
	var source: Rect2 = box_selection_rect
	var target: Rect2 = box_selection_rect_to
	
	var to_pos: Vector2 = box.box_info.get_position_f()
	var to_size: Vector2 = box.box_info.get_size_f()
	
	# Resize
	if source.size != target.size:
		to_pos -= source.position
		to_pos /= source.size
		to_pos *= target.size
		to_pos += target.position
		
		to_size *= (target.size / source.size)
		
		return Rect2i(to_pos, to_size)
	
	elif source.position != target.position:
		to_pos += target.position - source.position
	
	return Rect2i(to_pos, to_size)


func box_apply_transformations() -> void:
	var action_text: String
	
	if box_selection.size() > 1:
		action_text = tr("ACTION_CELL_EDIT_BOX_MODIFY_MULTI").format({
			"index": cell_index,
		})
	else:
		action_text = tr("ACTION_CELL_EDIT_BOX_MODIFY").format({
			"index": cell_index,
			"box": box_selection[0],
		})
	
	undo_redo.create_action(action_text)
	
	undo_redo.add_do_method(cell_ensure_selected.bind(cell_index))
	undo_redo.add_undo_method(cell_ensure_selected.bind(cell_index))
	
	for idx: int in box_selection:
		var box: EditableBox = box_nodes[idx]
		var target: Rect2i = box_get_transformed_rect(box)
		var box_info: BinBoxInfo = box.box_info
		
		undo_redo.add_do_property(box_info, "x_offset", target.position.x)
		undo_redo.add_do_property(box_info, "y_offset", target.position.y)
		undo_redo.add_do_property(box_info, "width", target.size.x)
		undo_redo.add_do_property(box_info, "height", target.size.y)
		
		undo_redo.add_undo_property(box_info, "x_offset", box_info.x_offset)
		undo_redo.add_undo_property(box_info, "y_offset", box_info.y_offset)
		undo_redo.add_undo_property(box_info, "width", box_info.width)
		undo_redo.add_undo_property(box_info, "height", box_info.height)
	
	undo_redo.add_do_method(box_selection_update)
	undo_redo.add_do_method(notify_preview_outdated)
	
	undo_redo.add_undo_method(box_selection_update)
	undo_redo.add_undo_method(notify_preview_outdated)
	
	status_register_action(action_text)
	undo_redo.commit_action()
