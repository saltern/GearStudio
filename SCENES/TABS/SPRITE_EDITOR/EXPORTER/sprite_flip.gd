extends CheckButton

enum Mode {
	HORIZONTAL,
	VERTICAL,
}

@export var mode: Mode
@export var dialog: SpriteExportDialog


func _toggled(toggled_on: bool) -> void:
	match mode:
		Mode.HORIZONTAL:
			dialog.set_sprite_flip_h(toggled_on)
		Mode.VERTICAL:
			dialog.set_sprite_flip_v(toggled_on)
