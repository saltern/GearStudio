extends SteppingSpinBox

enum Mode {
	FROM,
	TO,
}

@export var mode: Mode
@export var limiter: SteppingSpinBox
@export var preview: SpriteDisplay
@export var dialog: BasicDialog


func _ready() -> void:
	preview.sprite_block_set.connect(on_sprite_block_set)
	limiter.value_changed.connect(on_limiter_value_changed)
	
	if dialog is SpriteExportDialog:
		GlobalSignals.sprite_exporter_opened.connect(set_editor)
	elif dialog is SpriteDeleteDialog:
		GlobalSignals.sprite_deleter_opened.connect(set_editor)


func _value_changed(new_value: float) -> void:
	match mode:
		Mode.FROM:
			dialog.from = new_value
		Mode.TO:
			dialog.to = new_value


func set_editor(editor: SpriteEditor) -> void:
	value = editor.sprite_index


func on_sprite_block_set(new_block: BinSpriteBlock) -> void:
	max_value = new_block.get_sprite_count() - 1


func on_limiter_value_changed(new_value: float) -> void:
	match mode:
		Mode.FROM:
			if new_value < value:
				value = new_value
		Mode.TO:
			if new_value > value:
				value = new_value
