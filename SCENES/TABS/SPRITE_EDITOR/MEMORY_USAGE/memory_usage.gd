extends BasicDialog

signal sprite_processed

@export var result_this_compressed: Label
@export var result_this_decompressed: Label
@export var result_all: Label

@export var button_this: Button
@export var button_all: Button

@onready var editor: SpriteEditor = owner

var task_count: int = -1
var total_size: int = 0


func _ready() -> void:
	button_this.pressed.connect(calculate_this)
	button_all.pressed.connect(calculate_all)
	sprite_processed.connect(on_sprite_processed)


func calculate_this(show_progress: bool = true) -> void:
	task_count = 1
	WorkerThreadPool.add_task(process_this.bind(show_progress))


func process_this(show_progress: bool = true) -> void:
	if show_progress:
		GlobalSignals.progress_show("Calculating memory usage...", 0)
	
	var this_sprite: BinSprite = editor.get_sprite(editor.sprite_index)
	var decomp_size: int = this_sprite.pixels.size() + 0x10
	var comp_size: int = this_sprite.serialize().size()
	
	result_this_decompressed.set.call_deferred(
		"text", String.humanize_size(decomp_size)
	)
	result_this_compressed.set.call_deferred(
		"text", String.humanize_size(comp_size)
	)
	
	if show_progress:
		GlobalSignals.progress_finish()
	
	WorkerThreadPool.wait_for_task_completion.call_deferred(
		WorkerThreadPool.get_caller_task_id()
	)
	

func calculate_all() -> void:
	calculate_this(false)
	
	total_size = 0
	task_count = editor.get_sprite_count()
	
	GlobalSignals.progress_show(
		"Calculating memory usage...", task_count
	)
	
	var block: BinSpriteBlock = editor.get_sprite_block()
	
	WorkerThreadPool.add_group_task(
		process_sprite.bind(block), task_count,
		Settings.threads_max, Settings.threads_high_priority
	)
	
	
func process_sprite(i: int, block: BinSpriteBlock) -> void:
	var sprite: BinSprite = block.get_sprite(i)
	
	sprite_processed.emit.call_deferred(
		WorkerThreadPool.get_caller_group_id(), sprite.serialize().size()
	)


func on_sprite_processed(group_id: int, bytes: int) -> void:
	task_count -= 1
	total_size += bytes
	GlobalSignals.progress_advance()
	
	if task_count != 0:
		return
	
	task_count = -1
	
	WorkerThreadPool.wait_for_group_task_completion.call_deferred(group_id)
	GlobalSignals.progress_finish()
	
	var text: String = String.humanize_size(total_size)
	result_all.set.call_deferred("text", text)
