class_name ZoomablePreview extends PanelContainer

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


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	
	if not has_mouse:
		return
	
	if Input.is_action_just_pressed("preview_pan"):
		grab_focus.call_deferred()
		panning = true
		mouse_default_cursor_shape = Control.CURSOR_DRAG
		return

	if Input.is_action_just_released("preview_pan"):
		panning = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		return
	
	if Input.is_action_just_pressed("preview_zoom_in"):
		grab_focus.call_deferred()
		transform.zoom_in()
		return
	
	if Input.is_action_just_pressed("preview_zoom_out"):
		grab_focus.call_deferred()
		transform.zoom_out()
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


func handle_zoom_pan(event: InputEventMouseButton) -> bool:
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if disable_zoom:
				return false
			
			if event.pressed && event.is_command_or_control_pressed():
				transform.zoom_in()
				get_viewport().set_input_as_handled()
				return true
	
		MOUSE_BUTTON_WHEEL_DOWN:
			if disable_zoom:
				return false
			
			if event.pressed && event.is_command_or_control_pressed():
				transform.zoom_out()
				get_viewport().set_input_as_handled()
				return true
		
		MOUSE_BUTTON_RIGHT:
			if event.pressed:
				panning = true
				return true
			else:
				panning = false
				return true
	
	return false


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
