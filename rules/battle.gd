class_name Battle
extends RefCounted
## One fight: who is in it, where they are, who is attacking whom, and the
## clock it runs on. The visible game calls advance() as real time passes and
## passes on the player's orders; nothing here reads real time or input.

## Published once for every death, as it happens.
signal died(event: DeathEvent)

## A chaser looks for a fresh route once its target has moved this far (metres)
## from where the chaser's current route ends.
const RECHASE_DISTANCE: float = 0.75
## How often enemies look again for the nearest party member: every half turn.
const RETARGET_TICKS: int = TurnClock.TICKS_PER_TURN / 2
## How many times a tick living characters are pushed apart. Several passes
## settle a crowd around one target.
const SEPARATION_PASSES: int = 4

var clock: TurnClock = TurnClock.new()
var _setup: BattleSetup
var _nav: NavGrid
var _combatants: Array[Combatant] = []
var _deaths: Array[DeathEvent] = []
var _paused: bool = false


## Starts a fight from a checked setup. Anyone without a fixed height is given
## one drawn from the body sizes, using the playthrough's seed: the same seed
## always gives the same heights. Returns null if the setup or the body sizes
## have errors.
static func start(setup: BattleSetup, sizes: BodySizes, seed: int) -> Battle:
	var problems: Array[String] = setup.errors.duplicate()
	problems.append_array(sizes.errors)
	for character: BattleSetup.CharacterSetup in setup.characters:
		if character.height <= 0.0 and not sizes.knows(character.race):
			problems.append("no height is known for %s's race" % character.id)
	if not problems.is_empty():
		push_error("Battle cannot start from a setup with errors: %s" % "; ".join(problems))
		return null
	var battle := Battle.new()
	battle._use_setup(setup)
	for character: BattleSetup.CharacterSetup in setup.characters:
		var combatant := Combatant.new()
		combatant.id = character.id
		combatant.display_name = character.display_name
		combatant.race = character.race
		combatant.sex = character.sex
		combatant.height = character.height
		if combatant.height <= 0.0:
			combatant.height = sizes.draw_height(character.race, character.sex,
				height_stream(seed, character.id))
		combatant.eye_height = combatant.height * sizes.eye_height_share
		combatant.team = character.team
		combatant.position = character.position
		combatant.speed_per_turn = character.speed_per_turn
		combatant.max_health = character.health
		combatant.health = character.health
		for attack: Attack in character.attacks:
			combatant.attacks.append(Attack.from_dict(attack.to_dict()))
		battle._combatants.append(combatant)
	return battle


## The random stream for one character's height. Each character has their own,
## made from the playthrough's seed and their id, so adding someone to a fight
## does not change anyone else's height.
static func height_stream(seed: int, id: String) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = hash([seed, "heights", id])
	return stream


func _use_setup(setup: BattleSetup) -> void:
	_setup = setup
	_nav = NavGrid.new(setup.room_width, setup.room_depth, setup.obstacles,
		BattleSetup.BODY_RADIUS)


func setup() -> BattleSetup:
	return _setup


func combatants() -> Array[Combatant]:
	return _combatants


## The combatant with this id, or null if there is none.
func combatant(id: String) -> Combatant:
	for candidate: Combatant in _combatants:
		if candidate.id == id:
			return candidate
	return null


## Every death so far, oldest first.
func deaths() -> Array[DeathEvent]:
	return _deaths


## Whether two living characters can see each other: the line between their
## eyes passes over every block. Sight is always mutual.
func can_see(viewer: Combatant, seen: Combatant) -> bool:
	if not viewer.is_alive() or not seen.is_alive():
		return false
	return Sight.is_clear(viewer.position, viewer.eye_height, seen.position, seen.eye_height,
		_setup.obstacles, _setup.obstacle_heights)


## Whether any living member of the party can see this character. The player
## sees what any of the party sees, though each character acts only on what
## they see themself.
func seen_by_party(id: String) -> bool:
	var seen: Combatant = combatant(id)
	if seen == null:
		return false
	for member: Combatant in _combatants:
		if member.team == Combatant.Team.PARTY and can_see(member, seen):
			return true
	return false


func is_walkable(point: Vector2) -> bool:
	return _nav.is_walkable(point)


func is_paused() -> bool:
	return _paused


## While paused no time passes and nobody moves, but orders are still taken.
func set_paused(paused: bool) -> void:
	_paused = paused


## Sends a living party member towards a spot on the ground, walking around
## obstacles. A spot that cannot be stood on or reached sends them as close as
## they can get. Moving cancels any attack. Returns whether the order was taken.
func order_move(id: String, target: Vector2) -> bool:
	var mover: Combatant = combatant(id)
	if mover == null or mover.team != Combatant.Team.PARTY or not mover.is_alive():
		return false
	mover.target_id = ""
	mover.auto_target = false
	mover.casting_left = 0
	mover.path = _nav.find_path(mover.position, target)
	return true


## Sends a living party member to attack a living enemy that someone in the
## party can see. If the attacker cannot see it themself, they head for where
## it stands now. They walk until they can see it and it is in reach, and keep
## attacking until it dies or they get a new order. Returns whether taken.
func order_attack(id: String, target_id: String) -> bool:
	var attacker: Combatant = combatant(id)
	var target: Combatant = combatant(target_id)
	if attacker == null or target == null:
		return false
	if attacker.team != Combatant.Team.PARTY or not attacker.is_alive():
		return false
	if target.team == attacker.team or not target.is_alive():
		return false
	if not seen_by_party(target_id):
		return false
	_set_target(attacker, target_id, false)
	attacker.target_last_seen = target.position
	# Head for where the target stands now, even if the order repeats one
	# already under way.
	attacker.has_chase_point = false
	attacker.path.clear()
	return true


## Picks which of a living party member's basic attacks they use: 0 for key 1,
## 1 for key 2. They keep using it, on their current target too, until the
## player picks another. A cast under way is dropped. Returns whether taken.
func choose_attack(id: String, index: int) -> bool:
	var chooser: Combatant = combatant(id)
	if chooser == null or chooser.team != Combatant.Team.PARTY or not chooser.is_alive():
		return false
	if index < 0 or index >= chooser.attacks.size():
		return false
	if index != chooser.chosen_attack:
		chooser.chosen_attack = index
		chooser.casting_left = 0
		chooser.has_chase_point = false
	return true


## Lets time pass. Does nothing while paused.
func advance(ticks: int) -> void:
	if _paused or ticks <= 0:
		return
	for tick: int in range(ticks):
		clock.advance(1)
		_step()


## One tick of the fight. Everyone acts at the same moment: all the blows of a
## tick land together, so two fighters can kill each other, and nobody strikes
## first just for being earlier in the list.
func _step() -> void:
	_choose_targets()
	# Everyone decides from where everyone stands at the start of the tick;
	# only then does anyone walk, and all blows land together.
	var blows: Array[Array] = []
	for fighter: Combatant in _combatants:
		if not fighter.is_alive():
			continue
		fighter.cooldown_remaining = maxi(fighter.cooldown_remaining - 1, 0)
		var target: Combatant = _living_target(fighter)
		if target != null and _pursue(fighter, target):
			blows.append([fighter, target])
	for fighter: Combatant in _combatants:
		if fighter.is_alive():
			_walk(fighter)
	_land(blows)
	_keep_apart()


## Enemies go for the nearest living member of the party they can see, and
## look again every RETARGET_TICKS in case someone else has come closer. An
## enemy that sees nobody keeps after the target it had, or waits. An idle
## party member, with no orders, fights back against an enemy they can see
## within their reach.
func _choose_targets() -> void:
	var look_again: bool = clock.total_ticks() % RETARGET_TICKS == 0
	for fighter: Combatant in _combatants:
		if not fighter.is_alive():
			continue
		if fighter.team == Combatant.Team.ENEMY:
			if _living_target(fighter) != null and not look_again:
				continue
			var nearest: Combatant = _nearest_seen(fighter, Combatant.Team.PARTY, INF)
			if nearest == null:
				if _living_target(fighter) == null:
					fighter.target_id = ""
			elif nearest.id != fighter.target_id:
				_set_target(fighter, nearest.id, false)
				fighter.target_last_seen = nearest.position
		elif _living_target(fighter) == null:
			fighter.target_id = ""
			fighter.auto_target = false
			if not fighter.is_moving():
				var in_reach: Combatant = _nearest_seen(fighter, Combatant.Team.ENEMY,
					fighter.current_attack().reach)
				if in_reach != null:
					_set_target(fighter, in_reach.id, true)
					fighter.target_last_seen = in_reach.position


## Points a fighter at a target. Repeating an order on the target already being
## attacked keeps any cast under way, because its cost has already been paid.
func _set_target(fighter: Combatant, target_id: String, picked_themself: bool) -> void:
	fighter.auto_target = picked_themself
	if target_id == fighter.target_id:
		return
	fighter.target_id = target_id
	fighter.has_chase_point = false
	fighter.casting_left = 0


func _living_target(fighter: Combatant) -> Combatant:
	if fighter.target_id.is_empty():
		return null
	var target: Combatant = combatant(fighter.target_id)
	if target == null or not target.is_alive():
		return null
	return target


## The nearest living member of a team that a character can see, within a
## distance, or null.
func _nearest_seen(from: Combatant, team: Combatant.Team, within: float) -> Combatant:
	var best: Combatant = null
	var best_distance: float = within
	for candidate: Combatant in _combatants:
		if candidate.team != team or not can_see(from, candidate):
			continue
		var distance: float = from.position.distance_to(candidate.position)
		if distance <= best_distance:
			best_distance = distance
			best = candidate
	return best


## Closes in on the target, or attacks if it can be seen, is in reach and the
## attacker is ready. Nothing is attacked through a wall. An attack with a cast
## time is begun first and lands when the cast finishes. Returns whether a
## blow lands this tick. A target that cannot be seen is followed to where it
## was last seen, and let go if it is not there. A target the character picked
## themself is let go once it is out of reach or sight. A new route is planned
## only when the place being headed for has moved, so a target that cannot be
## reached is not re-planned every tick.
func _pursue(fighter: Combatant, target: Combatant) -> bool:
	var attack: Attack = fighter.current_attack()
	var sees: bool = can_see(fighter, target)
	if sees:
		fighter.target_last_seen = target.position
	if sees and fighter.position.distance_to(target.position) <= attack.reach:
		fighter.path.clear()
		fighter.has_chase_point = false
		if fighter.is_casting():
			fighter.casting_left -= 1
			return fighter.casting_left == 0
		if fighter.cooldown_remaining > 0:
			return false
		if attack.cast_ticks > 0:
			# Any cost will be paid here, at the start of the cast.
			fighter.casting_left = attack.cast_ticks
			return false
		return true
	fighter.casting_left = 0
	if fighter.auto_target:
		_let_go(fighter)
		return false
	if not sees and fighter.has_chase_point and not fighter.is_moving() \
			and fighter.chase_point == fighter.target_last_seen:
		# Reached where the target was last seen, or as close as possible, and it
		# is not in sight.
		_let_go(fighter)
		return false
	var goal: Vector2 = target.position if sees else fighter.target_last_seen
	if not fighter.has_chase_point \
			or fighter.chase_point.distance_to(goal) > RECHASE_DISTANCE \
			or (not sees and fighter.chase_point != goal):
		fighter.path = _nav.find_path(fighter.position, goal)
		fighter.chase_point = goal
		fighter.has_chase_point = true
	return false


func _let_go(fighter: Combatant) -> void:
	fighter.target_id = ""
	fighter.auto_target = false
	fighter.has_chase_point = false
	fighter.path.clear()


## Lands every blow of a tick together, interrupts anyone struck mid-cast,
## then announces any deaths.
func _land(blows: Array[Array]) -> void:
	var struck: Array[Combatant] = []
	for blow: Array in blows:
		var attacker: Combatant = blow[0]
		var target: Combatant = blow[1]
		var attack: Attack = attacker.current_attack()
		attacker.cooldown_remaining = attack.cooldown_ticks
		attacker.last_attack_tick = clock.total_ticks()
		attacker.last_attack_target_id = target.id
		target.last_hit_tick = clock.total_ticks()
		target.health = maxi(target.health - attack.damage, 0)
		if not struck.has(target):
			struck.append(target)
	for target: Combatant in struck:
		if target.is_casting():
			target.casting_left = 0
			target.last_interrupt_tick = clock.total_ticks()
		if target.health == 0:
			_die(target)


func _die(victim: Combatant) -> void:
	victim.path.clear()
	victim.target_id = ""
	victim.auto_target = false
	victim.casting_left = 0
	# Anyone who was after the victim stops, instead of walking on to the body.
	for chaser: Combatant in _combatants:
		if chaser.target_id == victim.id:
			chaser.target_id = ""
			chaser.auto_target = false
			chaser.has_chase_point = false
			chaser.casting_left = 0
			chaser.path.clear()
	var event := DeathEvent.new()
	event.who_id = victim.id
	event.race = victim.race
	event.willing = false
	event.where = victim.position
	event.tick = clock.total_ticks()
	_deaths.append(event)
	died.emit(event)


func _walk(mover: Combatant) -> void:
	var budget: float = mover.speed_per_turn / TurnClock.TICKS_PER_TURN
	while budget > 0.0 and not mover.path.is_empty():
		var next: Vector2 = mover.path[0]
		var gap: float = mover.position.distance_to(next)
		if gap <= budget:
			mover.position = next
			budget -= gap
			mover.path.remove_at(0)
		else:
			mover.position += (next - mover.position) / gap * budget
			budget = 0.0


## Living characters push each other apart so nobody stands inside anyone
## else. A push that would put someone inside a wall is not made.
func _keep_apart() -> void:
	for pass_number: int in range(SEPARATION_PASSES):
		_push_apart_once()


func _push_apart_once() -> void:
	var gap: float = BattleSetup.BODY_RADIUS * 2.0
	for first: int in range(_combatants.size()):
		var a: Combatant = _combatants[first]
		if not a.is_alive():
			continue
		for second: int in range(first + 1, _combatants.size()):
			var b: Combatant = _combatants[second]
			if not b.is_alive():
				continue
			var between: Vector2 = b.position - a.position
			var distance: float = between.length()
			if distance >= gap:
				continue
			var away: Vector2 = between / distance if distance > 0.0001 else Vector2.RIGHT
			var push: Vector2 = away * (gap - distance) / 2.0
			if _nav.is_walkable(a.position - push):
				a.position -= push
			if _nav.is_walkable(b.position + push):
				b.position += push


## The whole fight as plain data that can be saved.
func to_dict() -> Dictionary:
	var people: Array = []
	for member: Combatant in _combatants:
		people.append(member.to_dict())
	var death_list: Array = []
	for event: DeathEvent in _deaths:
		death_list.append(event.to_dict())
	return {
		"setup": _setup.source.duplicate(true),
		"clock": clock.to_dict(),
		"paused": _paused,
		"combatants": people,
		"deaths": death_list,
	}


## Rebuilds a saved fight. Returns null if the saved layout has errors.
static func from_dict(data: Dictionary) -> Battle:
	var saved_setup: Variant = data.get("setup", {})
	var setup: BattleSetup = BattleSetup.parse(saved_setup if saved_setup is Dictionary else {})
	if not setup.is_valid():
		push_error("Saved battle has a broken layout: %s" % "; ".join(setup.errors))
		return null
	var battle := Battle.new()
	battle._use_setup(setup)
	var saved_clock: Variant = data.get("clock", {})
	battle.clock = TurnClock.from_dict(saved_clock if saved_clock is Dictionary else {})
	battle._paused = bool(data.get("paused", false))
	var people: Variant = data.get("combatants", [])
	if people is Array:
		for entry: Variant in people:
			if entry is Dictionary:
				battle._combatants.append(Combatant.from_dict(entry))
	var death_list: Variant = data.get("deaths", [])
	if death_list is Array:
		for entry: Variant in death_list:
			if entry is Dictionary:
				battle._deaths.append(DeathEvent.from_dict(entry))
	return battle
