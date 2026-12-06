class_name Combatant
extends RefCounted
## One character in a fight: the necromancer, a companion or an enemy.
## Positions are on the ground, in metres, with the middle of the room at 0, 0.

enum Team { PARTY, ENEMY }

var id: String = ""
var display_name: String = ""
var race: String = ""
var team: Team = Team.PARTY
var position: Vector2 = Vector2.ZERO
## Walking speed, in metres per turn.
var speed_per_turn: float = 0.0
## The points still to walk through, in order. Empty when standing still.
var path: Array[Vector2] = []

var max_health: int = 0
var health: int = 0
## The basic attack's name, or "" if it has none. Basic attacks cost no life.
var attack_name: String = ""
## Health taken from the target by each attack.
var attack_damage: int = 0
## How far away, centre to centre in metres, this character can hit from.
var attack_range: float = 0.0
## Ticks to wait between one attack and the next.
var attack_cooldown_ticks: int = 0
## Ticks still to wait before the next attack can land.
var cooldown_remaining: int = 0
## Who this character is attacking, or "" for nobody.
var target_id: String = ""
## True when the target was picked by the character themself (a party member
## fighting back), not ordered by the player. Such a target is dropped once it
## is out of reach, instead of being chased.
var auto_target: bool = false
## Where the target stood when the current chasing route was planned.
var chase_point: Vector2 = Vector2.ZERO
var has_chase_point: bool = false
## The tick of this character's latest attack, and of the latest hit they
## took, or -1 for never. The screen uses these to show the action.
var last_attack_tick: int = -1
var last_hit_tick: int = -1
## Who this character's latest attack hit, or "" for nobody yet.
var last_attack_target_id: String = ""


func is_alive() -> bool:
	return health > 0


func is_moving() -> bool:
	return not path.is_empty()


## Where the character is heading, or where they stand if not moving.
func destination() -> Vector2:
	if path.is_empty():
		return position
	return path[path.size() - 1]


func to_dict() -> Dictionary:
	var points: Array = []
	for point: Vector2 in path:
		points.append([point.x, point.y])
	return {
		"id": id,
		"name": display_name,
		"race": race,
		"team": "party" if team == Team.PARTY else "enemy",
		"position": [position.x, position.y],
		"speed_per_turn": speed_per_turn,
		"path": points,
		"max_health": max_health,
		"health": health,
		"attack_name": attack_name,
		"attack_damage": attack_damage,
		"attack_range": attack_range,
		"attack_cooldown_ticks": attack_cooldown_ticks,
		"cooldown_remaining": cooldown_remaining,
		"target_id": target_id,
		"auto_target": auto_target,
		"chase_point": [chase_point.x, chase_point.y],
		"has_chase_point": has_chase_point,
		"last_attack_tick": last_attack_tick,
		"last_hit_tick": last_hit_tick,
		"last_attack_target_id": last_attack_target_id,
	}


static func from_dict(data: Dictionary) -> Combatant:
	var combatant := Combatant.new()
	combatant.id = str(data.get("id", ""))
	combatant.display_name = str(data.get("name", ""))
	combatant.race = str(data.get("race", ""))
	combatant.team = Team.PARTY if str(data.get("team", "party")) == "party" else Team.ENEMY
	combatant.position = _point(data.get("position", [0.0, 0.0]))
	combatant.speed_per_turn = float(data.get("speed_per_turn", 0.0))
	var points: Variant = data.get("path", [])
	if points is Array:
		for point: Variant in points:
			combatant.path.append(_point(point))
	combatant.max_health = int(data.get("max_health", 0))
	combatant.health = int(data.get("health", 0))
	combatant.attack_name = str(data.get("attack_name", ""))
	combatant.attack_damage = int(data.get("attack_damage", 0))
	combatant.attack_range = float(data.get("attack_range", 0.0))
	combatant.attack_cooldown_ticks = int(data.get("attack_cooldown_ticks", 0))
	combatant.cooldown_remaining = int(data.get("cooldown_remaining", 0))
	combatant.target_id = str(data.get("target_id", ""))
	combatant.auto_target = bool(data.get("auto_target", false))
	combatant.chase_point = _point(data.get("chase_point", [0.0, 0.0]))
	combatant.has_chase_point = bool(data.get("has_chase_point", false))
	combatant.last_attack_tick = int(data.get("last_attack_tick", -1))
	combatant.last_hit_tick = int(data.get("last_hit_tick", -1))
	combatant.last_attack_target_id = str(data.get("last_attack_target_id", ""))
	return combatant


static func _point(value: Variant) -> Vector2:
	if value is Array:
		var pair: Array = value
		if pair.size() == 2:
			return Vector2(float(pair[0]), float(pair[1]))
	return Vector2.ZERO
