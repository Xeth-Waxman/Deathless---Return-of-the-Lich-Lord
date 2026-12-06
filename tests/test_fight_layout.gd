extends GutTest
## Races, and the checks every fight layout file must pass.


func _first_fight() -> BattleSetup:
	return BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))


func _one_character(character: Dictionary) -> BattleSetup:
	return BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": [
			{"x": 3, "z": 3, "width": 2, "depth": 2},
		]},
		"characters": [character],
	})


func _hero(changes: Dictionary) -> Dictionary:
	var hero: Dictionary = {"id": "hero", "name": "Hero", "race": "human",
		"team": "party", "x": 0, "z": 0, "speed_per_turn": 10}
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


func test_in_the_first_fight_the_necromancer_is_human_and_the_apostate_is_an_elf() -> void:
	var races: Dictionary = {}
	for character: BattleSetup.CharacterSetup in _first_fight().characters:
		races[character.id] = character.race
	assert_eq(races.get("necromancer"), "human")
	assert_eq(races.get("apostate"), "elf")
	assert_true(races.has("thrall"), "The Thrall fights in the first fight.")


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


func test_races_are_shown_to_the_player_by_name() -> void:
	assert_eq(Races.display_name("human"), "Human")
	assert_eq(Races.display_name("human-orc"), "Human-orc half-breed")
	assert_eq(Races.display_name("none"), "Undead")


func test_a_misspelt_value_in_a_layout_file_is_rejected() -> void:
	var hero: Dictionary = _hero({"speed": 10})
	assert_false(_one_character(hero).is_valid())


func test_an_obstacle_reaching_outside_the_room_is_rejected() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": [
			{"x": 5, "z": 0, "width": 2, "depth": 2},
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


func test_two_characters_with_the_same_id_are_rejected() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": []},
		"characters": [_hero({}), _hero({"x": 2})],
	})
	assert_false(setup.is_valid())


func test_a_fight_with_errors_in_its_layout_cannot_start() -> void:
	var setup: BattleSetup = _one_character(_hero({"team": "neutral"}))
	assert_null(Battle.start(setup))
	assert_push_error("cannot start")
