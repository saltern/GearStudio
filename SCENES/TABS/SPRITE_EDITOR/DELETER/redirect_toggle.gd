extends CheckButton

@export var dialog: SpriteDeleteDialog


func _toggled(toggled_on: bool) -> void:
	dialog.redirect = toggled_on
