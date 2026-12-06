class_name ContentFiles
extends RefCounted
## Reads data files from content/. Lives in the game folder because reading
## files is not a rule; the rules only ever see the data.

const FIRST_FIGHT: String = "res://content/fights/first_fight.json"
const BODY_SIZES: String = "res://content/races/body_sizes.json"


## The file's contents, or an empty set of values (with an error printed) if
## the file is missing or is not valid JSON.
static func load_json(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("Content file %s is missing or empty." % path)
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	push_error("Content file %s is not a valid set of values." % path)
	return {}
