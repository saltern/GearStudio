extends Label

@export var dialog: SpriteImportDialog
@export var control_at: SteppingSpinBox
@export var control_from: SteppingSpinBox
@export var control_to: SteppingSpinBox

var file_count: int = 0
var method: SpriteImportDialog.PlacementMethod
var at: int = 0
var from: int = 0
var to: int = 0
var by_filename: bool = false
var manual_range: bool = false


func _ready() -> void:
	dialog.files_set.connect(set_files)
	dialog.placement_method_set.connect(set_method)
	control_at.value_changed.connect(set_at)
	control_from.value_changed.connect(set_from)
	control_to.value_changed.connect(set_to)


func set_files(files: PackedStringArray) -> void:
	file_count = files.size()
	update()


func set_method(new_method: SpriteImportDialog.PlacementMethod) -> void:
	method = new_method
	update()


func set_at(value: int) -> void:
	at = value
	update()


func set_from(value: int) -> void:
	from = value
	update()


func set_to(value: int) -> void:
	to = value
	update()


func update() -> void:
	if file_count == 0:
		return
	
	var m := SpriteImportDialog.PlacementMethod
	
	var sprite_count: int = dialog.block.get_sprite_count()
	
	match method:
		m.APPEND:
			text = tr("SPRITE_EDIT_IMPORT_PLACEMENT_NO_REPLACE").format({
				"total": sprite_count + file_count
			})
		
		m.INSERT:
			var displace_count: int = sprite_count - at
			
			if displace_count == 0:
				text = tr("SPRITE_EDIT_IMPORT_PLACEMENT_NO_DISPLACE").format({
					"total": sprite_count + file_count
				})
			
			else:
				text = tr("SPRITE_EDIT_IMPORT_PLACEMENT_WILL_DISPLACE").format({
					"displace": displace_count,
					"total": sprite_count + file_count
				})
		
		m.REPLACE:
			var replace_count: int = min(
				sprite_count - at, file_count)
			
			if replace_count == 0:
				text = tr("SPRITE_EDIT_IMPORT_PLACEMENT_NO_REPLACE").format({
					"total": sprite_count + file_count
				})
			
			else:
				text = tr("SPRITE_EDIT_IMPORT_PLACEMENT_WILL_REPLACE").format({
					"replace": replace_count,
					"total": sprite_count + file_count - replace_count
				})
