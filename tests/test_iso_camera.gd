extends GutTest
## The isometric camera: how the player can pan and zoom it. Presentation
## settings, not game rules, but checked so they don't silently break.


func _new_camera() -> IsoCamera:
	var camera := IsoCamera.new()
	add_child_autofree(camera)
	return camera


func test_the_camera_starts_fully_zoomed_out() -> void:
	var camera: IsoCamera = _new_camera()
	assert_almost_eq(camera.size, camera.widest_view, 0.001)


func test_the_camera_cannot_zoom_out_past_its_starting_view() -> void:
	var camera: IsoCamera = _new_camera()
	for i: int in range(20):
		camera.zoom_out()
	assert_almost_eq(camera.target_view(), camera.widest_view, 0.001)


func test_fully_zoomed_in_things_look_twice_as_big_as_fully_zoomed_out() -> void:
	var camera: IsoCamera = _new_camera()
	for i: int in range(50):
		camera.zoom_in()
	assert_almost_eq(camera.target_view(), camera.widest_view / 2.0, 0.001)


func test_the_camera_looks_down_at_twenty_five_degrees() -> void:
	var camera: IsoCamera = _new_camera()
	var looking: Vector3 = -camera.transform.basis.z
	var down_angle: float = rad_to_deg(asin(-looking.y))
	assert_almost_eq(down_angle, 25.0, 0.01)


func test_the_camera_always_looks_at_its_focus_point() -> void:
	var camera: IsoCamera = _new_camera()
	camera.pan(Vector2(0.5, -1.0), 0.5)
	var to_focus: Vector3 = (camera.focus() - camera.transform.origin).normalized()
	assert_almost_eq(to_focus.dot(-camera.transform.basis.z), 1.0, 0.0001)


func test_pressing_w_moves_the_view_up_the_screen() -> void:
	var camera: IsoCamera = _new_camera()
	var up_on_screen: Vector3 = camera.transform.basis.y
	camera.pan(Vector2(0.0, -1.0), 0.5)
	assert_gt(camera.focus().dot(up_on_screen), 0.0)
	assert_almost_eq(camera.focus().dot(camera.transform.basis.x), 0.0, 0.0001,
		"Moving up must not drift sideways.")


func test_pressing_d_moves_the_view_right_along_the_screen() -> void:
	var camera: IsoCamera = _new_camera()
	camera.pan(Vector2(1.0, 0.0), 0.5)
	assert_gt(camera.focus().dot(camera.transform.basis.x), 0.0)
	assert_almost_eq(camera.focus().y, 0.0, 0.0001, "Panning stays on the ground.")


func test_panning_stops_sooner_when_zoomed_out_so_the_view_stays_over_the_room() -> void:
	var camera: IsoCamera = _new_camera()
	for i: int in range(200):
		camera.pan(Vector2(1.0, -1.0), 0.5)
	var reach: float = camera.pan_limit - camera.edge_margin * camera.size
	assert_almost_eq(absf(camera.focus().x), reach, 0.0001)
	assert_almost_eq(absf(camera.focus().z), reach, 0.0001)


func test_zoomed_in_the_view_can_pan_further_than_zoomed_out() -> void:
	var camera: IsoCamera = _new_camera()
	var zoomed_out_reach: float = camera.pan_reach()
	camera.size = camera.closest_view
	assert_gt(camera.pan_reach(), zoomed_out_reach)


func test_panning_moves_the_view_equally_fast_up_and_sideways_on_screen() -> void:
	var up_camera: IsoCamera = _new_camera()
	up_camera.pan(Vector2(0.0, -1.0), 0.01)
	var up_on_screen: float = up_camera.focus().dot(up_camera.transform.basis.y)
	var side_camera: IsoCamera = _new_camera()
	side_camera.pan(Vector2(1.0, 0.0), 0.01)
	var side_on_screen: float = side_camera.focus().dot(side_camera.transform.basis.x)
	assert_gt(up_on_screen, 0.0)
	assert_almost_eq(up_on_screen, side_on_screen, 0.0001)


func test_panning_moves_the_same_share_of_the_screen_at_any_zoom() -> void:
	var wide: IsoCamera = _new_camera()
	wide.pan(Vector2(1.0, 0.0), 0.01)
	var close: IsoCamera = _new_camera()
	close.size = close.closest_view
	close.pan(Vector2(1.0, 0.0), 0.01)
	assert_almost_eq(wide.focus().length() / wide.size,
		close.focus().length() / close.size, 0.0001)


func test_rolling_the_mouse_wheel_up_zooms_in_and_down_zooms_out() -> void:
	var camera: IsoCamera = _new_camera()
	var wheel := InputEventMouseButton.new()
	wheel.pressed = true
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	camera._unhandled_input(wheel)
	var after_up: float = camera.target_view()
	assert_lt(after_up, camera.widest_view)
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	camera._unhandled_input(wheel)
	assert_gt(camera.target_view(), after_up)


func test_two_finger_scrolling_up_on_a_trackpad_zooms_in_and_down_zooms_out() -> void:
	var camera: IsoCamera = _new_camera()
	var swipe := InputEventPanGesture.new()
	swipe.delta = Vector2(0.0, -1.0)
	camera._unhandled_input(swipe)
	var after_up: float = camera.target_view()
	assert_lt(after_up, camera.widest_view)
	swipe.delta = Vector2(0.0, 1.0)
	camera._unhandled_input(swipe)
	assert_gt(camera.target_view(), after_up)


func test_pinching_out_on_a_trackpad_zooms_in() -> void:
	var camera: IsoCamera = _new_camera()
	var pinch := InputEventMagnifyGesture.new()
	pinch.factor = 1.5
	camera._unhandled_input(pinch)
	assert_almost_eq(camera.target_view(), camera.widest_view / 1.5, 0.001)


func test_w_a_s_and_d_are_the_panning_keys() -> void:
	var expected: Dictionary[String, Key] = {
		"camera_pan_up": KEY_W, "camera_pan_left": KEY_A,
		"camera_pan_down": KEY_S, "camera_pan_right": KEY_D,
	}
	for action: String in expected:
		assert_true(InputMap.has_action(action), "Missing action %s" % action)
		var keys: Array[Key] = []
		for event: InputEvent in InputMap.action_get_events(action):
			var key_event := event as InputEventKey
			if key_event != null:
				keys.append(key_event.physical_keycode)
		assert_has(keys, expected[action])
