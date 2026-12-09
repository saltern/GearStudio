class_name SpriteExportDialog extends BasicDialog

signal session_set
signal sprite_block_set

signal sprite_from_set
signal sprite_to_set
signal sprite_reindex_set
signal sprite_flip_h_set
signal sprite_flip_v_set

signal palette_include_set
signal palette_index_set
signal palette_alpha_mode_set
signal palette_reindex_set

signal format_bin_set
signal format_ubin_set
signal format_raw_set
signal format_png_set
signal format_bmp_set

signal file_name_from_zero_set
signal file_name_padding_set

signal sprite_exported


enum AlphaMode {
	NO_CHANGE,
	DOUBLE,
	HALVE,
	OPAQUE,
}

@export var preview		: SpriteDisplay
@export var file_dialog	: FileDialog

var editor				: SpriteEditor
var session				: Session
var object				: BinObject
var block				: BinSpriteBlock

var from				: int = 0
var to					: int = 0

var sprite_reindex		: bool = false
var sprite_flip_h		: bool = false
var sprite_flip_v		: bool = false

var palette_include		: bool = false
var palette_index		: int = 0
var palette_alpha_mode	: AlphaMode = AlphaMode.NO_CHANGE
var palette_reindex		: bool = false

var format_bin			: bool = false
var format_ubin			: bool = false
var format_raw			: bool = false
var format_png			: bool = false
var format_bmp			: bool = false

var file_name_prefix	: String = "sprite_"
var file_name_from_zero	: bool = false
var file_name_padding	: bool = false

var fallback_palette	: PackedByteArray
var invisible_palette	: PackedByteArray

var task_count			: int = 0
var padding_size		: int = 0


func _enter_tree() -> void:
	GlobalSignals.sprite_exporter_opened.connect(open)
	file_dialog.dir_selected.connect(export_sprites_to)
	sprite_exported.connect(on_sprite_exported)


func _ready() -> void:
	for i: int in 0x100:
		fallback_palette.append_array([i, i, i, 0xFF])
	
	invisible_palette.resize(BinSprite.CLUT_SIZE_8_FULL)
	invisible_palette.fill(0x00)


func open(new_editor: SpriteEditor) -> void:
	editor = new_editor
	session = editor.session
	object = editor.object
	
	if object is BinScriptable:
		block = object.sprites
	elif object is BinSpriteBlock:
		block = object
	
	preview.set_sprite_block(block)
	
	set_palette_override()
	session_set.emit(session, object)
	sprite_block_set.emit(block)
	show()


func has_palettes() -> bool:
	if object is BinScriptable:
		return object.has_palettes()
	
	return false


func set_palette_override(index: int = 0) -> void:
	if !palette_include:
		preview.set_palette_override(fallback_palette)
		return
	
	if has_palettes():
		preview.set_palette_override(object.get_palette_array(index))
	else:
		preview.set_palette_override()


func set_from(value: int) -> void:
	from = value
	sprite_from_set.emit(value)


func set_to(value: int) -> void:
	to = value
	sprite_to_set.emit(value)


func set_sprite_reindex(enabled: bool) -> void:
	sprite_reindex = enabled
	preview.set_reindex_pixels(enabled)
	sprite_reindex_set.emit(enabled)


func set_sprite_flip_h(enabled: bool) -> void:
	sprite_flip_h = enabled
	preview.flip_h = enabled
	sprite_flip_h_set.emit(enabled)


func set_sprite_flip_v(enabled: bool) -> void:
	sprite_flip_v = enabled
	preview.flip_v = enabled
	sprite_flip_v_set.emit(enabled)


func set_palette_include(enabled: bool) -> void:
	palette_include = enabled
	set_palette_override(palette_index)
	palette_include_set.emit(enabled)


func set_palette_index(value: int) -> void:
	palette_index = value
	set_palette_override(value)
	palette_index_set.emit(value)


func set_palette_alpha_mode(value: AlphaMode) -> void:
	palette_alpha_mode = value
	
	match palette_alpha_mode:
		AlphaMode.NO_CHANGE:
			preview.set_alpha_double(false)
			preview.set_alpha_halve(false)
			preview.set_alpha_opaque(false)
		
		AlphaMode.DOUBLE:
			preview.set_alpha_double(true)
			preview.set_alpha_halve(false)
			preview.set_alpha_opaque(false)
		
		AlphaMode.HALVE:
			preview.set_alpha_double(false)
			preview.set_alpha_halve(true)
			preview.set_alpha_opaque(false)
		
		AlphaMode.OPAQUE:
			preview.set_alpha_double(false)
			preview.set_alpha_halve(false)
			preview.set_alpha_opaque(true)
	
	palette_alpha_mode_set.emit(value)


func set_palette_reindex(enabled: bool) -> void:
	palette_reindex = enabled
	preview.set_reindex_palette(enabled)
	palette_reindex_set.emit(enabled)


func set_format_bin(enabled: bool) -> void:
	format_bin = enabled
	format_bin_set.emit(enabled)


func set_format_ubin(enabled: bool) -> void:
	format_ubin = enabled
	format_ubin_set.emit(enabled)


func set_format_raw(enabled: bool) -> void:
	format_raw = enabled
	format_raw_set.emit(enabled)


func set_format_png(enabled: bool) -> void:
	format_png = enabled
	format_png_set.emit(enabled)


func set_format_bmp(enabled: bool) -> void:
	format_bmp = enabled
	format_bmp_set.emit(enabled)


func set_file_name_prefix(new_prefix: String) -> void:
	file_name_prefix = new_prefix


func set_file_name_from_zero(enabled: bool) -> void:
	file_name_from_zero = enabled
	file_name_from_zero_set.emit(enabled)


func set_file_name_padding(enabled: bool) -> void:
	file_name_padding = enabled
	file_name_padding_set.emit(enabled)


func export_sprites_to(path: String) -> void:
	task_count = to - from + 1
	padding_size = ("%d" % task_count).length()
	
	GlobalSignals.progress_show("Exporting sprites...", task_count)
	
	var processed_sprites: Array[BinSprite] = []
	processed_sprites.resize(task_count)

	WorkerThreadPool.add_group_task(
		export_sprite.bind(path), task_count
	)


func export_sprite(i: int, save_to: String) -> void:
	var index: int = from + i
	var sprite: BinSprite = block.get_sprite(index)
	
	var palette: PackedByteArray
	
	if palette_include:
		if has_palettes():
			palette = object.get_palette_array(palette_index)
		elif sprite.has_palette():
			palette = sprite.palette
		else:
			palette = invisible_palette
	else:
		palette = fallback_palette
	
	var file_name_number: int
	var file_name: String
	
	if file_name_from_zero:
		file_name_number = i
	else:
		file_name_number = index
	
	if file_name_padding:
		file_name = "%s%0*d" % [file_name_prefix, padding_size, file_name_number]
	else:
		file_name = "%s%d" % [file_name_prefix, file_name_number]
	
	var path: String = save_to + "/" + file_name
	
	if format_bin:
		var data: PackedByteArray = sprite.serialize()
		
		var file: FileAccess = FileAccess.open(path + ".bin", FileAccess.WRITE)
		file.store_buffer(data)
		file.close()
	
	if format_ubin:
		var old_mode: BinSprite.Mode = sprite.mode
		sprite.mode = BinSprite.Mode.RAW
		var data: PackedByteArray = sprite.serialize()
		sprite.mode = old_mode
		
		var file: FileAccess = FileAccess.open(path + "_u.bin", FileAccess.WRITE)
		file.store_buffer(data)
		file.close()
	
	if format_raw:
		SpriteExporter.make_raw(
			path + "-W-%d-H-%d.raw" % [sprite.width, sprite.height],
			sprite.pixels, sprite.width, sprite.height, sprite_reindex,
			sprite_flip_h, sprite_flip_v
		)
	
	if format_png:
		SpriteExporter.make_png(
			path + ".png",
			sprite.pixels, sprite.width, sprite.height, sprite.bit_depth,
			palette, palette_alpha_mode, palette_reindex, sprite_reindex,
			sprite_flip_h, sprite_flip_v
		)
	
	if format_bmp:
		SpriteExporter.make_bmp(
			path + ".bmp",
			sprite.pixels, sprite.width, sprite.height, sprite.bit_depth,
			palette, palette_reindex, sprite_reindex, sprite_flip_h, sprite_flip_v
		)
	
	var group_id: int = WorkerThreadPool.get_caller_group_id()
	sprite_exported.emit.call_deferred(group_id)
	

func on_sprite_exported(group_id: int) -> void:
	GlobalSignals.progress_advance()
	task_count -= 1
	
	if task_count != 0:
		return
	
	task_count = -1
	
	WorkerThreadPool.wait_for_group_task_completion(group_id)
	GlobalSignals.progress_finish()
