extends CheckButton

enum Mode {
	NAME_FROM_ZERO,
	NAME_PADDING,
}

@export var mode: Mode
@export var dialog: SpriteExportDialog


func _toggled(toggled_on: bool) -> void:
	match mode:
		Mode.NAME_FROM_ZERO:
			dialog.set_file_name_from_zero(toggled_on)
		Mode.NAME_PADDING:
			dialog.set_file_name_padding(toggled_on)
