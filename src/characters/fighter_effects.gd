class_name FighterEffects
extends Node2D
## What the moves of a fighter leave on the stage, away from its body. It only reads the fight.

var stage: StageData

var _character: CharacterData
var _is_alternate := false


## [param weight] is the part of the step that has already passed on the screen.
func show_state(_previous: FightState, _current: FightState, _index: int, _weight: float) -> void:
	pass


## [param is_alternate] is to use other colors, if both fighters are the same.
func set_look(character: CharacterData, is_alternate: bool) -> void:
	_character = character
	_is_alternate = is_alternate
	if not Settings.graphics_changed.is_connected(_show_look):
		Settings.graphics_changed.connect(_show_look)
	_show_look()


## The sprites that change with the style of the fighter.
func _get_sprites() -> Array[Sprite2D]:
	return []


func _show_look() -> void:
	for sprite in _get_sprites():
		FighterLook.dress(sprite, _character, _is_alternate)
