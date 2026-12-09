extends SteppingSpinBox

@export var limiter_min: SteppingSpinBox
@export var limiter_max: SteppingSpinBox
@export var preview: SpriteDisplay


func _ready() -> void:
	max_value = 0
	limiter_min.value_changed.connect(on_min_changed)
	limiter_max.value_changed.connect(on_max_changed)
	preview.sprite_block_set.connect(on_sprite_block_set)


func _value_changed(new_value: float) -> void:
	preview.set_sprite(new_value)


func on_min_changed(new_value: float) -> void:
	min_value = new_value


func on_max_changed(new_value: float) -> void:
	max_value = new_value


func on_sprite_block_set(block: BinSpriteBlock) -> void:
	max_value = block.get_sprite_count() - 1
	preview.set_sprite(value)
