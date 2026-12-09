extends SteppingSpinBox

@export var dialog: SpriteImportDialog
@export var sprite_display: SpriteDisplay


func _ready() -> void:
	dialog.files_set.connect(on_files_set)
	max_value = 0


func _value_changed(new_value: float) -> void:
	sprite_display.set_sprite(new_value)


func on_files_set(files: PackedStringArray) -> void:
	max_value = files.size() - 1
