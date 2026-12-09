extends ConfirmationDialog

@export var dialog: SpriteDeleteDialog

@export var summon_button: Button
@export var cannot_delete: AcceptDialog

var editor: SpriteEditor
var sprite_count: int = 0



func _ready() -> void:
	summon_button.pressed.connect(display)
	confirmed.connect(dialog.execute_deletion)
	size = Vector2(0, 0)
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	
	GlobalSignals.sprite_deleter_opened.connect(on_deleter_opened)


func on_deleter_opened(new_editor: SpriteEditor) -> void:
	editor = new_editor
	sprite_count = editor.get_sprite_count()


func display() -> void:
	var delete_count: int = dialog.to - dialog.from + 1
	
	if delete_count >= sprite_count:
		cannot_delete.show()
		return
	
	dialog_text = tr("SPRITE_EDIT_DELETE_CONFIRM_TEXT").format({
		"count": delete_count
	})
	show()
