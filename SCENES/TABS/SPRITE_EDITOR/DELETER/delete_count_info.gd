extends Label

@export var range_start: SpinBox
@export var range_end: SpinBox

var sprite_count: int = 0


func _ready() -> void:
	GlobalSignals.sprite_deleter_opened.connect(on_deleter_opened)
	range_start.value_changed.connect(update.unbind(1))
	range_end.value_changed.connect(update.unbind(1))


func on_deleter_opened(editor: SpriteEditor) -> void:
	sprite_count = editor.get_sprite_count()
	update()


func update() -> void:
	var delete_count: int = 1 + range_end.value - range_start.value
	
	if delete_count >= sprite_count:
		text = "SPRITE_EDIT_DELETE_CANT_DELETE_ALL"
	else:
		text = tr("SPRITE_EDIT_DELETE_COUNT").format({
			"count": delete_count
		})
