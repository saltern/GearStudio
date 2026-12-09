extends Label

@export var copy_button: Button

@onready var editor: SpriteEditor = owner

var sprite_index: int = 0
var results: String = ""


func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)
	copy_button.pressed.connect(copy_to_clipboard)


func on_visibility_changed() -> void:
	if not visible:
		return
	
	if editor.mode != SpriteEditor.Mode.SCRIPTABLE:
		return
	
	sprite_index = editor.sprite_index
	results = ""
	var found_count: int = 0
	var scriptable: BinScriptable = editor.scriptable
	
	var cell_index: int = 0
	for cell: BinCell in scriptable.cells.cells:
		if cell.sprite_index == sprite_index:
			results += "<LOC!> Cell #%s\n" % [cell_index]
			found_count += 1
		
		cell_index += 1
	
	results = results.strip_edges(false)
	
	if found_count == 0:
		results = "<LOC!> There are no cells are using sprite #%s." % [sprite_index]
	
	text = results


func copy_to_clipboard() -> void:
	var to_clipboard: String = "<LOC!> The following cells use sprite #%s:\n" % [sprite_index]
	to_clipboard += results
	DisplayServer.clipboard_set(to_clipboard)
