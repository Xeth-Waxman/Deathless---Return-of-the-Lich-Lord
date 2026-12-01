extends GutTest
## Loads every script in rules/ and game/, so a script that no other test
## touches still fails the run if it has an error or missing static types.

const CHECKED_FOLDERS: Array[String] = ["res://rules", "res://game"]


func test_every_script_in_the_rules_and_game_folders_loads_without_errors() -> void:
	var paths: Array[String] = []
	for folder: String in CHECKED_FOLDERS:
		_collect_scripts(folder, paths)
	var broken: Array[String] = []
	for path: String in paths:
		var script: Resource = load(path)
		if script == null:
			broken.append(path)
	assert_eq(broken, [] as Array[String], "These scripts failed to load: %s" % [broken])


func _collect_scripts(folder: String, paths: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return
	for file_name: String in dir.get_files():
		if file_name.ends_with(".gd"):
			paths.append(folder.path_join(file_name))
	for sub: String in dir.get_directories():
		_collect_scripts(folder.path_join(sub), paths)
