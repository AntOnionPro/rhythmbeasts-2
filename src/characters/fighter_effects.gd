class_name FighterEffects
extends Node2D
## What the moves of a fighter leave on the stage, away from its body. It only reads the fight.

var stage: StageData


## [param weight] is the part of the step that has already passed on the screen.
func show_state(_previous: FightState, _current: FightState, _index: int, _weight: float) -> void:
	pass
