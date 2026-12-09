extends LineEdit

@export var dialog: SpriteExportDialog


func _ready() -> void:
	text_changed.connect(on_text_changed)


func on_text_changed(new_text: String) -> void:
	dialog.set_file_name_prefix(new_text)
