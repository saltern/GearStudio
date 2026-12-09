extends CheckButton

enum Format {
	BIN,
	BIN_UNCOMPRESSED,
	RAW,
	PNG,
	BMP
}

@export var format: Format
@export var dialog: SpriteExportDialog


func _toggled(toggled_on: bool) -> void:
	match format:
		Format.BIN:
			dialog.set_format_bin(toggled_on)
		Format.BIN_UNCOMPRESSED:
			dialog.set_format_ubin(toggled_on)
		Format.RAW:
			dialog.set_format_raw(toggled_on)
		Format.PNG:
			dialog.set_format_png(toggled_on)
		Format.BMP:
			dialog.set_format_bmp(toggled_on)
