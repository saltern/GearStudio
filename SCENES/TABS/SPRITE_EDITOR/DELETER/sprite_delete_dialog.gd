class_name SpriteDeleteDialog extends BasicDialog

signal editor_set
signal sprite_block_set

@export var preview		: SpriteDisplay

var editor: SpriteEditor
var session: Session
var object: BinObject
var block: BinSpriteBlock

var from		: int = 0
var to			: int = 0
var redirect	: bool = true


func _enter_tree() -> void:
	GlobalSignals.sprite_deleter_opened.connect(open)


func open(new_editor: SpriteEditor) -> void:
	editor = new_editor
	session = editor.session
	object = editor.object
	editor_set.emit(editor)
	
	if object is BinSpriteBlock:
		block = object
	elif object is BinScriptable:
		block = object.sprites

	sprite_block_set.emit(block)

	preview.set_sprite_block(block)
	
	if has_palettes():
		preview.set_palette_override(
			object.get_palette_array(session.palette_index)
		)
	else:
		preview.set_palette_override()

	show()


func has_palettes() -> bool:
	if object is BinScriptable:
		return object.has_palettes()
	
	return false


func execute_deletion() -> void:
	editor.delete_sprites(from, to, redirect)
