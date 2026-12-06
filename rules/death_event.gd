class_name DeathEvent
extends RefCounted
## Published once for every death (build plan, "Deaths as events"): who died,
## their race, whether the death was willing, and where. The Lich Pool and,
## later, reputation, secrets and the ritual all listen for it.

var who_id: String = ""
var race: String = ""
var willing: bool = false
var where: Vector2 = Vector2.ZERO
## The clock tick on which the death happened.
var tick: int = 0


func to_dict() -> Dictionary:
	return {"who": who_id, "race": race, "willing": willing,
		"where": [where.x, where.y], "tick": tick}


static func from_dict(data: Dictionary) -> DeathEvent:
	var event := DeathEvent.new()
	event.who_id = str(data.get("who", ""))
	event.race = str(data.get("race", ""))
	event.willing = bool(data.get("willing", false))
	var point: Variant = data.get("where", [0.0, 0.0])
	if point is Array and (point as Array).size() == 2:
		var pair: Array = point
		event.where = Vector2(float(pair[0]), float(pair[1]))
	event.tick = int(data.get("tick", 0))
	return event
