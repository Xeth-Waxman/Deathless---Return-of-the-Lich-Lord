extends GutTest
## Moving characters around the fight, and pausing it.


## A fighter's starting entry, with placeholder numbers and one close-up
## attack. changes may set any character value, and also "attack_damage",
## "attack_range" and "attack_cooldown_turns" for that one attack.
static func fighter(id: String, team: String, x: float, z: float,
		changes: Dictionary = {}) -> Dictionary:
	var attack: Dictionary = {"name": "Strike", "damage": 5, "reach": 1.3, "cooldown_turns": 0.3}
	var attack_keys: Dictionary[String, String] = {"attack_damage": "damage",
		"attack_range": "reach", "attack_cooldown_turns": "cooldown_turns"}
	var entry: Dictionary = {"id": id, "name": id.capitalize(), "race": "human", "sex": "male",
		"team": team,
		"x": x, "z": z, "speed_per_turn": 10, "health": 50}
	for key: Variant in changes:
		if attack_keys.has(str(key)):
			attack[attack_keys[str(key)]] = changes[key]
		else:
			entry[key] = changes[key]
	if not entry.has("attacks"):
		entry["attacks"] = [attack]
	return entry


## Starts a fight with the game's body sizes and a fixed seed, so every run of
## the tests gives everyone the same heights.
static func start(setup: BattleSetup) -> Battle:
	return Battle.start(setup, body_sizes(), 1)


static func body_sizes() -> BodySizes:
	return BodySizes.parse(ContentFiles.load_json(ContentFiles.BODY_SIZES))


## A 20 by 20 room with one wall across the middle, from x = -6 to x = 6, and
## one party member on the near side. An enemy on the far side if asked for.
func _battle_with_wall(with_enemy: bool = false) -> Battle:
	var characters: Array = [fighter("hero", "party", 0, 5)]
	if with_enemy:
		characters.append(fighter("foe", "enemy", 0, -5))
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 20, "depth": 20, "obstacles": [
			{"x": 0, "z": 0, "width": 12, "depth": 1, "height": 3.0},
		]},
		"characters": characters,
	})
	assert_true(setup.is_valid(), "Test setup should be valid: %s" % [setup.errors])
	return start(setup)


func test_a_character_ordered_to_a_spot_walks_there_and_stops() -> void:
	var battle: Battle = _battle_with_wall()
	assert_true(battle.order_move("hero", Vector2(5, 7)))
	battle.advance(TurnClock.ticks_in_turns(3))
	var hero: Combatant = battle.combatant("hero")
	assert_almost_eq(hero.position.distance_to(Vector2(5, 7)), 0.0, 0.001)
	assert_false(hero.is_moving())


func test_a_character_walks_their_speed_in_metres_each_turn() -> void:
	var battle: Battle = _battle_with_wall()
	battle.order_move("hero", Vector2(-8, 5))
	battle.advance(TurnClock.ticks_in_turns(1) / 2)
	var hero: Combatant = battle.combatant("hero")
	assert_almost_eq(hero.position.distance_to(Vector2(0, 5)), 5.0, 0.001,
		"Half a turn at 10 metres a turn is 5 metres.")


func test_a_character_walks_around_a_wall_instead_of_through_it() -> void:
	var battle: Battle = _battle_with_wall()
	var wall := Rect2(-6, -0.5, 12, 1)
	battle.order_move("hero", Vector2(0, -5))
	var hero: Combatant = battle.combatant("hero")
	for tick: int in range(TurnClock.ticks_in_turns(4)):
		battle.advance(1)
		assert_false(wall.grow(BattleSetup.BODY_RADIUS - 0.01).has_point(hero.position),
			"Walked into the wall at %s" % hero.position)
	assert_almost_eq(hero.position.distance_to(Vector2(0, -5)), 0.0, 0.001,
		"Should still arrive on the far side.")


func test_ordering_a_spot_inside_a_wall_brings_the_character_as_close_as_they_can_get() -> void:
	var battle: Battle = _battle_with_wall()
	battle.order_move("hero", Vector2(0, 0))
	battle.advance(TurnClock.ticks_in_turns(3))
	var hero: Combatant = battle.combatant("hero")
	assert_true(battle.is_walkable(hero.position))
	assert_lt(hero.position.distance_to(Vector2(0, 0)), 1.5)


func test_ordering_a_spot_walled_off_on_all_sides_brings_the_character_as_close_as_they_can_get() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 20, "depth": 20, "obstacles": [
			{"x": 0, "z": -3, "width": 8, "depth": 1, "height": 3.0},
			{"x": 0, "z": 3, "width": 8, "depth": 1, "height": 3.0},
			{"x": -3.5, "z": 0, "width": 1, "depth": 5, "height": 3.0},
			{"x": 3.5, "z": 0, "width": 1, "depth": 5, "height": 3.0},
		]},
		"characters": [fighter("hero", "party", 0, 7)],
	})
	var battle: Battle = start(setup)
	battle.order_move("hero", Vector2(0, 0))
	battle.advance(TurnClock.ticks_in_turns(2))
	var hero: Combatant = battle.combatant("hero")
	assert_lt(hero.position.distance_to(Vector2(0, 4.5)), 0.6,
		"Should stop just outside the box, nearest the spot clicked.")


func test_a_character_cannot_walk_out_of_the_room() -> void:
	var battle: Battle = _battle_with_wall()
	battle.order_move("hero", Vector2(30, 30))
	battle.advance(TurnClock.ticks_in_turns(4))
	var hero: Combatant = battle.combatant("hero")
	assert_lte(hero.position.x, 10.0 - BattleSetup.BODY_RADIUS)
	assert_lte(hero.position.y, 10.0 - BattleSetup.BODY_RADIUS)


func test_only_the_players_party_takes_orders() -> void:
	var battle: Battle = _battle_with_wall(true)
	assert_false(battle.order_move("foe", Vector2(5, -5)))
	assert_false(battle.combatant("foe").is_moving())


func test_while_the_fight_is_paused_no_time_passes_and_nobody_moves() -> void:
	var battle: Battle = _battle_with_wall()
	battle.order_move("hero", Vector2(5, 7))
	battle.set_paused(true)
	battle.advance(TurnClock.ticks_in_turns(2))
	assert_eq(battle.clock.total_ticks(), 0)
	assert_eq(battle.combatant("hero").position, Vector2(0, 5))


func test_orders_given_while_paused_are_carried_out_after_unpausing() -> void:
	var battle: Battle = _battle_with_wall()
	battle.set_paused(true)
	assert_true(battle.order_move("hero", Vector2(5, 7)))
	battle.set_paused(false)
	battle.advance(TurnClock.ticks_in_turns(3))
	assert_almost_eq(battle.combatant("hero").position.distance_to(Vector2(5, 7)), 0.0, 0.001)


func test_a_fight_saved_mid_walk_carries_on_exactly_the_same_after_restoring() -> void:
	var battle: Battle = _battle_with_wall()
	battle.order_move("hero", Vector2(0, -5))
	battle.advance(7)
	var restored: Battle = Battle.from_dict(battle.to_dict())
	assert_not_null(restored)
	battle.advance(13)
	restored.advance(13)
	assert_eq(restored.clock.total_ticks(), battle.clock.total_ticks())
	assert_eq(restored.combatant("hero").position, battle.combatant("hero").position)
	assert_eq(restored.combatant("hero").path, battle.combatant("hero").path)
