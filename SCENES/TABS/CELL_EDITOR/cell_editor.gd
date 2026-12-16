class_name CellEditor extends MarginContainer

signal cell_changed
signal cell_forced
signal preview_outdated

signal box_selected
signal box_all_deselected
signal boxes_display_toggled
signal boxes_editable_toggled
signal boxes_dragged

@export var preview: ZoomablePreview
@export var sprite_display: SpriteDisplay

var session		: Session
var object		: BinScriptable
var undo_redo	: UndoRedo = UndoRedo.new()

var cell_index	: int = 0
var this_cell	: BinCell

var boxes_display	: bool = true:
	set(value):
		boxes_display = value
		boxes_display_toggled.emit(value)

var boxes_editable	: bool = false:
	set(value):
		boxes_editable = value
		boxes_editable_toggled.emit(value)

var boxes_selected	: Array[EditableBox]

var boxes_drawing	: bool = false
var boxes_pinned	: bool = false

var boxes_move_by	: Vector2i


func _ready() -> void:
	visibility_changed.connect(register_action_history)
	
	boxes_display = true
	boxes_editable = false
	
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
	boxes_selected.clear()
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


func box_select(box: EditableBox, additive: bool = false) -> void:
	if additive:
		if boxes_selected.has(box):
			var index: int = boxes_selected.find(box)
			boxes_selected.remove_at(index)
			box_selected.emit(box, false)
		else:
			boxes_selected.append(box)
			box_selected.emit(box, true)
			
	else:
		box_deselect_all()
		boxes_selected = [box]
		box_selected.emit(box, true)


func box_deselect_all() -> void:
	boxes_selected = []
	box_all_deselected.emit()


func box_drag(relative: Vector2i) -> void:
	for box: EditableBox in boxes_selected:
		boxes_move_by += relative
		box.box_info.x_offset += relative.x
		box.box_info.y_offset += relative.y
		box.position.x = box.box_info.x_offset
		box.position.y = box.box_info.y_offset
	
	boxes_dragged.emit(relative)

func box_drag_finished() -> void:
	#undo_redo.create_action()
	
	for box: EditableBox in boxes_selected:
		var box_info: BinBoxInfo = box.box_info
		
