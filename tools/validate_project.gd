extends SceneTree
## Loads every script, scene and resource of the project to detect broken files.
## Usage: godot --headless --path . --script res://tools/validate_project.gd

const EXTENSIONS: Array[String] = ["gd", "tscn", "scn", "tres", "res", "gdshader"]
const EXCLUDED_DIRS: Array[String] = ["res://addons", "res://build", "res://dist"]


func _initialize() -> void:
	var failed: Array[String] = []
	var files := _find_files("res://")
	for path in files:
		var resource := load(path)
		if resource == null or (resource is Script and not resource.can_instantiate()):
			failed.append(path)

	for path in failed:
		printerr("ERROR: could not load %s" % path)
	print("Validated %d files, %d failed." % [files.size(), failed.size()])
	quit(1 if failed or files.is_empty() else 0)


func _find_files(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(dir_path):
		if file.get_extension() in EXTENSIONS:
			found.append(dir_path.path_join(file))
	for dir in DirAccess.get_directories_at(dir_path):
		var path := dir_path.path_join(dir)
		if not dir.begins_with(".") and path not in EXCLUDED_DIRS:
			found.append_array(_find_files(path))
	return found
