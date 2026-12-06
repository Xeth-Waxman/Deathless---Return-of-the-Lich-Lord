class_name Battle
extends RefCounted
## One fight: who is in it, where they are, and the clock it runs on.
## The visible game calls advance() as real time passes and passes on the
## player's orders; nothing here reads real time or input.

var clock: TurnClock = TurnClock.new()
var _setup: BattleSetup
var _nav: NavGrid
var _combatants: Array[Combatant] = []
var _paused: bool = false


## Starts a fight from a checked setup. Returns null if the setup has errors.
static func start(setup: BattleSetup) -> Battle:
	if not setup.is_valid():
		push_error("Battle cannot start from a setup with errors: %s" % "; ".join(setup.errors))
		return null
	var battle := Battle.new()
	battle._use_setup(setup)
	for character: BattleSetup.CharacterSetup in setup.characters:
		var combatant := Combatant.new()
		combatant.id = character.id
		combatant.display_name = character.display_name
		combatant.race = character.race
		combatant.team = character.team
		combatant.position = character.position
		combatant.speed_per_turn = character.speed_per_turn
		battle._combatants.append(combatant)
	return battle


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


func is_walkable(point: Vector2) -> bool:
	return _nav.is_walkable(point)


func is_paused() -> bool:
	return _paused


## While paused no time passes and nobody moves, but orders are still taken.
func set_paused(paused: bool) -> void:
	_paused = paused


## Sends a party member towards a spot on the ground, walking around obstacles.
## A spot that cannot be stood on sends them as close as they can get.
## Only the player's party takes orders. Returns whether the order was taken.
func order_move(id: String, target: Vector2) -> bool:
	var mover: Combatant = combatant(id)
	if mover == null or mover.team != Combatant.Team.PARTY:
		return false
	mover.path = _nav.find_path(mover.position, target)
	return true


## Lets time pass. Does nothing while paused.
func advance(ticks: int) -> void:
	if _paused or ticks <= 0:
		return
	for tick: int in range(ticks):
		clock.advance(1)
		for mover: Combatant in _combatants:
			_walk(mover)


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


## The whole fight as plain data that can be saved.
func to_dict() -> Dictionary:
	var people: Array = []
	for member: Combatant in _combatants:
		people.append(member.to_dict())
	return {
		"setup": _setup.source.duplicate(true),
		"clock": clock.to_dict(),
		"paused": _paused,
		"combatants": people,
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
	return battle
