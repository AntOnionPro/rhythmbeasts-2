class_name MatchSetup
extends RefCounted
## What was chosen for the next fight. It is kept to have the same cursor when going back.

static var player: CharacterData
static var rival: CharacterData
static var stage: StageData
static var is_practice := false

## Stage already on the screen, to start the fight over it.
static var _stage_view: StageView


static func clear() -> void:
	player = null
	rival = null
	stage = null
	is_practice = false
	give_stage_view(null)


static func give_stage_view(view: StageView) -> void:
	if is_instance_valid(_stage_view) and not _stage_view.get_parent():
		_stage_view.free()
	_stage_view = view


## Returns null if the fight does not come from the selection.
static func take_stage_view() -> StageView:
	var view := _stage_view
	_stage_view = null
	return view
