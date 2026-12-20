extends Control

@export var preview: CellEditorPreview


func _ready() -> void:
	preview.drawing_started.connect(on_drawing_started)
	preview.drawing_ended.connect(on_drawing_ended)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var from: Vector2 = Vector2(
		min(preview.point_a.x, preview.point_b.x),
		min(preview.point_a.y, preview.point_b.y),
	)
	
	var to: Vector2 = Vector2(
		max(preview.point_a.x, preview.point_b.x),
		max(preview.point_a.y, preview.point_b.y),
	)
	
	var t: int = Settings.box_thickness
	
	position = from
	size = to - from
	
	# Top
	draw_rect(Rect2(0, 0, size.x, t), Color.WHITE)
	
	# Bottom
	draw_rect(Rect2(0, size.y - t, size.x, t), Color.WHITE)
	
	# Left
	draw_rect(Rect2(0, 0, t, size.y), Color.WHITE)
	
	# Right
	draw_rect(Rect2(size.x - t, 0, t, size.y), Color.WHITE)


func on_drawing_started() -> void:
	set_process(true)
	show()


func on_drawing_ended() -> void:
	set_process(false)
	hide()
