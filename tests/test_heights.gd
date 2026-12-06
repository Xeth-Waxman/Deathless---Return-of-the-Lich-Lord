extends GutTest
## Heights (game design document, "Height"): every character's height is drawn
## from a bell curve for their race and sex, using the playthrough's seed.

const Movement = preload("res://tests/test_movement.gd")

## One inch, in metres.
const INCH: float = 0.0254


func _sizes() -> BodySizes:
	return Movement.body_sizes()


func _fight(characters: Array, seed: int) -> Battle:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 30, "depth": 30, "obstacles": []},
		"characters": characters,
	})
	assert_true(setup.is_valid(), "Test setup should be valid: %s" % [setup.errors])
	return Battle.start(setup, _sizes(), seed)


func test_the_body_sizes_file_passes_every_check() -> void:
	var sizes: BodySizes = _sizes()
	assert_true(sizes.is_valid(), str(sizes.errors))


func test_a_human_man_is_six_feet_tall_in_the_middle_of_the_curve_and_a_human_woman_five_foot_six() -> void:
	assert_almost_eq(_sizes().middle_height("human", "male"), 72 * INCH, 0.5 * INCH)
	assert_almost_eq(_sizes().middle_height("human", "female"), 66 * INCH, 0.5 * INCH)


func test_an_orc_man_is_seven_foot_six_in_the_middle_and_a_halfling_man_five_foot() -> void:
	assert_almost_eq(_sizes().middle_height("orc", "male"), 90 * INCH, 0.5 * INCH)
	assert_almost_eq(_sizes().middle_height("halfling", "male"), 60 * INCH, 0.5 * INCH)
	assert_almost_eq(_sizes().middle_height("elf", "male"), 70 * INCH, 0.5 * INCH)


func test_a_half_breeds_middle_height_is_halfway_between_their_two_parent_races() -> void:
	var sizes: BodySizes = _sizes()
	for sex: String in Races.SEXES:
		assert_almost_eq(sizes.middle_height("human-orc", sex),
			(sizes.middle_height("human", sex) + sizes.middle_height("orc", sex)) / 2.0, 0.0001)


func test_heights_fall_on_a_bell_curve_around_the_middle() -> void:
	var sizes: BodySizes = _sizes()
	var middle: float = sizes.middle_height("human", "male")
	var stream: RandomNumberGenerator = Battle.height_stream(7, "crowd")
	var total: float = 0.0
	var within_one_spread: int = 0
	var draws: int = 4000
	for draw: int in range(draws):
		var height: float = sizes.draw_height("human", "male", stream)
		total += height
		if absf(height - middle) <= middle * sizes.spread:
			within_one_spread += 1
	assert_almost_eq(total / draws, middle, middle * 0.005, "Centred on the middle.")
	# On a bell curve about 68 in 100 are within one spread of the middle.
	assert_almost_eq(float(within_one_spread) / draws, 0.68, 0.04)


func test_nobody_is_further_from_the_middle_than_three_spreads() -> void:
	var sizes: BodySizes = _sizes()
	var limits: Vector2 = sizes.height_limits("orc", "female")
	var stream: RandomNumberGenerator = Battle.height_stream(3, "crowd")
	for draw: int in range(4000):
		var height: float = sizes.draw_height("orc", "female", stream)
		assert_true(height >= limits.x and height <= limits.y, "%f is within the limits" % height)
	assert_almost_eq(limits.y - sizes.middle_height("orc", "female"),
		sizes.middle_height("orc", "female") * sizes.spread * 3.0, 0.0001)


func test_the_same_seed_always_gives_the_same_heights_and_another_seed_different_ones() -> void:
	var people: Array = [Movement.fighter("a", "party", 0, 0), Movement.fighter("b", "enemy", 3, 0)]
	var first: Battle = _fight(people, 42)
	var again: Battle = _fight(people, 42)
	var other: Battle = _fight(people, 43)
	assert_eq(again.combatant("a").height, first.combatant("a").height)
	assert_eq(again.combatant("b").height, first.combatant("b").height)
	assert_ne(other.combatant("a").height, first.combatant("a").height)


func test_adding_someone_to_a_fight_does_not_change_anyone_elses_height() -> void:
	var alone: Battle = _fight([Movement.fighter("a", "party", 0, 0)], 9)
	var crowded: Battle = _fight([Movement.fighter("z", "enemy", 3, 0),
		Movement.fighter("a", "party", 0, 0)], 9)
	assert_eq(crowded.combatant("a").height, alone.combatant("a").height)


func test_a_height_fixed_in_the_fight_file_is_kept() -> void:
	var battle: Battle = _fight([Movement.fighter("a", "party", 0, 0, {"height": 1.5})], 1)
	assert_eq(battle.combatant("a").height, 1.5)


func test_a_characters_eyes_are_a_little_below_the_top_of_their_head() -> void:
	var battle: Battle = _fight([Movement.fighter("a", "party", 0, 0, {"height": 2.0})], 1)
	var a: Combatant = battle.combatant("a")
	assert_almost_eq(a.eye_height, 2.0 * _sizes().eye_height_share, 0.0001)
	assert_lt(a.eye_height, a.height)


func test_a_fight_saved_and_restored_keeps_everyones_height() -> void:
	var battle: Battle = _fight([Movement.fighter("a", "party", 0, 0)], 5)
	var restored: Battle = Battle.from_dict(battle.to_dict())
	assert_eq(restored.combatant("a").height, battle.combatant("a").height)
	assert_eq(restored.combatant("a").eye_height, battle.combatant("a").eye_height)
	assert_eq(restored.combatant("a").sex, "male")


func test_a_character_must_be_male_or_female() -> void:
	var missing: Dictionary = Movement.fighter("a", "party", 0, 0)
	missing.erase("sex")
	var wrong: Dictionary = Movement.fighter("b", "party", 2, 0, {"sex": "other"})
	for entry: Dictionary in [missing, wrong]:
		var setup: BattleSetup = BattleSetup.parse({
			"room": {"width": 10, "depth": 10, "obstacles": []}, "characters": [entry]})
		assert_false(setup.is_valid(), "%s should be refused" % entry.get("id"))


func test_the_body_sizes_must_give_both_sexes_a_height_for_every_playable_race() -> void:
	var data: Dictionary = ContentFiles.load_json(ContentFiles.BODY_SIZES)
	(data["middle_heights"] as Dictionary).erase("halfling")
	assert_false(BodySizes.parse(data).is_valid(), "A missing race is refused.")
	data = ContentFiles.load_json(ContentFiles.BODY_SIZES)
	(data["middle_heights"]["elf"] as Dictionary).erase("female")
	assert_false(BodySizes.parse(data).is_valid(), "A missing sex is refused.")
