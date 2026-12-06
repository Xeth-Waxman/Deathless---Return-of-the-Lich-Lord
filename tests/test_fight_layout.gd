extends GutTest
## Races, and the checks every fight layout file must pass.

const Movement = preload("res://tests/test_movement.gd")


func _first_fight() -> BattleSetup:
	return BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))


func _one_character(character: Dictionary) -> BattleSetup:
	return BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": [
			{"x": 3, "z": 3, "width": 2, "depth": 2, "height": 2.0},
		]},
		"characters": [character],
	})


func _hero(changes: Dictionary) -> Dictionary:
	var hero: Dictionary = {"id": "hero", "name": "Hero", "race": "human", "sex": "male",
		"team": "party", "x": 0, "z": 0, "speed_per_turn": 10, "health": 50,
		"attacks": [{"name": "Strike", "damage": 5, "reach": 1.3, "cooldown_turns": 0.3}]}
	hero.merge(changes, true)
	return hero


func test_there_are_four_playable_races_and_five_half_breed_pairings() -> void:
	assert_eq(Races.PLAYABLE.size(), 4)
	assert_eq(Races.HALF_BREEDS.size(), 5)


func test_orcs_and_halflings_cannot_have_half_breed_children() -> void:
	assert_false(Races.is_valid("orc-halfling"))
	assert_false(Races.is_valid("halfling-orc"))


func test_the_first_fight_file_passes_every_check() -> void:
	var setup: BattleSetup = _first_fight()
	assert_true(setup.is_valid(), "Problems: %s" % [setup.errors])


func test_in_the_first_fight_the_necromancer_and_the_thrall_are_human_and_the_apostate_is_an_elf() -> void:
	var races: Dictionary = {}
	for character: BattleSetup.CharacterSetup in _first_fight().characters:
		races[character.id] = character.race
	assert_eq(races.get("necromancer"), "human")
	assert_eq(races.get("apostate"), "elf")
	assert_eq(races.get("thrall"), "human")


func _first_fight_character(id: String) -> BattleSetup.CharacterSetup:
	for character: BattleSetup.CharacterSetup in _first_fight().characters:
		if character.id == id:
			return character
	return null


func _with_attack(changes: Dictionary) -> Dictionary:
	var attack: Dictionary = {"name": "Strike", "damage": 5, "reach": 1.3, "cooldown_turns": 0.3}
	attack.merge(changes, true)
	return _hero({"attacks": [attack]})


func test_the_lich_lord_has_burn_soul_on_key_1_and_a_staff_on_key_2() -> void:
	var lich_lord: BattleSetup.CharacterSetup = _first_fight_character("necromancer")
	assert_eq(lich_lord.attacks.size(), 2)
	assert_eq(lich_lord.attacks[0].attack_name, "Burn Soul")
	assert_eq(lich_lord.attacks[1].attack_name, "Staff")


func test_the_apostates_bolt_reaches_eighteen_metres() -> void:
	var apostate: BattleSetup.CharacterSetup = _first_fight_character("apostate")
	assert_eq(apostate.attacks[0].attack_name, "Bolt")
	assert_almost_eq(apostate.attacks[0].reach, 18.0, 0.0001)


func test_in_the_first_fight_the_lich_lords_burn_soul_hits_harder_than_their_staff() -> void:
	var lich_lord: BattleSetup.CharacterSetup = _first_fight_character("necromancer")
	assert_gt(lich_lord.attacks[0].damage, lich_lord.attacks[1].damage)


func test_burn_soul_takes_half_a_second_to_cast_and_the_staff_strikes_at_once() -> void:
	var lich_lord: BattleSetup.CharacterSetup = _first_fight_character("necromancer")
	assert_almost_eq(lich_lord.attacks[0].cast_ticks * TurnClock.SECONDS_PER_TICK, 0.5, 0.0001)
	assert_eq(lich_lord.attacks[1].cast_ticks, 0)


func test_every_attack_needs_a_name() -> void:
	var attack: Dictionary = {"damage": 5, "reach": 1.3, "cooldown_turns": 0.3}
	assert_false(_one_character(_hero({"attacks": [attack]})).is_valid())
	assert_false(_one_character(_with_attack({"name": ""})).is_valid())


func test_every_character_needs_at_least_one_attack() -> void:
	assert_false(_one_character(_hero({"attacks": []})).is_valid())
	var hero: Dictionary = _hero({})
	hero.erase("attacks")
	assert_false(_one_character(hero).is_valid())


func test_a_cast_time_cannot_be_negative() -> void:
	assert_false(_one_character(_with_attack({"cast_turns": -0.1})).is_valid())


func test_the_first_fight_has_human_half_human_and_other_race_enemies() -> void:
	var enemy_races: Array[String] = []
	for character: BattleSetup.CharacterSetup in _first_fight().characters:
		if character.team == Combatant.Team.ENEMY:
			enemy_races.append(character.race)
	assert_has(enemy_races, "human", "An exact match, to show the full feeding rate.")
	assert_true(enemy_races.any(func(race: String) -> bool:
		return Races.is_half_breed(race) and race.contains("human")),
		"A half-human, to show the partial rate.")
	assert_has(enemy_races, "orc", "An orc, who shares no race with a human, to show the lowest rate.")


## Starting balance targets (game design document, "Starting balance
## targets"): in the first fight the Lich Lord counts as a level 1 human
## necromancer and every enemy as level 1. A melee enemy is one whose attacks
## all reach no further than arm's length; a caster has one that reaches further.
const ARMS_LENGTH: float = 1.5


func test_three_burn_souls_kill_a_level_1_human_melee_enemy_and_two_do_not() -> void:
	var burn_soul: int = int(_burn_soul_damage_and_reach().x)
	var checked: int = 0
	for enemy: BattleSetup.CharacterSetup in _human_enemies(true):
		assert_true(enemy.health <= 3 * burn_soul, enemy.id + " dies to the third.")
		assert_true(enemy.health > 2 * burn_soul, enemy.id + " survives the second.")
		checked += 1
	assert_gt(checked, 0, "The first fight has a human melee enemy.")


func test_two_burn_souls_kill_a_level_1_human_caster_enemy_and_one_does_not() -> void:
	var burn_soul: int = int(_burn_soul_damage_and_reach().x)
	var checked: int = 0
	for enemy: BattleSetup.CharacterSetup in _human_enemies(false):
		assert_true(enemy.health <= 2 * burn_soul, enemy.id + " dies to the second.")
		assert_true(enemy.health > burn_soul, enemy.id + " survives the first.")
		checked += 1
	assert_gt(checked, 0, "The first fight has a human caster enemy.")


func test_burn_soul_reaches_twenty_metres_to_start_with() -> void:
	assert_almost_eq(_burn_soul_damage_and_reach().y, 20.0, 0.0001)


## The first fight's Burn Soul, found by name: x is its damage, y its reach.
func _burn_soul_damage_and_reach() -> Vector2:
	for attack: Attack in _first_fight_character("necromancer").attacks:
		if attack.attack_name == "Burn Soul":
			return Vector2(attack.damage, attack.reach)
	fail_test("The Lich Lord has no Burn Soul.")
	return Vector2.ZERO


func _human_enemies(melee: bool) -> Array[BattleSetup.CharacterSetup]:
	var found: Array[BattleSetup.CharacterSetup] = []
	for character: BattleSetup.CharacterSetup in _first_fight().characters:
		if character.team != Combatant.Team.ENEMY or character.race != "human":
			continue
		var reaches_far: bool = character.attacks.any(func(attack: Attack) -> bool:
			return attack.reach > ARMS_LENGTH)
		if reaches_far != melee:
			found.append(character)
	return found


func test_races_are_shown_to_the_player_by_name() -> void:
	assert_eq(Races.display_name("human"), "Human")
	assert_eq(Races.display_name("human-orc"), "Human-orc half-breed")


func test_a_misspelt_value_in_a_layout_file_is_rejected() -> void:
	var hero: Dictionary = _hero({"speed": 10})
	assert_false(_one_character(hero).is_valid())


func test_an_obstacle_reaching_outside_the_room_is_rejected() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": [
			{"x": 5, "z": 0, "width": 2, "depth": 2, "height": 2.0},
		]},
		"characters": [_hero({})],
	})
	assert_false(setup.is_valid())


func test_a_character_with_an_unknown_race_is_rejected() -> void:
	var setup: BattleSetup = _one_character(_hero({"race": "dragon"}))
	assert_false(setup.is_valid())


func test_a_character_starting_inside_an_obstacle_is_rejected() -> void:
	var setup: BattleSetup = _one_character(_hero({"x": 3, "z": 3}))
	assert_false(setup.is_valid())


func test_a_character_missing_a_value_is_rejected() -> void:
	var hero: Dictionary = _hero({})
	hero.erase("speed_per_turn")
	assert_false(_one_character(hero).is_valid())


func test_every_character_needs_health_and_every_attack_needs_damage_reach_and_time_between_attacks() -> void:
	var hero: Dictionary = _hero({})
	hero.erase("health")
	assert_false(_one_character(hero).is_valid(), "Missing health should be rejected.")
	assert_false(_one_character(_hero({"health": 0})).is_valid(), "Zero health should be rejected.")
	for key: String in ["damage", "reach", "cooldown_turns"]:
		var attack: Dictionary = {"name": "Strike", "damage": 5, "reach": 1.3, "cooldown_turns": 0.3}
		attack.erase(key)
		assert_false(_one_character(_hero({"attacks": [attack]})).is_valid(),
			"Missing %s should be rejected." % key)
		assert_false(_one_character(_with_attack({key: 0})).is_valid(),
			"Zero %s should be rejected." % key)


func test_health_and_damage_must_be_whole_numbers() -> void:
	assert_false(_one_character(_hero({"health": 0.4})).is_valid())
	assert_false(_one_character(_with_attack({"damage": 2.5})).is_valid())
	assert_true(_one_character(_with_attack({"damage": 3})).is_valid())


func test_two_characters_with_the_same_id_are_rejected() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": []},
		"characters": [_hero({}), _hero({"x": 2})],
	})
	assert_false(setup.is_valid())


func test_a_fight_with_errors_in_its_layout_cannot_start() -> void:
	var setup: BattleSetup = _one_character(_hero({"team": "neutral"}))
	assert_null(Movement.start(setup))
	assert_push_error("cannot start")
