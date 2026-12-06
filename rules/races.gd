class_name Races
extends RefCounted
## The races a character can belong to (story bible, "Race", "Half-breeds" and
## "What feeds the necromancer"). Races are written as short lower-case names;
## a half-breed is its two parent races joined by a hyphen, in the order below.

## The four playable races.
const PLAYABLE: Array[String] = ["human", "elf", "orc", "halfling"]

## The five half-breed pairings. Orcs and halflings cannot have children.
const HALF_BREEDS: Array[String] = [
	"human-elf", "human-orc", "human-halfling", "elf-orc", "elf-halfling",
]

## Other sentient races, who appear in the world but are not playable.
const OTHER_SENTIENT: Array[String] = ["centaur", "merfolk", "giant"]

## A character's sex. Each sex has its own range of heights.
const SEXES: Array[String] = ["male", "female"]


static func is_valid(race: String) -> bool:
	return PLAYABLE.has(race) or HALF_BREEDS.has(race) \
		or OTHER_SENTIENT.has(race)


static func is_half_breed(race: String) -> bool:
	return HALF_BREEDS.has(race)


## The race as a player reads it, such as "Human" or "Human-elf half-breed".
static func display_name(race: String) -> String:
	if is_half_breed(race):
		return race.left(1).to_upper() + race.substr(1) + " half-breed"
	return race.capitalize()


## The two parent races of a half-breed, such as ["human", "orc"], or just the
## race itself for anyone else.
static func parents(race: String) -> Array[String]:
	if is_half_breed(race):
		var parts: PackedStringArray = race.split("-")
		return [parts[0], parts[1]]
	return [race]
