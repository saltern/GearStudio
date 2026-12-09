extends Label

@onready var editor: SpriteEditor = owner


func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)


func on_visibility_changed() -> void:
	if not visible:
		return
	
	text = "<LOC!> The following cells use sprite #%s:" % [editor.sprite_index]
