extends Control

var point_a: Vector2
var point_b: Vector2


func _draw() -> void:
	var from: Vector2 = Vector2(
		min(point_a.x, point_b.x),
		min(point_a.y, point_b.y),
	)
	
	var to: Vector2 = Vector2(
		max(point_a.x, point_b.x),
		max(point_a.y, point_b.y),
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
