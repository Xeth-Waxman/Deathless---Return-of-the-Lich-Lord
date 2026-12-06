extends GutTest
## The player's controls in the fight scene: select, right-click to move, pause.
## These drive the real game scene with simulated clicks and key presses.

const MAIN_SCENE: PackedScene = preload("res://game/main.tscn")


func _open_fight() -> Node3D:
	var main: Node3D = MAIN_SCENE.instantiate()
	main.set("playthrough_seed", 1)
	add_child_autofree(main)
	# Every fight opens paused; most checks here want time running.
	_battle(main).set_paused(false)
	return main


func _camera(main: Node3D) -> IsoCamera:
	return main.get_node("Camera")


func _battle(main: Node3D) -> Battle:
	return main.get("_battle")


func _click(main: Node3D, button: MouseButton, at: Vector2) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = button
	click.pressed = true
	click.position = at
	main.call("_unhandled_input", click)


func _screen_point(main: Node3D, ground: Vector2) -> Vector2:
	return _camera(main).unproject_position(Vector3(ground.x, 0.0, ground.y))


func _body_point(main: Node3D, id: String) -> Vector2:
	var member: Combatant = _battle(main).combatant(id)
	return _camera(main).unproject_position(Vector3(member.position.x, 0.9, member.position.y))


func test_the_fight_opens_paused() -> void:
	var main: Node3D = MAIN_SCENE.instantiate()
	main.set("playthrough_seed", 1)
	add_child_autofree(main)
	assert_true(_battle(main).is_paused())
	main.call("_process", 0.5)
	assert_eq(_battle(main).clock.total_ticks(), 0, "No time passes until the player unpauses.")
	assert_true((main.get_node("Hud/PauseLabel") as Label).visible, "The screen says it is paused.")


func test_the_fight_opens_with_the_necromancer_selected() -> void:
	var main: Node3D = _open_fight()
	assert_eq(main.get("_selected_id"), "necromancer")


func test_left_clicking_a_companion_selects_them() -> void:
	var main: Node3D = _open_fight()
	_click(main, MOUSE_BUTTON_LEFT, _body_point(main, "apostate"))
	assert_eq(main.get("_selected_id"), "apostate")


func test_left_clicking_an_enemy_does_not_select_it() -> void:
	var main: Node3D = _open_fight()
	_click(main, MOUSE_BUTTON_LEFT, _body_point(main, "brute"))
	assert_ne(main.get("_selected_id"), "brute")


func test_left_clicking_empty_floor_keeps_the_current_selection() -> void:
	var main: Node3D = _open_fight()
	_click(main, MOUSE_BUTTON_LEFT, _body_point(main, "thrall"))
	_click(main, MOUSE_BUTTON_LEFT, _screen_point(main, Vector2(0.0, 6.0)))
	assert_eq(main.get("_selected_id"), "thrall")


func test_right_clicking_the_floor_sends_the_selected_character_there() -> void:
	var main: Node3D = _open_fight()
	var spot := Vector2(6.0, 2.0)
	_click(main, MOUSE_BUTTON_RIGHT, _screen_point(main, spot))
	var necromancer: Combatant = _battle(main).combatant("necromancer")
	assert_true(necromancer.is_moving())
	assert_almost_eq(necromancer.destination().distance_to(spot), 0.0, 0.05)


func test_right_clicking_moves_only_the_selected_character() -> void:
	var main: Node3D = _open_fight()
	_click(main, MOUSE_BUTTON_LEFT, _body_point(main, "thrall"))
	_click(main, MOUSE_BUTTON_RIGHT, _screen_point(main, Vector2(6.0, 2.0)))
	assert_true(_battle(main).combatant("thrall").is_moving())
	assert_false(_battle(main).combatant("necromancer").is_moving())


func test_pressing_space_pauses_the_fight_and_pressing_it_again_resumes() -> void:
	var main: Node3D = _open_fight()
	var space := InputEventAction.new()
	space.action = "pause_toggle"
	space.pressed = true
	main.call("_unhandled_input", space)
	assert_true(_battle(main).is_paused())
	main.call("_unhandled_input", space)
	assert_false(_battle(main).is_paused())


func test_space_is_the_pause_key() -> void:
	var keys: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events("pause_toggle"):
		var key_event := event as InputEventKey
		if key_event != null:
			keys.append(key_event.physical_keycode)
	assert_has(keys, KEY_SPACE)


func test_a_walking_character_is_drawn_gliding_between_steps_instead_of_jumping() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var walker: Combatant = _battle(main).combatant("necromancer")
	var view: CharacterView = main.get_node("necromancer")
	_battle(main).order_move("necromancer", Vector2(6.0, 0.0))
	var before: Vector2 = walker.position
	# Real time worth one and a half rules steps passes in one frame.
	main.call("_process", TurnClock.SECONDS_PER_TICK * 1.5)
	var drawn := Vector2(view.position.x, view.position.z)
	assert_ne(walker.position, before, "The rules took a step.")
	assert_almost_eq(drawn.distance_to(before.lerp(walker.position, 0.5)), 0.0, 0.0001,
		"Drawn half-way through the step, not at its end.")


func test_pausing_does_not_make_walking_characters_twitch() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var view: CharacterView = main.get_node("necromancer")
	_battle(main).order_move("necromancer", Vector2(6.0, 0.0))
	main.call("_process", TurnClock.SECONDS_PER_TICK * 1.5)
	var drawn_before := view.position
	var space := InputEventAction.new()
	space.action = "pause_toggle"
	space.pressed = true
	main.call("_unhandled_input", space)
	main.call("_process", 0.5)
	assert_eq(view.position, drawn_before)


func test_right_clicking_an_enemy_sends_the_selected_character_to_attack_it() -> void:
	var main: Node3D = _open_fight()
	_click(main, MOUSE_BUTTON_RIGHT, _body_point(main, "brute"))
	assert_eq(_battle(main).combatant("necromancer").target_id, "brute")


func test_right_clicking_an_enemy_hidden_behind_a_block_attacks_it() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var brute: Combatant = _battle(main).combatant("brute")
	# Just behind the first block in the room, as the camera sees it.
	var layout: BattleSetup = BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))
	var footprint: Rect2 = layout.obstacles[0]
	brute.position = Vector2(footprint.get_center().x, footprint.position.y - 0.5)
	var view: CharacterView = main.get_node("brute")
	view.begin_step(brute)
	main.call("_process", 0.0)
	var block := AABB(Vector3(footprint.position.x, 0.0, footprint.position.y),
		Vector3(footprint.size.x, layout.obstacle_heights[0], footprint.size.y))
	var at: Vector2 = _body_point(main, "brute")
	var from: Vector3 = _camera(main).project_ray_origin(at)
	var to: Vector3 = Vector3(brute.position.x, 0.9, brute.position.y)
	assert_true(block.intersects_segment(from, to) != null, "The block stands between camera and brute.")
	_click(main, MOUSE_BUTTON_RIGHT, at)
	assert_eq(_battle(main).combatant("necromancer").target_id, "brute")


func test_a_living_character_hidden_behind_a_wall_shows_as_an_outline_and_a_body_does_not() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var brute: Combatant = _battle(main).combatant("brute")
	var view: CharacterView = main.get_node("brute")
	assert_true(view.shows_outline_through_walls())
	brute.health = 0
	main.call("_process", 0.0)
	assert_true(view.is_shown_dead())
	assert_false(view.shows_outline_through_walls())


func test_an_enemy_no_party_member_can_see_is_not_drawn_and_cannot_be_clicked() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	main.call("_process", 0.0)
	assert_false(_battle(main).seen_by_party("cutpurse"), "The halfling starts hidden.")
	var view: CharacterView = main.get_node("cutpurse")
	assert_false(view.visible)
	_click(main, MOUSE_BUTTON_RIGHT, _body_point(main, "cutpurse"))
	assert_ne(_battle(main).combatant("necromancer").target_id, "cutpurse")


func test_an_enemy_appears_once_a_party_member_can_see_it() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var cutpurse: Combatant = _battle(main).combatant("cutpurse")
	cutpurse.position = Vector2(5.0, 3.0)
	main.call("_process", 0.0)
	assert_true(_battle(main).seen_by_party("cutpurse"))
	assert_true((main.get_node("cutpurse") as CharacterView).visible)


func test_each_character_is_drawn_as_tall_as_they_are() -> void:
	var main: Node3D = _open_fight()
	for id: String in ["brute", "cutpurse"]:
		var view: CharacterView = main.get_node(id)
		var height: float = view.head_point().y - view.foot_point().y
		assert_almost_eq(height, _battle(main).combatant(id).height, 0.001)


func test_heights_are_shown_to_the_player_in_feet_and_inches() -> void:
	assert_eq(CharacterView.feet_and_inches(1.83), "6'0\"")
	assert_eq(CharacterView.feet_and_inches(1.68), "5'6\"")
	assert_eq(CharacterView.feet_and_inches(2.29), "7'6\"")


func test_a_living_enemy_standing_behind_a_body_can_still_be_right_clicked() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var battle: Battle = _battle(main)
	var bandit: Combatant = battle.combatant("bandit_1")
	var hexer: Combatant = battle.combatant("hexer")
	# The bandit dies in open ground and the hexer stands just behind the body,
	# as the camera sees it.
	bandit.position = Vector2(3.0, -1.0)
	hexer.position = Vector2(2.4, -1.6)
	for id: String in ["bandit_1", "hexer"]:
		(main.get_node(id) as CharacterView).begin_step(battle.combatant(id))
	bandit.health = 0
	main.call("_process", 0.0)
	assert_true((main.get_node("bandit_1") as CharacterView).is_shown_dead())
	assert_true(battle.seen_by_party("hexer"), "The hexer is in plain sight.")
	for height: float in [0.2, 0.9, 1.5]:
		battle.combatant("necromancer").target_id = ""
		var at: Vector2 = _camera(main).unproject_position(
			Vector3(hexer.position.x, height, hexer.position.y))
		_click(main, MOUSE_BUTTON_RIGHT, at)
		assert_eq(battle.combatant("necromancer").target_id, "hexer",
			"Clicked %.1f m up the hexer." % height)


func test_a_character_is_drawn_lying_down_once_dead() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	var brute: Combatant = _battle(main).combatant("brute")
	brute.health = 1
	brute.position = Vector2(5.0, 5.0)
	_battle(main).combatant("thrall").position = Vector2(4.0, 5.0)
	_battle(main).combatant("thrall").attacks[0].damage = 50
	_battle(main).advance(1)
	main.call("_process", 0.0)
	var view: CharacterView = main.get_node("brute")
	assert_false(brute.is_alive())
	assert_true(view.is_shown_dead())


func test_when_the_selected_character_dies_a_living_party_member_is_selected_instead() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	_click(main, MOUSE_BUTTON_LEFT, _body_point(main, "apostate"))
	var apostate: Combatant = _battle(main).combatant("apostate")
	apostate.health = 1
	var brute: Combatant = _battle(main).combatant("brute")
	brute.position = apostate.position + Vector2(1.0, 0.0)
	brute.attacks[0].damage = 50
	_battle(main).advance(1)
	main.call("_process", 0.0)
	assert_false(apostate.is_alive())
	assert_eq(main.get("_selected_id"), "necromancer")


func _press(main: Node3D, action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	main.call("_unhandled_input", press)


func test_every_party_member_starts_the_fight_on_key_1_which_for_the_lich_lord_is_burn_soul() -> void:
	var main: Node3D = _open_fight()
	var battle: Battle = _battle(main)
	for id: String in ["necromancer", "thrall", "apostate"]:
		assert_eq(battle.combatant(id).chosen_attack, 0, id + " starts on key 1.")
	assert_eq(battle.combatant("necromancer").current_attack().attack_name, "Burn Soul")


func test_pressing_2_picks_the_staff_and_pressing_1_picks_burn_soul() -> void:
	var main: Node3D = _open_fight()
	var lich: Combatant = _battle(main).combatant("necromancer")
	_press(main, &"attack_2")
	assert_eq(lich.current_attack().attack_name, "Staff")
	_press(main, &"attack_1")
	assert_eq(lich.current_attack().attack_name, "Burn Soul")


func test_the_number_keys_1_and_2_choose_attacks() -> void:
	for pair: Array in [[&"attack_1", KEY_1], [&"attack_2", KEY_2]]:
		var keys: Array[Key] = []
		for event: InputEvent in InputMap.action_get_events(pair[0]):
			var key_event := event as InputEventKey
			if key_event != null:
				keys.append(key_event.physical_keycode)
		assert_has(keys, pair[1])


func test_the_screen_shows_the_selected_characters_attacks_with_the_chosen_one_marked() -> void:
	var main: Node3D = _open_fight()
	main.set_process(false)
	_press(main, &"attack_2")
	main.call("_process", 0.0)
	var label: Label = main.get_node("Hud/AttackLabel")
	assert_string_contains(label.text, "[ 2: Staff ]")
	assert_string_contains(label.text, "1: Burn Soul")
