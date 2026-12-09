extends CheckButton

@export var dialog: SpriteExportDialog


func _ready() -> void:
	button_pressed = true


func _toggled(toggled_on: bool) -> void:
	dialog.set_palette_include(toggled_on)
