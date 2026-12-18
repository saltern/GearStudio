class_name SelectionResizer extends TextureRect

const FULL_SIZE: int = 12
const HALF_SIZE: int = 6

enum Type {
	TOP_LEFT,
	TOP,
	TOP_RIGHT,
	LEFT,
	RIGHT,
	BOTTOM_LEFT,
	BOTTOM,
	BOTTOM_RIGHT,
}

var type: Type
var blocking: bool = false

@onready var editor: CellEditor = owner
@onready var selection: CellEditorSelection = get_parent()


func _ready() -> void:
	type = get_index() as Type
	
	match type:
		Type.TOP_LEFT, Type.BOTTOM_RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		Type.TOP, Type.BOTTOM:
			mouse_default_cursor_shape = Control.CURSOR_VSIZE
		Type.LEFT, Type.RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_HSIZE
		Type.BOTTOM_LEFT, Type.TOP_RIGHT:
			mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE
	
	editor.preview.zoom_changed.connect(on_zoom_changed)
	selection.resizers_outdated.connect(update)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MouseButton.MOUSE_BUTTON_LEFT:
				if event.pressed:
					# Left click ON
					editor.box_selection_change_start()
				else:
					# Left click OFF
					editor.box_selection_change_end()
	
	if event is InputEventMouseMotion:
		if not editor.box_selection_is_changing:
			return
		
		editor.box_selection_resize(type, event.relative * scale)


func on_zoom_changed(factor: float) -> void:
	scale = Vector2.ONE / factor
	update()


func update() -> void:
	match type:
		Type.TOP_LEFT, Type.LEFT, Type.BOTTOM_LEFT:
			position.x = -FULL_SIZE * scale.x
		Type.TOP, Type.BOTTOM:
			position.x = selection.size.x / 2
			position.x -= HALF_SIZE * scale.x
		_:
			position.x = selection.size.x
	
	match type:
		Type.TOP_LEFT, Type.TOP, Type.TOP_RIGHT:
			position.y = -FULL_SIZE * scale.y
		Type.LEFT, Type.RIGHT:
			position.y = selection.size.y / 2
			position.y -= HALF_SIZE * scale.y
		_:
			position.y = selection.size.y

	position.x = round(position.x)
	position.y = round(position.y)
