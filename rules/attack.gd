class_name Attack
extends RefCounted
## One of a character's basic attacks, such as the Lich Lord's staff or Burn
## Soul. Basic attacks cost no life (game design document, "Basic attacks").

var attack_name: String = ""
## Health taken from the target by each blow.
var damage: int = 0
## How far away, centre to centre in metres, the attack can hit from.
var reach: float = 0.0
## Ticks to wait after one blow before the next can begin.
var cooldown_ticks: int = 0
## Ticks the attack takes to cast before it lands; 0 means it lands at once.
## Being hit while casting interrupts the cast.
var cast_ticks: int = 0


func to_dict() -> Dictionary:
	return {"name": attack_name, "damage": damage, "reach": reach,
		"cooldown_ticks": cooldown_ticks, "cast_ticks": cast_ticks}


static func from_dict(data: Dictionary) -> Attack:
	var attack := Attack.new()
	attack.attack_name = str(data.get("name", ""))
	attack.damage = int(data.get("damage", 0))
	attack.reach = float(data.get("reach", 0.0))
	attack.cooldown_ticks = int(data.get("cooldown_ticks", 1))
	attack.cast_ticks = int(data.get("cast_ticks", 0))
	return attack
