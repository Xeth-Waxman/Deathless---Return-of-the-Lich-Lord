class_name Combatant
extends RefCounted
## One character in a fight: the necromancer, a companion or an enemy.
## Positions are on the ground, in metres, with the middle of the room at 0, 0.

enum Team { PARTY, ENEMY }

var id: String = ""
var display_name: String = ""
var race: String = ""
var sex: String = ""
## How tall the character stands, in metres.
var height: float = 0.0
## How high their eyes are, in metres. Sight runs from eye to eye.
var eye_height: float = 0.0
var team: Team = Team.PARTY
var position: Vector2 = Vector2.ZERO
## Walking speed, in metres per turn.
var speed_per_turn: float = 0.0
## The points still to walk through, in order. Empty when standing still.
var path: Array[Vector2] = []

var max_health: int = 0
var health: int = 0
## The character's basic attacks, in the order of the number keys: the first
## is key 1, the second key 2. Every character has at least one.
var attacks: Array[Attack] = []
## Which of the attacks the character is using.
var chosen_attack: int = 0
## Ticks still to wait before the next attack can begin.
var cooldown_remaining: int = 0
## Ticks left before the attack being cast lands, or 0 if not casting.
var casting_left: int = 0
## Who this character is attacking, or "" for nobody.
var target_id: String = ""
## Where the character last saw their target, or was told it stood. They head
## there when they cannot see it.
var target_last_seen: Vector2 = Vector2.ZERO
## True when the target was picked by the character themself (a party member
## fighting back), not ordered by the player. Such a target is dropped once it
## is out of reach, instead of being chased.
var auto_target: bool = false
## Where the target stood when the current chasing route was planned.
var chase_point: Vector2 = Vector2.ZERO
var has_chase_point: bool = false
## The tick of this character's latest attack, of the latest hit they took,
## and of their latest interrupted cast, or -1 for never. The screen uses
## these to show the action.
var last_attack_tick: int = -1
var last_hit_tick: int = -1
var last_interrupt_tick: int = -1
## Who this character's latest attack hit, or "" for nobody yet.
var last_attack_target_id: String = ""


func is_alive() -> bool:
	return health > 0


func is_moving() -> bool:
	return not path.is_empty()


func is_casting() -> bool:
	return casting_left > 0


## The attack the character is using now.
func current_attack() -> Attack:
	return attacks[clampi(chosen_attack, 0, attacks.size() - 1)]


## Where the character is heading, or where they stand if not moving.
func destination() -> Vector2:
	if path.is_empty():
		return position
	return path[path.size() - 1]


func to_dict() -> Dictionary:
	var points: Array = []
	for point: Vector2 in path:
		points.append([point.x, point.y])
	var attack_list: Array = []
	for attack: Attack in attacks:
		attack_list.append(attack.to_dict())
	return {
		"id": id,
		"name": display_name,
		"race": race,
		"sex": sex,
		"height": height,
		"eye_height": eye_height,
		"team": "party" if team == Team.PARTY else "enemy",
		"position": [position.x, position.y],
		"speed_per_turn": speed_per_turn,
		"path": points,
		"max_health": max_health,
		"health": health,
		"attacks": attack_list,
		"chosen_attack": chosen_attack,
		"cooldown_remaining": cooldown_remaining,
		"casting_left": casting_left,
		"target_id": target_id,
		"target_last_seen": [target_last_seen.x, target_last_seen.y],
		"auto_target": auto_target,
		"chase_point": [chase_point.x, chase_point.y],
		"has_chase_point": has_chase_point,
		"last_attack_tick": last_attack_tick,
		"last_hit_tick": last_hit_tick,
		"last_interrupt_tick": last_interrupt_tick,
		"last_attack_target_id": last_attack_target_id,
	}


static func from_dict(data: Dictionary) -> Combatant:
	var combatant := Combatant.new()
	combatant.id = str(data.get("id", ""))
	combatant.display_name = str(data.get("name", ""))
	combatant.race = str(data.get("race", ""))
	combatant.sex = str(data.get("sex", ""))
	combatant.height = float(data.get("height", 0.0))
	combatant.eye_height = float(data.get("eye_height", 0.0))
	combatant.team = Team.PARTY if str(data.get("team", "party")) == "party" else Team.ENEMY
	combatant.position = _point(data.get("position", [0.0, 0.0]))
	combatant.speed_per_turn = float(data.get("speed_per_turn", 0.0))
	var points: Variant = data.get("path", [])
	if points is Array:
		for point: Variant in points:
			combatant.path.append(_point(point))
	combatant.max_health = int(data.get("max_health", 0))
	combatant.health = int(data.get("health", 0))
	var attack_list: Variant = data.get("attacks", [])
	if attack_list is Array:
		for entry: Variant in attack_list:
			if entry is Dictionary:
				combatant.attacks.append(Attack.from_dict(entry))
	if combatant.attacks.is_empty():
		combatant.attacks.append(Attack.new())
	combatant.chosen_attack = int(data.get("chosen_attack", 0))
	combatant.cooldown_remaining = int(data.get("cooldown_remaining", 0))
	combatant.casting_left = int(data.get("casting_left", 0))
	combatant.target_id = str(data.get("target_id", ""))
	combatant.target_last_seen = _point(data.get("target_last_seen", [0.0, 0.0]))
	combatant.auto_target = bool(data.get("auto_target", false))
	combatant.chase_point = _point(data.get("chase_point", [0.0, 0.0]))
	combatant.has_chase_point = bool(data.get("has_chase_point", false))
	combatant.last_attack_tick = int(data.get("last_attack_tick", -1))
	combatant.last_hit_tick = int(data.get("last_hit_tick", -1))
	combatant.last_interrupt_tick = int(data.get("last_interrupt_tick", -1))
	combatant.last_attack_target_id = str(data.get("last_attack_target_id", ""))
	return combatant


static func _point(value: Variant) -> Vector2:
	if value is Array:
		var pair: Array = value
		if pair.size() == 2:
			return Vector2(float(pair[0]), float(pair[1]))
	return Vector2.ZERO
