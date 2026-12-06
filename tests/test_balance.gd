extends GutTest
## Balance simulations: whole fights from the real fight files, played out by
## the rules with no screen, to check the numbers give the intended result.


func _first_fight() -> Battle:
	return Battle.start(BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT)))


## Plays the fight for up to a minute, re-sending each living party member at
## the nearest living enemy every half turn, as a simple player would.
func _play_simply(battle: Battle) -> void:
	for step: int in range(12 * 2):
		for member: Combatant in battle.combatants():
			if member.team != Combatant.Team.PARTY or not member.is_alive():
				continue
			var nearest: Combatant = null
			for foe: Combatant in battle.combatants():
				if foe.team == Combatant.Team.ENEMY and foe.is_alive() and (nearest == null
						or member.position.distance_to(foe.position)
						< member.position.distance_to(nearest.position)):
					nearest = foe
			if nearest != null:
				battle.order_attack(member.id, nearest.id)
		battle.advance(TurnClock.TICKS_PER_TURN / 2)


func _living(battle: Battle, team: Combatant.Team) -> int:
	var count: int = 0
	for character: Combatant in battle.combatants():
		if character.team == team and character.is_alive():
			count += 1
	return count


func test_a_party_led_simply_with_burn_soul_wins_the_first_fight_with_the_lich_lord_barely_hurt() -> void:
	var battle: Battle = _first_fight()
	battle.choose_attack("necromancer", 1)
	_play_simply(battle)
	assert_eq(_living(battle, Combatant.Team.ENEMY), 0, "Every enemy is dead.")
	var lich_lord: Combatant = battle.combatant("necromancer")
	assert_gte(lich_lord.health, lich_lord.max_health * 3 / 4,
		"The Lich Lord keeps at least three quarters of their health.")
