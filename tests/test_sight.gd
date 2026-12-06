extends GutTest
## Sight (game design document, "Sight"): two characters see each other when
## the straight line between their eyes passes over every wall and block in the
## way. Nothing is attacked without being seen.

const Movement = preload("res://tests/test_movement.gd")

const TALL: float = 2.5
const SIX_FEET: float = 1.83
const ORC: float = 2.29
const HALFLING: float = 1.52
const HUMAN: float = 1.83


## A 20 by 20 room with one wall of the given height across the middle, from
## x = -6 to x = 6 and z = -0.5 to z = 0.5.
func _fight(wall_height: float, characters: Array) -> Battle:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 20, "depth": 20, "obstacles": [
			{"x": 0, "z": 0, "width": 12, "depth": 1, "height": wall_height},
		]},
		"characters": characters,
	})
	assert_true(setup.is_valid(), "Test setup should be valid: %s" % [setup.errors])
	return Movement.start(setup)


func _person(id: String, team: String, x: float, z: float, height: float,
		changes: Dictionary = {}) -> Dictionary:
	var entry: Dictionary = Movement.fighter(id, team, x, z, changes)
	entry["height"] = height
	return entry


func _sees(battle: Battle, a: String, b: String) -> bool:
	return battle.can_see(battle.combatant(a), battle.combatant(b))


func test_a_wall_taller_than_both_characters_hides_them_from_each_other() -> void:
	var battle: Battle = _fight(TALL, [_person("a", "party", 0, 3, HUMAN),
		_person("b", "enemy", 0, -3, HUMAN)])
	assert_false(_sees(battle, "a", "b"))
	assert_false(_sees(battle, "b", "a"))


func test_a_wall_lower_than_both_characters_eyes_hides_neither() -> void:
	var battle: Battle = _fight(1.0, [_person("a", "party", 0, 3, HALFLING),
		_person("b", "enemy", 0, -3, HUMAN)])
	assert_true(_sees(battle, "a", "b"))


func test_two_humans_cannot_see_each_other_over_a_six_foot_wall() -> void:
	var battle: Battle = _fight(SIX_FEET, [_person("a", "party", 0, 1, HUMAN),
		_person("b", "enemy", 0, -1, HUMAN)])
	assert_false(_sees(battle, "a", "b"))


func test_an_orc_close_to_a_six_foot_wall_sees_over_it_a_halfling_standing_well_back() -> void:
	var battle: Battle = _fight(SIX_FEET, [_person("orc", "enemy", 0, 1, ORC),
		_person("halfling", "party", 0, -4, HALFLING)])
	assert_true(_sees(battle, "orc", "halfling"))


func test_a_halfling_hugging_a_six_foot_wall_is_hidden_even_from_an_orc_beside_it() -> void:
	var battle: Battle = _fight(SIX_FEET, [_person("orc", "enemy", 0, 1, ORC),
		_person("halfling", "party", 0, -1, HALFLING)])
	assert_false(_sees(battle, "orc", "halfling"))


func test_an_orc_standing_far_back_from_a_six_foot_wall_cannot_see_a_halfling_behind_it() -> void:
	var battle: Battle = _fight(SIX_FEET, [_person("orc", "enemy", 0, 6, ORC),
		_person("halfling", "party", 0, -4, HALFLING)])
	assert_false(_sees(battle, "orc", "halfling"))


func test_sight_always_works_both_ways() -> void:
	var stream := RandomNumberGenerator.new()
	stream.seed = 11
	for trial: int in range(200):
		var a: Vector2 = Vector2(stream.randf_range(-9, 9), stream.randf_range(-9, 9))
		var b: Vector2 = Vector2(stream.randf_range(-9, 9), stream.randf_range(-9, 9))
		var a_eyes: float = stream.randf_range(1.2, 2.2)
		var b_eyes: float = stream.randf_range(1.2, 2.2)
		var blocks: Array[Rect2] = [Rect2(-6, -0.5, 12, 1)]
		var heights: Array[float] = [SIX_FEET]
		assert_eq(Sight.is_clear(a, a_eyes, b, b_eyes, blocks, heights),
			Sight.is_clear(b, b_eyes, a, a_eyes, blocks, heights))


func test_an_attack_cannot_pass_through_a_wall_that_blocks_sight() -> void:
	var battle: Battle = _fight(TALL, [
		_person("shooter", "party", 0, 3, HUMAN, {"speed_per_turn": 0.001, "attack_range": 15}),
		# The spotter sees the foe round the end of the wall, so the shooter can be
		# ordered to attack it.
		_person("spotter", "party", 9, 0, HUMAN, {"speed_per_turn": 0.001}),
		_person("foe", "enemy", 0, -3, HUMAN, {"speed_per_turn": 0.001, "health": 1000}),
	])
	assert_true(battle.order_attack("shooter", "foe"))
	battle.advance(TurnClock.ticks_in_turns(2))
	assert_eq(battle.combatant("foe").health, 1000)
	assert_eq(battle.combatant("shooter").last_attack_tick, -1)


func test_a_character_ordered_to_attack_an_enemy_they_cannot_see_walks_until_they_can_then_attacks() -> void:
	var battle: Battle = _fight(TALL, [
		_person("shooter", "party", 0, 3, HUMAN, {"attack_range": 15}),
		_person("spotter", "party", 9, 0, HUMAN, {"speed_per_turn": 0.001}),
		_person("foe", "enemy", 0, -3, HUMAN, {"speed_per_turn": 0.001, "health": 1000}),
	])
	battle.order_attack("shooter", "foe")
	battle.advance(TurnClock.ticks_in_turns(3))
	assert_lt(battle.combatant("foe").health, 1000)
	assert_true(_sees(battle, "shooter", "foe"))


func test_giving_the_same_attack_order_again_does_not_stop_a_character_walking_to_find_their_target() -> void:
	var battle: Battle = _fight(TALL, [
		_person("shooter", "party", 0, 3, HUMAN, {"attack_range": 15}),
		_person("spotter", "party", 9, 0, HUMAN, {"speed_per_turn": 0.001, "health": 1000}),
		# The foe stands still and shoots the spotter, so it is exactly where it was.
		_person("foe", "enemy", 0, -3, HUMAN, {"speed_per_turn": 0.001, "health": 1000,
			"attack_range": 15}),
	])
	battle.order_attack("shooter", "foe")
	battle.advance(3)
	battle.order_attack("shooter", "foe")
	battle.advance(1)
	assert_eq(battle.combatant("shooter").target_id, "foe")
	assert_true(battle.combatant("shooter").is_moving())
	battle.advance(TurnClock.ticks_in_turns(3))
	assert_lt(battle.combatant("foe").health, 1000)


func test_the_party_cannot_be_ordered_to_attack_an_enemy_none_of_them_can_see() -> void:
	var battle: Battle = _fight(TALL, [_person("hero", "party", 0, 3, HUMAN),
		_person("foe", "enemy", 0, -3, HUMAN)])
	assert_false(battle.order_attack("hero", "foe"))
	assert_eq(battle.combatant("hero").target_id, "")


func test_an_enemy_that_sees_nobody_waits_where_it_is() -> void:
	var battle: Battle = _fight(TALL, [_person("hero", "party", 0, 3, HUMAN),
		_person("foe", "enemy", 0, -3, HUMAN)])
	battle.advance(TurnClock.ticks_in_turns(2))
	assert_eq(battle.combatant("foe").position, Vector2(0, -3))
	assert_eq(battle.combatant("foe").target_id, "")


func test_an_enemy_goes_for_the_nearest_party_member_it_can_see_not_the_nearest_behind_a_wall() -> void:
	var battle: Battle = _fight(TALL, [
		_person("hidden", "party", 0, 1.2, HUMAN, {"speed_per_turn": 0.001}),
		_person("seen", "party", 8, -6, HUMAN, {"speed_per_turn": 0.001}),
		_person("foe", "enemy", 0, -2, HUMAN, {"speed_per_turn": 0.001}),
	])
	battle.advance(1)
	assert_eq(battle.combatant("foe").target_id, "seen")


func test_an_attacker_keeps_following_a_target_that_slips_behind_a_wall() -> void:
	var battle: Battle = _fight(TALL, [
		_person("hero", "party", 0, 3, HUMAN, {"speed_per_turn": 0.001, "health": 1000}),
		_person("foe", "enemy", 2, -3, HUMAN),
	])
	var foe: Combatant = battle.combatant("foe")
	# The foe was chasing the hero, who is now out of sight behind the wall.
	foe.target_id = "hero"
	assert_false(_sees(battle, "foe", "hero"))
	battle.advance(TurnClock.ticks_in_turns(3))
	assert_eq(foe.target_id, "hero", "It did not give up.")
	assert_lt(battle.combatant("hero").health, 1000, "It went round the wall and struck.")


func test_a_party_member_follows_an_enemy_that_slips_behind_a_wall_and_strikes_only_once_they_see_it_again() -> void:
	var battle: Battle = _fight(TALL, [
		_person("shooter", "party", 8, -3, HUMAN, {"attack_range": 15}),
		_person("foe", "enemy", 3, -3, HUMAN, {"speed_per_turn": 0.001, "health": 1000,
			"attack_range": 0.5}),
	])
	assert_true(battle.order_attack("shooter", "foe"))
	battle.advance(1)
	# The foe ducks behind the wall, out of the whole party's sight.
	battle.combatant("foe").position = Vector2(0, 3)
	var shooter: Combatant = battle.combatant("shooter")
	assert_false(_sees(battle, "shooter", "foe"))
	var health: int = battle.combatant("foe").health
	battle.advance(2)
	assert_eq(battle.combatant("foe").health, health, "No blow lands while it is out of sight.")
	assert_eq(shooter.target_id, "foe")
	assert_true(shooter.is_moving(), "The shooter follows it round the wall.")
	battle.advance(TurnClock.ticks_in_turns(3))
	assert_lt(battle.combatant("foe").health, health, "Seen again, it is struck.")


func test_the_idle_necromancer_does_not_fight_back_against_an_enemy_they_cannot_see() -> void:
	var battle: Battle = _fight(TALL, [
		_person("necromancer", "party", 0, 3, HUMAN, {"attack_range": 15}),
		_person("foe", "enemy", 0, -3, HUMAN, {"speed_per_turn": 0.001}),
	])
	battle.advance(TurnClock.TICKS_PER_TURN)
	assert_eq(battle.combatant("necromancer").target_id, "")


func test_an_idle_companion_does_not_go_after_an_enemy_they_cannot_see() -> void:
	var battle: Battle = _fight(TALL, [
		_person("thrall", "party", 0, 3, HUMAN),
		_person("foe", "enemy", 0, -3, HUMAN, {"speed_per_turn": 0.001}),
	])
	battle.advance(TurnClock.TICKS_PER_TURN)
	assert_eq(battle.combatant("thrall").target_id, "")
	assert_eq(battle.combatant("thrall").position, Vector2(0, 3))


func test_every_obstacle_needs_a_height() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 10, "depth": 10, "obstacles": [{"x": 0, "z": 0, "width": 1, "depth": 1}]},
		"characters": [Movement.fighter("a", "party", 3, 3)],
	})
	assert_false(setup.is_valid())


func test_in_the_first_fight_a_halfling_starts_hidden_behind_the_long_block_and_the_orc_behind_it_is_seen() -> void:
	var layout: BattleSetup = BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))
	for seed: int in range(1, 21):
		var battle: Battle = Battle.start(layout, Movement.body_sizes(), seed)
		assert_false(battle.seen_by_party("cutpurse"), "Seed %d: the halfling is hidden." % seed)
		assert_true(battle.seen_by_party("brute"), "Seed %d: the orc is seen." % seed)
