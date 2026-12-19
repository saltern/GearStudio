class_name CellEditorSelection extends Control

signal resizers_outdated

@export var ants: Texture2D

@onready var editor: CellEditor = owner

var anim_cycle: int = 0
var block_edits: bool = true


func _ready() -> void:
	editor.box_selection_updated.connect(update)
	editor.box_display_toggled.connect(set_editable.unbind(1))
	editor.box_editing_toggled.connect(set_editable.unbind(1))
	hide()


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if Engine.get_physics_frames() % 8 == 0:
		anim_cycle = wrapi(anim_cycle - 1, -4, 4)


func _draw() -> void:
	# Top line
	draw_texture_rect_region(
		ants, Rect2(0, 0, size.x, 1), Rect2(anim_cycle, 0, size.x, 1)
	)
	
	# Right
	draw_texture_rect_region(
		ants, Rect2(size.x - 1, 0, 1, size.y), Rect2(anim_cycle, 0, 1, size.y)
	)
	
	# Bottom
	draw_texture_rect_region(
		ants, Rect2(0, size.y - 1, -size.x, 1), Rect2(anim_cycle, 0, size.x, 1)
	)
	
	# Left
	draw_texture_rect_region(
		ants, Rect2(0, 0, 1, -size.y), Rect2(anim_cycle, 0, 1, size.y)
	)


func _gui_input(event: InputEvent) -> void:
	if block_edits:
		return
	
	if event is InputEventMouseMotion:
		if editor.box_selection_is_changing:
			editor.box_selection_move(event.relative)
	
	if event is InputEventMouseButton:
		match event.button_index:
			MouseButton.MOUSE_BUTTON_LEFT:
				if event.pressed:
					editor.box_selection_change_start()
				elif editor.box_selection_is_changing:
					editor.box_selection_change_end()


func update() -> void:
	if editor.box_selection.is_empty():
		hide()
		return
	
	show()
	
	var rect: Rect2 = editor.box_selection_get_rect()
	
	position = rect.position
	size = rect.size

	resizers_outdated.emit()


func set_editable() -> void:
	block_edits = (not editor.box_display) or (not editor.box_editing)
	
	if block_edits:
		hide()
	elif editor.box_selection.size() > 0:
		update()
