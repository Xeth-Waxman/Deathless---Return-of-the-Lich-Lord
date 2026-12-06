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

## For characters with no living race, such as the Thrall, who is undead.
const NONE: String = "none"


static func is_valid(race: String) -> bool:
	return race == NONE or PLAYABLE.has(race) or HALF_BREEDS.has(race) \
		or OTHER_SENTIENT.has(race)


static func is_half_breed(race: String) -> bool:
	return HALF_BREEDS.has(race)


## The race as a player reads it, such as "Human" or "Human-elf half-breed".
static func display_name(race: String) -> String:
	if race == NONE:
		return "Undead"
	if is_half_breed(race):
		return race.left(1).to_upper() + race.substr(1) + " half-breed"
	return race.capitalize()
