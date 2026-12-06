class_name BodySizes
extends RefCounted
## How tall each race and sex grows (game design document, "Height"). Read from
## content/races/body_sizes.json and checked before use; any problem is listed
## in errors. Heights are in metres.
##
## A character's height is drawn at random from a bell curve (a normal
## distribution) around the middle height for their race and sex. A
## half-breed's middle height is halfway between their two parent races'.

const KEYS: Array[String] = ["spread", "furthest_spreads", "eye_height_share", "middle_heights"]

## How wide the bell curve is, as a share of the middle height: about two in
## three people are within this share of the middle.
var spread: float = 0.0
## Nobody is further from the middle than this many spreads.
var furthest_spreads: float = 0.0
## How high a character's eyes are, as a share of their height.
var eye_height_share: float = 0.0
## Middle heights by race, then by sex, for races that are not half-breeds.
var _middle: Dictionary[String, Dictionary] = {}
var errors: Array[String] = []


func is_valid() -> bool:
	return errors.is_empty()


static func parse(data: Dictionary) -> BodySizes:
	var sizes := BodySizes.new()
	for key: Variant in data.keys():
		if not KEYS.has(str(key)):
			sizes.errors.append("The body sizes have an unknown value \"%s\"." % key)
	sizes.spread = _share(data, "spread", sizes.errors)
	sizes.furthest_spreads = _above_zero(data, "furthest_spreads", sizes.errors)
	sizes.eye_height_share = _share(data, "eye_height_share", sizes.errors)
	var races: Variant = data.get("middle_heights")
	if not races is Dictionary:
		sizes.errors.append("The body sizes need a set of values for \"middle_heights\".")
		return sizes
	for race: Variant in (races as Dictionary).keys():
		var by_sex: Variant = races[race]
		var where: String = "the middle heights of race \"%s\"" % race
		if not Races.is_valid(str(race)) or Races.is_half_breed(str(race)):
			sizes.errors.append("%s: not a race that can be given heights." % where)
			continue
		if not by_sex is Dictionary:
			sizes.errors.append("%s are not a set of values." % where)
			continue
		var heights: Dictionary[String, float] = {}
		for sex: Variant in (by_sex as Dictionary).keys():
			if not Races.SEXES.has(str(sex)):
				sizes.errors.append("%s have an unknown sex \"%s\"." % [where, sex])
		for sex: String in Races.SEXES:
			heights[sex] = _above_zero(by_sex, sex, sizes.errors, where)
		sizes._middle[str(race)] = heights
	for race: String in Races.PLAYABLE:
		if not sizes._middle.has(race):
			sizes.errors.append("The body sizes have no middle heights for \"%s\"." % race)
	return sizes


## Whether a middle height is known for this race, half-breeds included.
func knows(race: String) -> bool:
	for parent: String in Races.parents(race):
		if not _middle.has(parent):
			return false
	return true


## The middle of the bell curve for a race and sex. A half-breed's is halfway
## between their parents'. 0 if the race is not known.
func middle_height(race: String, sex: String) -> float:
	if not knows(race):
		return 0.0
	var total: float = 0.0
	var parents: Array[String] = Races.parents(race)
	for parent: String in parents:
		total += float(_middle[parent].get(sex, 0.0))
	return total / parents.size()


## The tallest or shortest anyone of this race and sex can be: the middle plus
## or minus the furthest number of spreads.
func height_limits(race: String, sex: String) -> Vector2:
	var middle: float = middle_height(race, sex)
	var furthest: float = middle * spread * furthest_spreads
	return Vector2(middle - furthest, middle + furthest)


## A height drawn at random from the bell curve for a race and sex, using the
## given random stream.
func draw_height(race: String, sex: String, stream: RandomNumberGenerator) -> float:
	var middle: float = middle_height(race, sex)
	var limits: Vector2 = height_limits(race, sex)
	return clampf(stream.randfn(middle, middle * spread), limits.x, limits.y)


static func _above_zero(data: Dictionary, key: String, errors: Array[String],
		where: String = "The body sizes") -> float:
	var value: Variant = data.get(key)
	if (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT) and float(value) > 0.0:
		return float(value)
	errors.append("%s need a number above zero for \"%s\"." % [where, key])
	return 0.0


## A number above 0 and no more than 1.
static func _share(data: Dictionary, key: String, errors: Array[String]) -> float:
	var value: float = _above_zero(data, key, errors)
	if value > 1.0:
		errors.append("The body sizes need \"%s\" to be no more than 1." % key)
	return value
