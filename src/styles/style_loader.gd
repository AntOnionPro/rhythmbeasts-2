class_name StyleLoader
extends RefCounted
## Loads the biggest drawings of the styles while something else is on the screen, so that the
## game does not stop when each one is seen for the first time. It keeps them while it exists.

var _paths: Array[String] = []


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for path in _paths:
			ResourceLoader.load_threaded_get(path)


func load_characters(characters: Array[CharacterData]) -> void:
	for character in characters:
		if character.is_available:
			var folder := _get_folder(character.skin)
			_load("characters/%s/%s" % [folder, folder], character.art_style as ArtStyle.Kind)


func load_stages(stages: Array[StageData]) -> void:
	for stage in stages:
		if stage.is_available:
			for kind in ArtStyle.FOLDERS:
				_load("stages/%s/stage" % _get_folder(stage.scene), kind)


## The code and the drawings of each one are in folders with the same name.
func _get_folder(scene: PackedScene) -> String:
	return scene.resource_path.get_base_dir().get_file()


func _load(file: String, kind: ArtStyle.Kind) -> void:
	if ArtStyle.get_shown(kind) == ArtStyle.Kind.PIXEL:
		return
	var path := ArtStyle.STYLES_FOLDER + ArtStyle.FOLDERS[kind] + "/" + file + ArtStyle.FORMAT
	if path not in _paths and ResourceLoader.load_threaded_request(path) == OK:
		_paths.append(path)
