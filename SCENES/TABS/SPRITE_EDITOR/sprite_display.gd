class_name SpriteDisplay extends TextureRect

signal sprite_block_set

@export var standalone: bool = false
@export var pal_helper: PaletteEditorHelper
@export var selection: PaletteSelection
@export var use_true_texture: bool = false

var session: Session
var object: BinObject
var scriptable: BinScriptable
var sprite_block: BinSpriteBlock
var sprite: BinSprite
var cell: BinCell

var reindex_pixels: bool = false
var reindex_palette: bool = false

var force_4bpp: bool = false
var force_8bpp: bool = false

var palette_override: bool = false
var palette: PackedByteArray = []

var shader: ShaderMaterial = material


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if pal_helper:
		pal_helper.sprite_updated.connect(update)
	
	if !standalone:
		session = owner.session
		object = owner.object
		session.palette_changed.connect(load_palette.unbind(1))
		
		if object is BinSpriteBlock:
			sprite_block = object
		if object is BinScriptable:
			sprite_block = object.sprites
	
	if owner is SpriteEditor:
		owner.preview_outdated.connect(update)
		owner.sprite_changed.connect(set_sprite)
		owner.sprite_forced.connect(set_sprite)
		selection.selection_changed.connect(show_selection)
	
	if owner is CellEditor:
		owner.preview_outdated.connect(reload_cell)
		owner.cell_changed.connect(load_cell)
		scriptable = object
	
	set_sprite(0)


func set_sprite_block(new_block: BinSpriteBlock) -> void:
	sprite_block = new_block
	sprite_block_set.emit(sprite_block)


func get_current_palette() -> PackedByteArray:
	if palette_override:
		return palette
	
	if object is BinScriptable && object.has_palettes():
		return session.get_current_palette()
	else:
		if sprite == null:
			return []
		return sprite.palette
	

func set_sprite(index: int) -> void:
	if !sprite_block:
		return
	
	index = clampi(index, 0, sprite_block.get_sprite_count() - 1)
	sprite = sprite_block.get_sprite(index)
	update()


func set_reindex_pixels(enabled: bool) -> void:
	reindex_pixels = enabled
	check_reindex()


func set_reindex_palette(enabled: bool) -> void:
	reindex_palette = enabled
	check_reindex()


func set_depth_4(enabled: bool) -> void:
	force_4bpp = enabled
	
	if enabled:
		force_8bpp = false
	
	check_bpp()


func set_depth_8(enabled: bool) -> void:
	force_8bpp = enabled
	
	if enabled:
		force_4bpp = false
	
	check_bpp()


func set_half_clut(enabled: bool) -> void:
	shader.set_shader_parameter("half_clut", enabled)


func set_alpha_double(enabled: bool) -> void:
	shader.set_shader_parameter("alpha_double", enabled)


func set_alpha_halve(enabled: bool) -> void:
	shader.set_shader_parameter("alpha_halve", enabled)


func set_alpha_opaque(enabled: bool) -> void:
	shader.set_shader_parameter("alpha_opaque", enabled)


func set_palette_override(new_palette: PackedByteArray = []) -> void:
	palette_override = !new_palette.is_empty()
	palette = new_palette
	load_palette()


func set_as_rgb(enabled: bool) -> void:
	shader.set_shader_parameter("as_rgb", enabled)
	update()


func update() -> void:
	if sprite == null:
		return
	
	elif use_true_texture:
		texture = sprite.get_texture_true()
	else:
		texture = sprite.get_texture()
	
	load_palette()
	check_reindex()
	check_bpp()


func load_palette() -> void:
	var this_pal: PackedByteArray = get_current_palette()
	shader.set_shader_parameter("palette", this_pal)
	
	if sprite == null:
		return
	
	var rgb_pal: PackedByteArray
	for i: int in sprite.palette.size() / 4:
		rgb_pal.append(sprite.palette[4 * i])
	
	shader.set_shader_parameter("palette_as_rgb", rgb_pal)


func show_selection(from: int, to: int, hover: int) -> void:
	shader.set_shader_parameter("hover_index", hover)
	shader.set_shader_parameter("selecting_min", from)
	shader.set_shader_parameter("selecting_max", to)


func check_reindex() -> void:
	shader.set_shader_parameter("reindex_palette", reindex_palette)
	
	if use_true_texture:
		shader.set_shader_parameter("reindex_pixels", reindex_pixels)
		return
	
	if sprite.bit_depth == BinSprite.DEPTH_4:
		shader.set_shader_parameter("reindex_pixels", false)
	else:
		shader.set_shader_parameter("reindex_pixels", reindex_pixels)


func check_bpp() -> void:
	shader.set_shader_parameter("force_depth_4", force_4bpp)
	shader.set_shader_parameter("force_depth_8", force_8bpp)
	shader.set_shader_parameter(
		"is_depth_4", sprite.bit_depth == BinSprite.DEPTH_4
	)
	shader.set_shader_parameter(
		"is_depth_8", sprite.bit_depth == BinSprite.DEPTH_8
	)


func load_cell(_index: int, new_cell: BinCell) -> void:
	cell = new_cell
	sprite = scriptable.get_sprite(cell.sprite_index)
	
	var crop_list: Array[CropInfo] = cell.rebuild_sprite(
		scriptable.get_sprite(cell.sprite_index), false
	)
	
	var min_x: int = 0xFFFF
	var min_y: int = 0xFFFF
	
	var width: int = 0
	var height: int = 0
	
	# Get full size
	for crop: CropInfo in crop_list:
		min_x = mini(min_x, crop.x)
		min_y = mini(min_y, crop.y)
		
		width = maxi(width, crop.x + crop.texture.get_width())
		height = maxi(height, crop.y + crop.texture.get_height())
	
	var image: Image = Image.create_empty(
		width - min_x, height - min_y, false, Image.FORMAT_L8
	)
	
	for crop: CropInfo in crop_list:
		var source: Rect2i = Rect2i(
			0, 0, crop.texture.get_width(), crop.texture.get_height()
		)
		
		var target: Vector2i = Vector2i(crop.x - min_x, crop.y - min_y)
		
		image.blit_rect(crop.image, source, target)
		
	texture = ImageTexture.create_from_image(image)
	
	size = Vector2i.ZERO
	position = BinCell.BASE_SPRITE_OFFSET
	position += Vector2(cell.sprite_x_offset, cell.sprite_y_offset)
	position += Vector2(min_x, min_y)
	
	load_palette()
	check_reindex()
	check_bpp()


func reload_cell() -> void:
	load_cell(-1, cell)
