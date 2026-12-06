class_name IsoCamera
extends Camera3D
## The fixed-angle isometric camera. It never rotates; the player can only
## pan it across the ground (W, A, S, D) and zoom it in and out (mouse wheel,
## trackpad scroll or pinch). This is presentation only, not a game rule.

## How far the camera looks down from the horizontal. Lower is flatter.
@export var pitch_degrees: float = 30.0
## The fixed compass angle the camera looks from (45 looks in from a corner).
@export var yaw_degrees: float = 45.0
## How far the camera sits from the point it looks at. With an orthographic
## camera this does not change how big things look; it only keeps the room in
## front of the camera.
@export var distance: float = 40.0
## How much of the world fits on screen, top to bottom, when fully zoomed out.
@export var widest_view: float = 18.0
## The same, fully zoomed in: half the widest view, so things look twice as big.
@export var closest_view: float = 9.0
## How much one wheel notch zooms.
@export var zoom_step: float = 1.15
## How fast panning moves, in screen-heights per second.
@export var pan_screens_per_second: float = 0.6
## Half the width of the room, from its middle to a wall.
@export var pan_limit: float = 10.0
## How much of the view, as a share of the screen height, must stay over the
## room when panned to an edge. Zoomed out there is little room to pan; zoomed
## in the player can pan right up to the walls.
@export var edge_margin: float = 0.35
## How strongly a two-finger trackpad scroll zooms.
@export var trackpad_zoom_strength: float = 0.5
## How quickly the view catches up with a zoom (higher is snappier).
@export var zoom_smoothing: float = 12.0

var _focus: Vector3 = Vector3.ZERO
var _target_view: float = 18.0


func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	_target_view = widest_view
	size = widest_view
	_place()


func _process(delta: float) -> void:
	var input: Vector2 = Input.get_vector(
		"camera_pan_left", "camera_pan_right", "camera_pan_up", "camera_pan_down")
	if input != Vector2.ZERO:
		pan(input, delta)
	if not is_equal_approx(size, _target_view):
		size = lerpf(size, _target_view, clampf(zoom_smoothing * delta, 0.0, 1.0))
		if absf(size - _target_view) < 0.01:
			size = _target_view
		_keep_focus_over_room()
		_place()


func _unhandled_input(event: InputEvent) -> void:
	var wheel := event as InputEventMouseButton
	if wheel != null and wheel.pressed:
		if wheel.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_in()
		elif wheel.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_out()
		return
	var pinch := event as InputEventMagnifyGesture
	if pinch != null and pinch.factor > 0.0:
		_set_target_view(_target_view / pinch.factor)
		return
	# A two-finger trackpad scroll on a Mac arrives as a pan gesture, not a
	# wheel. Scrolling up zooms in, like the wheel.
	var swipe := event as InputEventPanGesture
	if swipe != null and swipe.delta.y != 0.0:
		_set_target_view(_target_view * pow(zoom_step, swipe.delta.y * trackpad_zoom_strength))


## Moves the view. x is screen right, y is screen down (as with W, A, S, D:
## W gives y = -1). The view moves the same number of screen-heights per second
## at any zoom and in any direction.
func pan(screen_direction: Vector2, delta: float) -> void:
	var yaw: float = deg_to_rad(yaw_degrees)
	var ground_right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var ground_away := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var step: float = pan_screens_per_second * size * delta
	# Ground running away from the camera looks shorter on screen (by the sine
	# of the tilt), so up/down movement is stretched to match left/right.
	var away_stretch: float = 1.0 / sin(deg_to_rad(pitch_degrees))
	_focus += (ground_right * screen_direction.x
		- ground_away * screen_direction.y * away_stretch) * step
	_keep_focus_over_room()
	_place()


## How far the point the camera looks at may move from the middle of the room,
## at the current zoom.
func pan_reach() -> float:
	return maxf(pan_limit - edge_margin * size, 0.0)


func zoom_in() -> void:
	_set_target_view(_target_view / zoom_step)


func zoom_out() -> void:
	_set_target_view(_target_view * zoom_step)


## The view the camera is zooming towards.
func target_view() -> float:
	return _target_view


## The point on the ground the camera is looking at.
func focus() -> Vector3:
	return _focus


func _set_target_view(view: float) -> void:
	_target_view = clampf(view, closest_view, widest_view)


func _keep_focus_over_room() -> void:
	var reach: float = pan_reach()
	_focus.x = clampf(_focus.x, -reach, reach)
	_focus.z = clampf(_focus.z, -reach, reach)


func _place() -> void:
	var pitch: float = deg_to_rad(pitch_degrees)
	var yaw: float = deg_to_rad(yaw_degrees)
	var back := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var eye: Vector3 = _focus + back * distance
	transform = Transform3D(Basis.looking_at(_focus - eye, Vector3.UP), eye)
