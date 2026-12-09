extends BasicDialog

@onready var editor: SpriteEditor = owner


func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)


func on_visibility_changed() -> void:
	if not visible:
		return
	
	if not editor.mode == SpriteEditor.Mode.SCRIPTABLE:
		Status.set_status("<LOC!> The active object has no cells.")
		hide()
		return
