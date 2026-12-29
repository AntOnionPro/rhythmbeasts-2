extends GutHookScript
## The tests must not change what the player has saved. It runs before them and after them.


func run() -> void:
	# Several groups of tests may run at once.
	Settings.path = "user://test_settings_%d.json" % OS.get_process_id()
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()
	Progress.path = "user://test_progress_%d.json" % OS.get_process_id()
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
