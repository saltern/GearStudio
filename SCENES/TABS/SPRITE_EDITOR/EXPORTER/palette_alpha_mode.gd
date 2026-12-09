extends OptionButton

@export var dialog: SpriteExportDialog


func _ready() -> void:
	add_item("SPRITE_EDIT_EXPORT_PALETTE_ALPHA_DO_NOTHING")
	add_item("SPRITE_EDIT_EXPORT_PALETTE_ALPHA_DOUBLE")
	add_item("SPRITE_EDIT_EXPORT_PALETTE_ALPHA_HALVE")
	add_item("SPRITE_EDIT_EXPORT_PALETTE_ALPHA_OPAQUE")
	item_selected.connect(on_item_selected)
	select(1)
	on_item_selected(1)


func on_item_selected(item: int) -> void:
	dialog.set_palette_alpha_mode(item)
