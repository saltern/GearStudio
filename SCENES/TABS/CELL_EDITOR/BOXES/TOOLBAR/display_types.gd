extends MenuButton

@onready var editor: CellEditor = owner


func _ready() -> void:
	editor.boxes_display_toggled.connect(on_boxes_display_toggled)
	
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_HITBOXES")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_HURTBOXES")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_REGIONS")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_COLLISION_EXTENSION")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_SPAWN")
	get_popup().add_check_item("CELL_EDIT_BOXES_TYPES_UNKNOWN")
	
	get_popup().hide_on_checkable_item_selection = false


func on_boxes_display_toggled(toggled_on: bool) -> void:
	disabled = !toggled_on
