class_name MatchSetup
extends RefCounted
## What was chosen for the next fight. It is kept to have the same cursor when going back.

static var player: CharacterData
static var rival: CharacterData
static var stage: StageData


static func clear() -> void:
	player = null
	rival = null
	stage = null
