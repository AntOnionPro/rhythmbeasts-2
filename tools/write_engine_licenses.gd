extends SceneTree
## Writes the licenses of Godot and its third-party components to a text file.
## Exported games must include them.
## Usage: godot --headless --path . --script res://tools/write_engine_licenses.gd -- <output>


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		printerr("ERROR: expected exactly one output path.")
		quit(1)
		return

	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if file == null:
		printerr("ERROR: could not write %s" % args[0])
		quit(1)
		return

	file.store_line("This game uses Godot Engine, available under the following license:\n")
	file.store_line(Engine.get_license_text())
	file.store_line("\nThird-party components\n======================\n")
	for component in Engine.get_copyright_info():
		file.store_line(component["name"])
		for part in component["parts"]:
			for copyright in part["copyright"]:
				file.store_line("  (c) %s" % copyright)
			file.store_line("  License: %s\n" % part["license"])
	var licenses := Engine.get_license_info()
	for license_name in licenses:
		file.store_line("\n%s\n%s\n" % [license_name, "-".repeat(license_name.length())])
		file.store_line(licenses[license_name])
	file.close()
	quit()
