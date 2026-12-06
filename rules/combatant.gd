class_name Combatant
extends RefCounted
## One character in a fight: the necromancer, a companion or an enemy.
## Positions are on the ground, in metres, with the middle of the room at 0, 0.

enum Team { PARTY, ENEMY }

var id: String = ""
var display_name: String = ""
var race: String = Races.NONE
var team: Team = Team.PARTY
var position: Vector2 = Vector2.ZERO
## Walking speed, in metres per turn.
var speed_per_turn: float = 0.0
## The points still to walk through, in order. Empty when standing still.
var path: Array[Vector2] = []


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
	}


static func from_dict(data: Dictionary) -> Combatant:
	var combatant := Combatant.new()
	combatant.id = str(data.get("id", ""))
	combatant.display_name = str(data.get("name", ""))
	combatant.race = str(data.get("race", Races.NONE))
	combatant.team = Team.PARTY if str(data.get("team", "party")) == "party" else Team.ENEMY
	combatant.position = _point(data.get("position", [0.0, 0.0]))
	combatant.speed_per_turn = float(data.get("speed_per_turn", 0.0))
	var points: Variant = data.get("path", [])
	if points is Array:
		for point: Variant in points:
			combatant.path.append(_point(point))
	return combatant


static func _point(value: Variant) -> Vector2:
	if value is Array:
		var pair: Array = value
		if pair.size() == 2:
			return Vector2(float(pair[0]), float(pair[1]))
	return Vector2.ZERO
