class_name ZoomablePreview extends PanelContainer

signal zoom_changed

@export var disable_zoom: bool = false
@export var transform: PreviewTransform

var panning: bool = false
var accum: Vector2
var has_mouse: bool = false


func _ready() -> void:
	set_focus_mode(Control.FOCUS_CLICK)
	mouse_entered.connect(on_mouse_entered)
	mouse_exited.connect(on_mouse_exited)
	
	transform = get_child(0)


func _process(_delta: float) -> void:
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	
	#if not has_mouse:
	#	return
	
	if Input.is_action_just_pressed("preview_pan"):
		grab_focus.call_deferred()
		panning = true
		mouse_default_cursor_shape = Control.CURSOR_DRAG
		return

	if Input.is_action_just_released("preview_pan"):
		panning = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		return
	
	if Input.is_action_just_pressed("preview_zoom_in") and event.is_pressed():
		grab_focus.call_deferred()
		transform.zoom_in()
		zoom_changed.emit(transform.scale.x)
		print("Zoom in call")
		return
	
	if Input.is_action_just_pressed("preview_zoom_out") and event.is_pressed():
		grab_focus.call_deferred()
		transform.zoom_out()
		zoom_changed.emit(transform.scale.x)
		return
	
	if event is InputEventMouseMotion:
		if not handle_pan_drag(event):
			mouse_motion(event as InputEventMouseMotion)
			
	elif event is InputEventMouseButton:
		mouse_button(event as InputEventMouseButton)
	
	elif event is InputEventKey:
		keyboard(event as InputEventKey)


func on_mouse_entered() -> void:
	has_mouse = true


func on_mouse_exited() -> void:
	has_mouse = false


func handle_pan_drag(event: InputEventMouseMotion) -> bool:
	if panning:
		transform.position += event.relative
		return true
	
	return false


func mouse_button(_event: InputEventMouseButton) -> void:
	pass


func mouse_motion(_event: InputEventMouseMotion) -> void:
	pass


func keyboard(_event: InputEventKey) -> void:
	pass
