extends CheckButton

@export var dialog: SpriteImportDialog


func _ready() -> void:
	dialog.placement_method_set.connect(on_placement_method_set)
	toggled.connect(dialog.set_placement_redirect_cells)


func on_placement_method_set(method: SpriteImportDialog.PlacementMethod) -> void:
	visible = method == SpriteImportDialog.PlacementMethod.INSERT
	
	if not visible:
		button_pressed = false
