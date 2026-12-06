class_name BattleSetup
extends RefCounted
## A fight's starting layout: the room, its obstacles and who stands where.
## Read from a content file in content/fights/ and checked before use; any
## problem is listed in errors and the setup must not be used.

## How wide a character is, in metres from its centre.
const BODY_RADIUS: float = 0.4

## One character's starting entry.
class CharacterSetup:
	var id: String = ""
	var display_name: String = ""
	var race: String = ""
	## "male" or "female".
	var sex: String = ""
	## A height fixed by the fight file, in metres, or 0 to draw one at random
	## when the fight starts.
	var height: float = 0.0
	var team: Combatant.Team = Combatant.Team.PARTY
	var position: Vector2 = Vector2.ZERO
	var speed_per_turn: float = 0.0
	var health: int = 0
	## Basic attacks in number-key order: key 1 first, key 2 second.
	var attacks: Array[Attack] = []

var room_width: float = 0.0
var room_depth: float = 0.0
var obstacles: Array[Rect2] = []
## Each obstacle's height in metres, in the same order as obstacles.
var obstacle_heights: Array[float] = []
var characters: Array[CharacterSetup] = []
var errors: Array[String] = []
## The data this setup was read from, kept so a saved fight can rebuild it.
var source: Dictionary = {}


func is_valid() -> bool:
	return errors.is_empty()


## The values each part of a layout file may have. Anything else is a mistake,
## such as a misspelt name, and is reported.
const FIGHT_KEYS: Array[String] = ["name", "room", "characters"]
const ROOM_KEYS: Array[String] = ["width", "depth", "obstacles"]
const OBSTACLE_KEYS: Array[String] = ["x", "z", "width", "depth", "height"]
## height may be left out, meaning it is drawn at random when the fight starts.
const CHARACTER_KEYS: Array[String] = ["id", "name", "race", "sex", "team", "x", "z",
	"speed_per_turn", "health", "attacks", "height"]
## Each attack's values. Times are in turns: 0.1 turn is half a second.
## cast_turns may be left out, meaning the attack lands at once.
const ATTACK_KEYS: Array[String] = ["name", "damage", "reach", "cooldown_turns", "cast_turns"]


static func parse(data: Dictionary) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.source = data.duplicate(true)
	_check_keys(data, FIGHT_KEYS, "the fight", setup.errors)
	var room: Dictionary = _dictionary(data, "room", "the fight", setup.errors)
	_check_keys(room, ROOM_KEYS, "the room", setup.errors)
	setup.room_width = _positive(room, "width", "the room", setup.errors)
	setup.room_depth = _positive(room, "depth", "the room", setup.errors)
	var obstacle_list: Array = _array(room, "obstacles", "the room", setup.errors)
	for index: int in range(obstacle_list.size()):
		var where: String = "obstacle %d" % (index + 1)
		var entry: Variant = obstacle_list[index]
		if not entry is Dictionary:
			setup.errors.append("%s is not a set of values." % where)
			continue
		var obstacle: Dictionary = entry
		_check_keys(obstacle, OBSTACLE_KEYS, where, setup.errors)
		var size := Vector2(_positive(obstacle, "width", where, setup.errors),
			_positive(obstacle, "depth", where, setup.errors))
		var centre := Vector2(_number(obstacle, "x", where, setup.errors),
			_number(obstacle, "z", where, setup.errors))
		var area := Rect2(centre - size / 2.0, size)
		var floor_area := Rect2(-setup.room_width / 2.0, -setup.room_depth / 2.0,
			setup.room_width, setup.room_depth)
		if not floor_area.encloses(area):
			setup.errors.append("%s reaches outside the room." % where)
		setup.obstacles.append(area)
		setup.obstacle_heights.append(_positive(obstacle, "height", where, setup.errors))
	var character_list: Array = _array(data, "characters", "the fight", setup.errors)
	if character_list.is_empty():
		setup.errors.append("The fight has no characters.")
	var nav: NavGrid = null
	if setup.room_width > 0.0 and setup.room_depth > 0.0:
		nav = NavGrid.new(setup.room_width, setup.room_depth, setup.obstacles, BODY_RADIUS)
	var seen_ids: Array[String] = []
	for index: int in range(character_list.size()):
		var entry: Variant = character_list[index]
		if not entry is Dictionary:
			setup.errors.append("character %d is not a set of values." % (index + 1))
			continue
		var character: CharacterSetup = _read_character(entry, index, setup, nav)
		if seen_ids.has(character.id):
			setup.errors.append("Two characters share the id \"%s\"." % character.id)
		seen_ids.append(character.id)
		setup.characters.append(character)
	return setup


static func _read_character(entry: Dictionary, index: int, setup: BattleSetup,
		nav: NavGrid) -> CharacterSetup:
	var character := CharacterSetup.new()
	var where: String = "character %d" % (index + 1)
	character.id = _text(entry, "id", where, setup.errors)
	if not character.id.is_empty():
		where = "character \"%s\"" % character.id
	_check_keys(entry, CHARACTER_KEYS, where, setup.errors)
	character.display_name = _text(entry, "name", where, setup.errors)
	character.race = _text(entry, "race", where, setup.errors)
	if not character.race.is_empty() and not Races.is_valid(character.race):
		setup.errors.append("%s has an unknown race \"%s\"." % [where, character.race])
	character.sex = _text(entry, "sex", where, setup.errors)
	if not character.sex.is_empty() and not Races.SEXES.has(character.sex):
		setup.errors.append("%s has sex \"%s\"; it must be male or female." % [where, character.sex])
	if entry.has("height"):
		character.height = _positive(entry, "height", where, setup.errors)
	var team: String = _text(entry, "team", where, setup.errors)
	if team == "party":
		character.team = Combatant.Team.PARTY
	elif team == "enemy":
		character.team = Combatant.Team.ENEMY
	elif not team.is_empty():
		setup.errors.append("%s has team \"%s\"; it must be party or enemy." % [where, team])
	character.position = Vector2(_number(entry, "x", where, setup.errors),
		_number(entry, "z", where, setup.errors))
	character.speed_per_turn = _positive(entry, "speed_per_turn", where, setup.errors)
	character.health = _whole(entry, "health", where, setup.errors)
	var attack_list: Array = _array(entry, "attacks", where, setup.errors)
	if entry.has("attacks") and attack_list.is_empty():
		setup.errors.append("%s needs at least one attack." % where)
	for number: int in range(attack_list.size()):
		var attack_where: String = "%s, attack %d" % [where, number + 1]
		var attack_entry: Variant = attack_list[number]
		if not attack_entry is Dictionary:
			setup.errors.append("%s is not a set of values." % attack_where)
			continue
		character.attacks.append(_read_attack(attack_entry, attack_where, setup.errors))
	if nav != null and not nav.is_walkable(character.position):
		setup.errors.append("%s starts inside a wall or obstacle." % where)
	return character


static func _check_keys(data: Dictionary, allowed: Array[String], where: String,
		errors: Array[String]) -> void:
	for key: Variant in data.keys():
		if not allowed.has(str(key)):
			errors.append("%s has an unknown value \"%s\"." % [where, key])


static func _read_attack(entry: Dictionary, where: String, errors: Array[String]) -> Attack:
	_check_keys(entry, ATTACK_KEYS, where, errors)
	var attack := Attack.new()
	attack.attack_name = _text(entry, "name", where, errors)
	attack.damage = _whole(entry, "damage", where, errors)
	attack.reach = _positive(entry, "reach", where, errors)
	attack.cooldown_ticks = maxi(
		roundi(_positive(entry, "cooldown_turns", where, errors) * TurnClock.TICKS_PER_TURN), 1)
	if entry.has("cast_turns"):
		var cast_turns: float = _number(entry, "cast_turns", where, errors)
		if cast_turns < 0.0:
			errors.append("%s cannot have a negative \"cast_turns\"." % where)
		attack.cast_ticks = maxi(roundi(cast_turns * TurnClock.TICKS_PER_TURN), 0)
	return attack


static func _number(data: Dictionary, key: String, where: String, errors: Array[String]) -> float:
	var value: Variant = data.get(key)
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return float(value)
	errors.append("%s needs a number for \"%s\"." % [where, key])
	return 0.0


static func _positive(data: Dictionary, key: String, where: String, errors: Array[String]) -> float:
	var value: float = _number(data, key, where, errors)
	if data.has(key) and value <= 0.0:
		errors.append("%s needs \"%s\" above zero." % [where, key])
	return value


## A whole number of at least 1, such as health or damage.
static func _whole(data: Dictionary, key: String, where: String, errors: Array[String]) -> int:
	var value: float = _number(data, key, where, errors)
	if data.has(key) and (value < 1.0 or value != floorf(value)):
		errors.append("%s needs a whole number of at least 1 for \"%s\"." % [where, key])
	return int(value)


static func _text(data: Dictionary, key: String, where: String, errors: Array[String]) -> String:
	var value: Variant = data.get(key)
	if value is String and not (value as String).is_empty():
		return value
	errors.append("%s needs some text for \"%s\"." % [where, key])
	return ""


static func _dictionary(data: Dictionary, key: String, where: String,
		errors: Array[String]) -> Dictionary:
	var value: Variant = data.get(key)
	if value is Dictionary:
		return value
	errors.append("%s needs a set of values for \"%s\"." % [where, key])
	return {}


static func _array(data: Dictionary, key: String, where: String, errors: Array[String]) -> Array:
	var value: Variant = data.get(key)
	if value is Array:
		return value
	errors.append("%s needs a list for \"%s\"." % [where, key])
	return []
