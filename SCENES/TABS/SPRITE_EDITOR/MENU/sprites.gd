extends PopupMenu

enum Items {
	IMPORT,
	EXPORT,
	DELETE,
	SEPARATOR_1,
	COPY,
	PASTE_REDIRECT,
	PASTE_BEFORE,
	PASTE_HERE,
	PASTE_AFTER,
}

@onready var editor: SpriteEditor = owner


func _ready() -> void:
	add_item("IMPORT")
	add_item("EXPORT")
	add_item("DELETE")
	add_separator()
	add_item("COPY")
	add_check_item("PASTE_REDIRECT")
	add_item("PASTE_BEFORE")
	add_item("PASTE_HERE")
	add_item("PASTE_AFTER")
	index_pressed.connect(on_index_pressed)
	set_item_checked(Items.PASTE_REDIRECT, true)


func on_index_pressed(index: int) -> void:
	match index:
		Items.IMPORT:
			GlobalSignals.sprite_importer_open(editor)
		Items.EXPORT:
			GlobalSignals.sprite_exporter_open(editor)
		Items.DELETE:
			GlobalSignals.sprite_deleter_open(editor)
		Items.COPY:
			editor.copy_sprite()
		Items.PASTE_REDIRECT:
			set_item_checked(Items.PASTE_REDIRECT, !is_item_checked(Items.PASTE_REDIRECT))
		Items.PASTE_BEFORE:
			editor.paste_sprite(
				SpriteEditor.PasteMode.BEFORE,
				is_item_checked(Items.PASTE_REDIRECT)
			)
		Items.PASTE_HERE:
			editor.paste_sprite(SpriteEditor.PasteMode.HERE)
		Items.PASTE_AFTER:
			editor.paste_sprite(
				SpriteEditor.PasteMode.AFTER,
				is_item_checked(Items.PASTE_REDIRECT)
			)
