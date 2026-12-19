extends MenuButton

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.box_display_toggled.connect(on_boxes_display_toggled)
	
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_HITBOXES")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_HURTBOXES")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_REGIONS")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_COLLISION_EXTENSION")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_SPAWN")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_UNKNOWN")
	
	get_popup().hide_on_checkable_item_selection = false
	
	get_popup().index_pressed.connect(on_index_pressed)
	
	for i: int in get_popup().item_count:
		get_popup().set_item_checked(i, true)


func on_boxes_display_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on


func on_index_pressed(index: int) -> void:
	var popup: PopupMenu = get_popup()
	popup.set_item_checked(index, !popup.is_item_checked(index))
	
	var value: bool = popup.is_item_checked(index)
	
	match index:
		0:
			editor.box_display_set_type(BinBoxInfo.Type.HITBOX_ALT, value)
			editor.box_display_set_type(BinBoxInfo.Type.HITBOX, value)
		1:
			editor.box_display_set_type(BinBoxInfo.Type.HURTBOX, value)
		2:
			editor.box_display_set_type(BinBoxInfo.Type.REGION_BACK, value)
			editor.box_display_set_type(BinBoxInfo.Type.REGION_FRONT, value)
		3:
			editor.box_display_set_type(BinBoxInfo.Type.COLLISION_EXTEND, value)
		4:
			editor.box_display_set_type(BinBoxInfo.Type.SPECIAL, value)
