extends Button

@export var file_dialog: FileDialog


func _pressed() -> void:
	file_dialog.show()
