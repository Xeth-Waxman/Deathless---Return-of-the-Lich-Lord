extends GutTest
## Fighting: attacks, health, death, and how enemies and idle companions act.

const Movement = preload("res://tests/test_movement.gd")


func _fighter(id: String, team: String, x: float, z: float, changes: Dictionary = {}) -> Dictionary:
	return Movement.fighter(id, team, x, z, changes)


func _battle(characters: Array) -> Battle:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 30, "depth": 30, "obstacles": []},
		"characters": characters,
	})
	assert_true(setup.is_valid(), "Test setup should be valid: %s" % [setup.errors])
	return Movement.start(setup)


func _turns(battle: Battle, turns: float) -> void:
	battle.advance(roundi(turns * TurnClock.TICKS_PER_TURN))


func test_an_attack_takes_the_attackers_damage_from_the_targets_health() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 7}),
		_fighter("foe", "enemy", 1, 0, {"attack_damage": 1, "health": 100}),
	])
	battle.order_attack("hero", "foe")
	battle.advance(1)
	assert_eq(battle.combatant("foe").health, 93)


func test_a_character_attacks_no_faster_than_their_time_between_attacks() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 1, "attack_cooldown_turns": 0.5}),
		_fighter("foe", "enemy", 1, 0, {"attack_damage": 1, "health": 100}),
	])
	battle.order_attack("hero", "foe")
	_turns(battle, 2.0)
	# The first attack lands at once, then one every half turn after it, so two
	# turns hold four attacks; the fifth would land just after.
	assert_eq(battle.combatant("foe").health, 96)
	battle.advance(1)
	assert_eq(battle.combatant("foe").health, 95)


func test_a_character_ordered_to_attack_walks_into_reach_and_then_attacks() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_range": 1.3}),
		_fighter("foe", "enemy", 8, 0, {"speed_per_turn": 0.001, "health": 100, "attack_range": 0.9}),
	])
	battle.order_attack("hero", "foe")
	_turns(battle, 0.5)
	assert_eq(battle.combatant("foe").health, 100, "Still walking over.")
	_turns(battle, 1.0)
	var hero: Combatant = battle.combatant("hero")
	assert_lte(hero.position.distance_to(battle.combatant("foe").position), 1.3)
	assert_lt(battle.combatant("foe").health, 100, "Arrived and attacking.")


func test_a_ranged_attacker_hits_from_a_distance_without_walking_closer() -> void:
	var battle: Battle = _battle([
		_fighter("mage", "party", 0, 0, {"attack_range": 6.0}),
		_fighter("foe", "enemy", 5, 0, {"speed_per_turn": 0.001, "health": 100, "attack_range": 0.9}),
	])
	battle.order_attack("mage", "foe")
	battle.advance(1)
	assert_lt(battle.combatant("foe").health, 100)
	assert_eq(battle.combatant("mage").position, Vector2(0, 0))


func test_a_character_keeps_chasing_a_target_that_moves_away() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"speed_per_turn": 12}),
		_fighter("ally", "party", 2, 0),
		_fighter("foe", "enemy", 3, 0, {"health": 1000, "attack_damage": 1}),
	])
	battle.order_attack("hero", "foe")
	_turns(battle, 0.1)
	battle.order_move("ally", Vector2(-10, 10))
	# The foe follows the nearest party member; the hero keeps after the foe.
	_turns(battle, 3.0)
	var hero: Combatant = battle.combatant("hero")
	var foe: Combatant = battle.combatant("foe")
	assert_lte(hero.position.distance_to(foe.position), hero.current_attack().reach + 0.5)


func test_a_character_whose_health_reaches_zero_dies() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 50}),
		_fighter("foe", "enemy", 1, 0, {"health": 50}),
	])
	battle.order_attack("hero", "foe")
	battle.advance(1)
	var foe: Combatant = battle.combatant("foe")
	assert_eq(foe.health, 0)
	assert_false(foe.is_alive())


func test_every_death_publishes_one_event_saying_who_died_their_race_whether_willing_and_where() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 50}),
		_fighter("foe", "enemy", 1, 0, {"health": 50, "race": "orc"}),
	])
	var heard: Array[DeathEvent] = []
	battle.died.connect(func(event: DeathEvent) -> void: heard.append(event))
	battle.order_attack("hero", "foe")
	_turns(battle, 2.0)
	assert_eq(heard.size(), 1, "Exactly one event, even though time went on.")
	assert_eq(battle.deaths().size(), 1)
	var event: DeathEvent = heard[0]
	assert_eq(event.who_id, "foe")
	assert_eq(event.race, "orc")
	assert_false(event.willing)
	assert_eq(event.where, Vector2(1, 0))


func test_the_dead_do_not_attack_and_their_bodies_stay_where_they_fell_even_when_jostled() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 50}),
		_fighter("foe", "enemy", 1, 0, {"health": 50}),
	])
	battle.order_attack("hero", "foe")
	battle.advance(1)
	var foe: Combatant = battle.combatant("foe")
	var hero_health: int = battle.combatant("hero").health
	# Walk the hero right over the body; a living body would be pushed aside.
	battle.order_move("hero", Vector2(1.2, 0))
	_turns(battle, 2.0)
	assert_eq(foe.position, Vector2(1, 0))
	assert_eq(battle.combatant("hero").health, hero_health, "The dead foe never hit back.")


func test_a_body_cannot_be_attacked() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"attack_damage": 50}),
		_fighter("ally", "party", -1, 0),
		_fighter("foe", "enemy", 1, 0, {"health": 50}),
	])
	battle.order_attack("hero", "foe")
	battle.advance(1)
	assert_false(battle.order_attack("ally", "foe"))


func test_a_dead_party_member_takes_no_orders() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"health": 5}),
		_fighter("foe", "enemy", 1, 0, {"attack_damage": 50}),
	])
	battle.advance(1)
	assert_false(battle.combatant("hero").is_alive())
	assert_false(battle.order_move("hero", Vector2(5, 5)))
	assert_false(battle.order_attack("hero", "foe"))


func test_two_fighters_who_strike_at_the_same_moment_can_kill_each_other() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"health": 5, "attack_damage": 50}),
		_fighter("foe", "enemy", 1, 0, {"health": 5, "attack_damage": 50}),
	])
	battle.advance(1)
	assert_false(battle.combatant("hero").is_alive())
	assert_false(battle.combatant("foe").is_alive())
	assert_eq(battle.deaths().size(), 2)


func test_a_chaser_stops_when_someone_else_kills_their_target() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", -8, 0, {"speed_per_turn": 2}),
		# The killer is the necromancer, who unlike a companion does not go after
		# enemies by themself.
		_fighter("necromancer", "party", 3, 0, {"attack_damage": 50}),
		_fighter("foe", "enemy", 1, 0, {"health": 50, "speed_per_turn": 0.001}),
	])
	battle.order_attack("hero", "foe")
	_turns(battle, 0.1)
	assert_true(battle.combatant("hero").is_moving(), "On the way to the foe.")
	battle.order_attack("necromancer", "foe")
	_turns(battle, 0.2)
	assert_false(battle.combatant("foe").is_alive())
	assert_false(battle.combatant("hero").is_moving())
	assert_eq(battle.combatant("hero").target_id, "")


func test_an_enemy_walks_over_to_the_party_and_attacks() -> void:
	var battle: Battle = _battle([
		# The necromancer, idle, stays put instead of going to meet the enemy.
		_fighter("necromancer", "party", 0, 0, {"health": 100, "attack_damage": 1,
			"attack_range": 0.9}),
		_fighter("foe", "enemy", 10, 0, {"attack_damage": 5}),
	])
	_turns(battle, 0.5)
	assert_eq(battle.combatant("necromancer").health, 100, "Still on the way.")
	_turns(battle, 1.5)
	assert_lte(battle.combatant("foe").position.distance_to(Vector2(0, 0)), 1.3 + 0.01)
	assert_lt(battle.combatant("necromancer").health, 100)


func test_enemies_switch_to_a_party_member_who_has_come_closer() -> void:
	var battle: Battle = _battle([
		_fighter("first", "party", 0, 6, {"health": 1000}),
		_fighter("second", "party", -12, -12, {"health": 1000, "speed_per_turn": 30}),
		_fighter("foe", "enemy", 0, 0, {"speed_per_turn": 0.001}),
	])
	battle.advance(1)
	assert_eq(battle.combatant("foe").target_id, "first")
	battle.order_move("second", Vector2(1, -1))
	_turns(battle, 1.5)
	assert_eq(battle.combatant("foe").target_id, "second")


func test_enemies_go_for_the_nearest_living_member_of_the_party() -> void:
	var battle: Battle = _battle([
		_fighter("far", "party", 0, 10),
		_fighter("near", "party", 0, 3),
		_fighter("foe", "enemy", 0, 0),
	])
	battle.advance(1)
	assert_eq(battle.combatant("foe").target_id, "near")


func test_an_idle_party_member_fights_back_against_an_enemy_in_reach() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"health": 100}),
		_fighter("foe", "enemy", 1, 0, {"health": 100}),
	])
	battle.advance(1)
	assert_eq(battle.combatant("hero").target_id, "foe")
	assert_lt(battle.combatant("foe").health, 100)


func test_the_necromancer_fighting_back_does_not_chase_an_enemy_that_leaves_their_reach() -> void:
	var battle: Battle = _battle([
		_fighter("necromancer", "party", 0, 0, {"health": 1000, "attack_damage": 1}),
		_fighter("foe", "enemy", 1, 0, {"health": 1000}),
		_fighter("bait", "party", -12, 0, {"health": 1000, "speed_per_turn": 0.001}),
	])
	battle.advance(1)
	assert_eq(battle.combatant("necromancer").target_id, "foe")
	# The foe walks off after someone else; the necromancer holds their ground.
	battle.combatant("foe").target_id = "bait"
	battle.combatant("foe").position = Vector2(5, 5)
	battle.advance(1)
	assert_eq(battle.combatant("necromancer").target_id, "")
	assert_eq(battle.combatant("necromancer").position, Vector2(0, 0))


func test_an_idle_companion_goes_after_the_nearest_enemy_they_can_see() -> void:
	var battle: Battle = _battle([
		_fighter("thrall", "party", 0, 0, {"health": 1000}),
		_fighter("near", "enemy", 8, 0, {"health": 1000, "speed_per_turn": 0.001}),
		_fighter("far", "enemy", -12, 0, {"health": 1000, "speed_per_turn": 0.001}),
	])
	battle.advance(1)
	assert_eq(battle.combatant("thrall").target_id, "near")
	_turns(battle, 2.0)
	assert_lt(battle.combatant("near").health, 1000, "They walked over and struck.")


func test_an_idle_companion_moves_on_to_the_next_enemy_once_their_target_dies() -> void:
	var battle: Battle = _battle([
		_fighter("thrall", "party", 0, 0, {"health": 1000, "attack_damage": 50}),
		_fighter("first", "enemy", 1, 0, {"health": 50, "speed_per_turn": 0.001}),
		_fighter("second", "enemy", -8, 0, {"health": 1000, "speed_per_turn": 0.001}),
	])
	_turns(battle, 0.2)
	assert_false(battle.combatant("first").is_alive())
	battle.advance(1)
	assert_eq(battle.combatant("thrall").target_id, "second")


func test_a_companion_walking_somewhere_on_orders_does_not_break_off_to_fight() -> void:
	var battle: Battle = _battle([
		_fighter("thrall", "party", 0, 0, {"health": 1000}),
		_fighter("foe", "enemy", 8, 0, {"health": 1000, "speed_per_turn": 0.001}),
	])
	battle.order_move("thrall", Vector2(-8, 0))
	battle.advance(1)
	assert_eq(battle.combatant("thrall").target_id, "")
	assert_true(battle.combatant("thrall").is_moving())


func test_the_necromancer_walking_somewhere_does_not_stop_to_fight() -> void:
	var battle: Battle = _battle([
		_fighter("necromancer", "party", 0, 0, {"health": 100}),
		_fighter("foe", "enemy", 1, 0, {"health": 100}),
	])
	battle.order_move("necromancer", Vector2(-10, 0))
	battle.advance(1)
	assert_eq(battle.combatant("necromancer").target_id, "")
	assert_eq(battle.combatant("foe").health, 100)


func test_a_party_member_cannot_be_ordered_to_attack_their_own_side() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0),
		_fighter("ally", "party", 1, 0),
	])
	assert_false(battle.order_attack("hero", "ally"))


func test_moving_cancels_an_attack_order() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0),
		_fighter("foe", "enemy", 8, 0),
	])
	battle.order_attack("hero", "foe")
	battle.order_move("hero", Vector2(-5, 0))
	assert_eq(battle.combatant("hero").target_id, "")


func test_living_characters_are_pushed_apart_so_they_barely_overlap_even_in_a_crowd() -> void:
	var battle: Battle = _battle([
		_fighter("one", "party", 0, 0, {"health": 10000, "attack_damage": 1}),
		_fighter("two", "party", 3, 0, {"health": 10000, "attack_damage": 1}),
		_fighter("a", "enemy", -6, -6, {"health": 10000, "attack_damage": 1}),
		_fighter("b", "enemy", 6, -6, {"health": 10000, "attack_damage": 1}),
		_fighter("c", "enemy", -6, 6, {"health": 10000, "attack_damage": 1}),
		_fighter("d", "enemy", 6, 6, {"health": 10000, "attack_damage": 1}),
		_fighter("e", "enemy", 0, -8, {"health": 10000, "attack_damage": 1}),
	])
	battle.order_move("two", Vector2(0.5, 0))
	var closest: float = INF
	var people: Array[Combatant] = battle.combatants()
	for tick: int in range(TurnClock.ticks_in_turns(3)):
		battle.advance(1)
		for a: int in range(people.size()):
			for b: int in range(a + 1, people.size()):
				closest = minf(closest, people[a].position.distance_to(people[b].position))
	# Bodies are 0.8 m across; allow a little give while a crowd settles.
	assert_gte(closest, BattleSetup.BODY_RADIUS * 2.0 - 0.1)


func test_a_fight_saved_mid_battle_carries_on_exactly_the_same_after_restoring() -> void:
	var battle: Battle = _battle([
		_fighter("hero", "party", 0, 0, {"health": 200}),
		_fighter("mage", "party", -3, 0, {"attack_range": 6.0}),
		_fighter("foe", "enemy", 6, 0, {"health": 120}),
		_fighter("brute", "enemy", 6, 3, {"health": 80}),
	])
	battle.order_attack("hero", "foe")
	_turns(battle, 1.3)
	var restored: Battle = Battle.from_dict(battle.to_dict())
	_turns(battle, 4.0)
	_turns(restored, 4.0)
	assert_eq(restored.to_dict(), battle.to_dict())


func test_the_order_characters_are_listed_in_does_not_change_how_a_fight_goes() -> void:
	var hero: Dictionary = _fighter("hero", "party", 0, 0, {"health": 60, "attack_damage": 6})
	var foe: Dictionary = _fighter("foe", "enemy", 3, 0,
		{"health": 60, "attack_damage": 6, "speed_per_turn": 0.001})
	var party_first: Battle = _battle([hero, foe])
	var enemy_first: Battle = _battle([foe, hero])
	party_first.order_attack("hero", "foe")
	enemy_first.order_attack("hero", "foe")
	for tick: int in range(TurnClock.ticks_in_turns(3)):
		party_first.advance(1)
		enemy_first.advance(1)
		assert_eq(party_first.combatant("hero").health, enemy_first.combatant("hero").health,
			"Hero's health differs on tick %d" % tick)
		assert_eq(party_first.combatant("foe").health, enemy_first.combatant("foe").health,
			"Foe's health differs on tick %d" % tick)


func test_an_enemy_that_cannot_reach_its_target_comes_as_close_as_it_can_and_waits() -> void:
	var setup: BattleSetup = BattleSetup.parse({
		"room": {"width": 30, "depth": 30, "obstacles": [
			{"x": 0, "z": -3, "width": 8, "depth": 1, "height": 1.0},
			{"x": 0, "z": 3, "width": 8, "depth": 1, "height": 1.0},
			{"x": -3.5, "z": 0, "width": 1, "depth": 5, "height": 1.0},
			{"x": 3.5, "z": 0, "width": 1, "depth": 5, "height": 1.0},
		]},
		"characters": [
			_fighter("walled_in", "party", 0, 0, {"health": 1000}),
			_fighter("foe", "enemy", 0, 10),
		],
	})
	var battle: Battle = Movement.start(setup)
	_turns(battle, 3.0)
	var foe: Combatant = battle.combatant("foe")
	var resting_place: Vector2 = foe.position
	assert_lt(resting_place.distance_to(Vector2(0, 4.5)), 0.6, "Waits just outside the box.")
	_turns(battle, 2.0)
	assert_eq(foe.position, resting_place, "Stays put instead of wandering.")
	assert_false(foe.is_moving(), "Is not walking a fresh route every tick.")
	assert_eq(battle.combatant("walled_in").health, 1000)


## A Lich Lord with a staff (key 1) and Burn Soul (key 2), facing one foe.
func _lich_lord_battle(foe_changes: Dictionary = {}) -> Battle:
	var staff: Dictionary = {"name": "Staff", "damage": 4, "reach": 1.3, "cooldown_turns": 0.3}
	var burn_soul: Dictionary = {"name": "Burn Soul", "damage": 9, "reach": 6,
		"cooldown_turns": 0.3, "cast_turns": 0.1}
	var foe: Dictionary = _fighter("foe", "enemy", 4, 0,
		{"health": 1000, "speed_per_turn": 0.001, "attack_range": 0.9})
	foe.merge(foe_changes, true)
	return _battle([
		_fighter("lich", "party", 0, 0, {"health": 1000, "attacks": [staff, burn_soul]}),
		foe,
	])


func test_burn_soul_lands_half_a_second_after_the_cast_begins() -> void:
	var battle: Battle = _lich_lord_battle()
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	var cast_ticks: int = roundi(0.5 / TurnClock.SECONDS_PER_TICK)
	battle.advance(cast_ticks)
	assert_eq(battle.combatant("foe").health, 1000, "Still casting.")
	assert_true(battle.combatant("lich").is_casting())
	battle.advance(1)
	assert_eq(battle.combatant("foe").health, 991)


func test_the_character_keeps_using_the_chosen_attack_until_the_target_dies() -> void:
	var battle: Battle = _lich_lord_battle({"health": 27})
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	_turns(battle, 2.0)
	assert_false(battle.combatant("foe").is_alive(), "Three Burn Souls of 9 killed it.")
	assert_eq(battle.combatant("lich").position, Vector2(0, 0), "Never walked up to use the staff.")


func test_picking_another_attack_switches_to_it_on_the_same_target() -> void:
	var battle: Battle = _lich_lord_battle()
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	_turns(battle, 0.5)
	assert_true(battle.choose_attack("lich", 0))
	_turns(battle, 1.0)
	var lich: Combatant = battle.combatant("lich")
	assert_eq(lich.target_id, "foe", "Still after the same foe.")
	assert_lte(lich.position.distance_to(battle.combatant("foe").position), 1.3 + 0.01,
		"Walked up to use the staff.")


func test_being_hit_while_casting_interrupts_the_cast_and_it_begins_again() -> void:
	var calm: Battle = _casting_battle(false)
	var pestered: Battle = _casting_battle(true)
	var calm_lands: int = _first_hit_tick(calm, "target")
	var pestered_lands: int = _first_hit_tick(pestered, "target")
	var lich: Combatant = pestered.combatant("lich")
	var cast_ticks: int = lich.current_attack().cast_ticks
	assert_gte(lich.last_interrupt_tick, 0, "The pest's blow broke the cast.")
	assert_gt(pestered_lands, calm_lands, "The broken cast did not land on time.")
	assert_gte(pestered_lands - lich.last_interrupt_tick, cast_ticks,
		"The new cast took its full time after the interruption.")


## A Lich Lord casting Burn Soul at a far target, with or without a pest beside
## them that strikes every half turn (longer than a cast, so a cast gets through).
func _casting_battle(with_pest: bool) -> Battle:
	var characters: Array = [
		_fighter("lich", "party", 0, 0, {"health": 1000, "attacks": [
			{"name": "Staff", "damage": 4, "reach": 1.3, "cooldown_turns": 0.3},
			{"name": "Burn Soul", "damage": 9, "reach": 6, "cooldown_turns": 0.3, "cast_turns": 0.1},
		]}),
		_fighter("target", "enemy", 4, 0, {"health": 1000, "speed_per_turn": 0.001,
			"attack_range": 0.5}),
	]
	if with_pest:
		characters.append(_fighter("pest", "enemy", 0.9, 0, {"health": 1000,
			"speed_per_turn": 0.001, "attack_damage": 1, "attack_cooldown_turns": 0.5}))
	var battle: Battle = _battle(characters)
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "target")
	return battle


## Advances tick by tick until the named character is first hurt, and returns
## that tick, or -1 if it does not happen within a turn.
func _first_hit_tick(battle: Battle, id: String) -> int:
	for tick: int in range(TurnClock.TICKS_PER_TURN):
		battle.advance(1)
		if battle.combatant(id).health < 1000:
			return battle.clock.total_ticks()
	return -1


func test_ordering_the_same_attack_again_keeps_the_cast_under_way() -> void:
	var battle: Battle = _lich_lord_battle()
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	battle.advance(3)
	var casting_left: int = battle.combatant("lich").casting_left
	assert_gt(casting_left, 0, "The cast is under way.")
	battle.order_attack("lich", "foe")
	assert_eq(battle.combatant("lich").casting_left, casting_left)


func test_a_fight_saved_in_the_middle_of_a_cast_carries_on_exactly_the_same() -> void:
	var battle: Battle = _lich_lord_battle()
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	battle.advance(3)
	assert_true(battle.combatant("lich").is_casting())
	var restored: Battle = Battle.from_dict(battle.to_dict())
	_turns(battle, 2.0)
	_turns(restored, 2.0)
	assert_eq(restored.to_dict(), battle.to_dict())
	assert_lt(restored.combatant("foe").health, 1000)


func test_moving_drops_a_cast() -> void:
	var battle: Battle = _lich_lord_battle()
	battle.choose_attack("lich", 1)
	battle.order_attack("lich", "foe")
	battle.advance(2)
	assert_true(battle.combatant("lich").is_casting())
	battle.order_move("lich", Vector2(-5, 0))
	assert_false(battle.combatant("lich").is_casting())


func test_an_attack_that_is_not_there_cannot_be_picked() -> void:
	var battle: Battle = _lich_lord_battle()
	assert_false(battle.choose_attack("lich", 2))
	assert_false(battle.choose_attack("foe", 0), "Enemies take no orders.")
	assert_eq(battle.combatant("lich").chosen_attack, 0)


func test_a_fight_starts_with_every_character_on_their_first_attack() -> void:
	var battle: Battle = _lich_lord_battle()
	assert_eq(battle.combatant("lich").chosen_attack, 0)
	assert_eq(battle.combatant("lich").current_attack().attack_name, "Staff")
	assert_eq(battle.combatant("foe").chosen_attack, 0)
