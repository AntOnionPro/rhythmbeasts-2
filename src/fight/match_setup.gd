class_name MatchSetup
extends RefCounted
## What was chosen for the next fight. It is kept to have the same cursor when going back.

static var player: CharacterData
static var rival: CharacterData
static var stage: StageData
## The practice is always musical.
static var mode := FightSimulation.Mode.MUSICAL
static var is_practice := false
## A launch fight. Its stage is always the same, in the style of one of the fighters.
static var is_launch := false
## A practice with instructions. It always has the same fighters and stage.
static var is_tutorial := false

## Stage already on the screen, to start the fight over it.
static var _stage_view: StageView


static func clear() -> void:
	player = null
	rival = null
	stage = null
	mode = FightSimulation.Mode.MUSICAL
	is_practice = false
	is_launch = false
	is_tutorial = false
	give_stage_view(null)


## Chooses the kind of fight. The fighters and the stage are chosen later.
static func prepare(new_mode: FightSimulation.Mode, practice := false, launch := false) -> void:
	mode = new_mode
	is_practice = practice
	is_launch = launch
	is_tutorial = false


static func give_stage_view(view: StageView) -> void:
	if is_instance_valid(_stage_view) and not _stage_view.get_parent():
		_stage_view.free()
	_stage_view = view


## Returns null if the fight does not come from the selection.
static func take_stage_view() -> StageView:
	var view := _stage_view
	_stage_view = null
	return view
