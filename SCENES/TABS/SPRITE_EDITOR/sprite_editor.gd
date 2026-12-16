class_name SpriteEditor extends MarginContainer

signal sprite_range_changed
signal sprite_changed
signal sprite_forced
signal preview_outdated
signal info_outdated

enum Mode {
	SPRITE_BLOCK,
	SCRIPTABLE,
}

enum PasteMode {
	BEFORE,
	HERE,
	AFTER,
}

var undo_redo: UndoRedo = UndoRedo.new()

var mode: Mode
var session: Session
var object: BinObject

var scriptable: BinScriptable
var sprite_block: BinSpriteBlock

var sprite_index: int = -1
var this_sprite: BinSprite

@export var pal_helper: PaletteEditorHelper
@export var pal_display: PaletteDisplay
@export var pal_selection: PaletteSelection


func _enter_tree() -> void:
	set_sprite(0)


func _ready() -> void:
	GlobalSignals.menu_undo.connect(undo)
	GlobalSignals.menu_redo.connect(redo)
	
	visibility_changed.connect(register_action_history)
	pal_helper.index_edited.connect(force_sprite)
	
	undo_redo.max_steps = Settings.misc_max_undo
	pal_helper.undo_redo = undo_redo
	
	register_action_history()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	
	if not event is InputEventKey:
		return
	
	if Input.is_action_just_pressed("ui_copy"):
		copy_sprite()
	
	if Input.is_action_just_pressed("ui_paste_special1"):
		paste_sprite(PasteMode.BEFORE)
	elif Input.is_action_just_pressed("ui_paste_special2"):
		paste_sprite(PasteMode.AFTER)
	elif Input.is_action_just_pressed("ui_paste"):
		paste_sprite(PasteMode.HERE)
	
	if Input.is_action_just_pressed_by_event("ui_undo", event, true):
		undo()
	
	if Input.is_action_just_pressed_by_event("ui_redo", event, true):
		redo()


func initialize(p_session: Session, p_object: BinObject) -> void:
	session = p_session
	object = p_object
	
	if object is BinScriptable:
		mode = Mode.SCRIPTABLE
		scriptable = object
		sprite_block = scriptable.sprites
	else:
		mode = Mode.SPRITE_BLOCK
		sprite_block = object


func notify_info_outdated() -> void:
	info_outdated.emit()


func notify_preview_outdated() -> void:
	preview_outdated.emit()
 

func notify_sprite_range_changed() -> void:
	sprite_range_changed.emit()


#region Undo/Redo
func register_action_history() -> void:
	if !is_visible_in_tree():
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


func get_sprite_count() -> int:
	return sprite_block.get_sprite_count()


func set_sprite(index: int) -> void:
	if index == sprite_index:
		return
	
	sprite_index = index
	this_sprite = sprite_block.get_sprite(index)
	
	pal_helper.set_sprite(this_sprite)
	pal_helper.edit_index = index
	
	sprite_changed.emit(index)
	
	#notify_preview_outdated()		# Unnecessary extra call
	notify_info_outdated()


func force_sprite(index: int) -> void:
	sprite_index = -1
	set_sprite(index)
	sprite_forced.emit(index)


func reload_sprite() -> void:
	force_sprite(sprite_index)


func get_sprite(index: int) -> BinSprite:
	if index < get_sprite_count():
		return sprite_block.get_sprite(index)
	else:
		return null


func copy_sprite() -> void:
	Clipboard.sprite = this_sprite


func paste_sprite(paste_mode: PasteMode, redirect: bool = true) -> void:
	if Clipboard.sprite == null:
		Status.set_status("<LOC!> Clipboard empty, nothing pasted.")
		return
	
	var action_text: String = "ACTION_SPRITE_EDIT_PASTE"
	
	undo_redo.create_action(action_text)
	status_register_action(action_text)
	
	match paste_mode:
		PasteMode.BEFORE:
			undo_redo.add_do_method(insert_sprite.bind(sprite_index, Clipboard.sprite))
			undo_redo.add_undo_property(sprite_block, "sprites", sprite_block.sprites)
			
			if redirect:
				redirect_cells(sprite_index - 1, sprite_index, 1)
			
			undo_redo.add_do_method(force_sprite.bind(sprite_index))
			undo_redo.add_do_method(sprite_range_changed.emit)
			undo_redo.add_undo_method(sprite_range_changed.emit)
			
		PasteMode.HERE:
			var old_sprite: BinSprite = sprite_block.get_sprite(sprite_index)
			
			undo_redo.add_do_method(
				paste_sprite_commit.bind(sprite_index, Clipboard.sprite)
			)
			
			undo_redo.add_undo_method(
				paste_sprite_commit.bind(sprite_index, old_sprite)
			)
			
			undo_redo.add_do_method(force_sprite.bind(sprite_index))
			
		PasteMode.AFTER:
			undo_redo.add_do_method(insert_sprite.bind(sprite_index + 1, Clipboard.sprite))
			undo_redo.add_undo_property(sprite_block, "sprites", sprite_block.sprites)
			
			if redirect:
				redirect_cells(sprite_index, sprite_index + 1, 1)
			
			undo_redo.add_do_method(force_sprite.bind(sprite_index + 1))
			undo_redo.add_do_method(sprite_range_changed.emit)
			undo_redo.add_undo_method(sprite_range_changed.emit)
	
	undo_redo.add_undo_method(force_sprite.bind(sprite_index))
	
	undo_redo.commit_action()


func insert_sprite(at: int, sprite: BinSprite) -> void:
	var new_array: Array[BinSprite] = []
	
	if at > 0:
		new_array = sprite_block.sprites.slice(0, at)
	
	new_array.append(sprite.duplicate())
	new_array.append_array(sprite_block.sprites.slice(at))
	
	sprite_block.sprites = new_array


func paste_sprite_commit(index: int, sprite: BinSprite) -> void:
	var new_sprite: BinSprite = sprite.duplicate()
	sprite_block.set_sprite(index, new_sprite)


func get_sprite_block() -> BinSpriteBlock:
	match mode:
		Mode.SPRITE_BLOCK:
			return sprite_block
		_:
			return scriptable.sprites


func redirect_cells(from: int, to: int, offset: int) -> void:
	for cell: BinCell in scriptable.cells.cells:
		if cell.sprite_index < from:
			continue
		
		if cell.sprite_index <= to && offset < 0:
			undo_redo.add_do_property(cell, "sprite_index", 0)
		else:
			undo_redo.add_do_property(
				cell, "sprite_index", cell.sprite_index + offset
			)
		
		undo_redo.add_undo_property(cell, "sprite_index", cell.sprite_index)


func import_sprites(
	array: Array[BinSprite], count: int, redirect: bool, from: int, to: int
) -> void:
	var action_text: String = TranslationServer.translate(
		"ACTION_SPRITE_IMPORTER_IMPORT").format({
			"count": count, "object": "",
		}
	)
	
	undo_redo.create_action(action_text)
	
	set_sprite_array(array)
	
	if redirect:
		redirect_cells(from, to, count)
	
	status_register_action(action_text)
	undo_redo.commit_action.call_deferred()


func delete_sprites(from: int, to: int, redirect: bool) -> void:
	var how_many: int = to - from + 1
	var new_count: int = get_sprite_count() - how_many
	
	var action_text: String = tr("ACTION_SPRITE_EDIT_DELETE").format({
		"count": how_many
	})
	
	undo_redo.create_action(action_text)
	
	var new_array: Array[BinSprite]

	for i: int in from:
		new_array.append(sprite_block.get_sprite(i))
	
	for i: int in get_sprite_count() - how_many:
		new_array.append(sprite_block.get_sprite(to + 1 + i))
		
	set_sprite_array(new_array)
	
	if mode != Mode.SCRIPTABLE:
		undo_redo.commit_action()
		return
	
	if redirect:
		redirect_cells(from, to, -how_many)
			
	else:
		for cell: BinCell in scriptable.cells.cells:
			if cell.sprite_index >= new_count:
				undo_redo.add_do_property(cell, "sprite_index", cell.sprite_index - how_many)
				undo_redo.add_undo_property(cell, "sprite_index", cell.sprite_index)
	
	undo_redo.add_do_method(notify_sprite_range_changed)
	undo_redo.add_undo_method(notify_sprite_range_changed)
	
	status_register_action(action_text)
	undo_redo.commit_action()


func set_sprite_array(array: Array[BinSprite]) -> void:
	var block: BinSpriteBlock = get_sprite_block()
	
	undo_redo.add_do_method(block.set_sprite_array.bind(array))
	undo_redo.add_do_method(emit_signal.bind("sprite_range_changed"))
	undo_redo.add_do_method(reload_sprite)
	
	undo_redo.add_undo_method(block.set_sprite_array.bind(block.sprites))
	undo_redo.add_undo_method(emit_signal.bind("sprite_range_changed"))
	undo_redo.add_undo_method(reload_sprite)


func object_has_palettes() -> bool:
	return mode == Mode.SCRIPTABLE && scriptable.has_palettes()


func get_palette_count() -> int:
	if object_has_palettes():
		return scriptable.get_palette_count()
	else:
		return 0


func get_current_palette() -> PackedByteArray:
	if mode == Mode.SCRIPTABLE and scriptable.has_palettes():
		return scriptable.get_palette_array(session.palette_index)
	else:
		return this_sprite.palette
