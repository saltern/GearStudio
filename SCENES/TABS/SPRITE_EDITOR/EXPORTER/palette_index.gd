extends SteppingSpinBox

@export var dialog: SpriteExportDialog


func _value_changed(new_value: float) -> void:
	dialog.set_palette_index(new_value)
