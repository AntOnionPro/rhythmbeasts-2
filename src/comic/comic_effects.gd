class_name ComicEffects
extends Control
## Comic drawings of the start and of the end of a fight. They only change what is seen.

signal taunts_finished

const TAUNT_TIME := 1.6
## From the feet to the head of a fighter, in pixels of the screen.
const HEAD_OFFSET := Vector2(0, -172)

var _characters: Array[CharacterData] = []
var _tween: Tween

@onready var _bubbles: Array[ComicBubble] = [%PlayerBubble, %RivalBubble]
@onready var _start: ComicStart = %Start
@onready var _clash: ComicClash = %Clash
@onready var _finish: ComicFinish = %Finish
@onready var _winner: ComicWinner = %WinnerSide


func set_characters(characters: Array[CharacterData]) -> void:
	_characters = characters


## First one speaks and then the other answers. [param feet] are in the screen.
func open_taunts(feet: Array[Vector2]) -> void:
	var phrases := choose_taunts(_characters)
	_tween = create_tween()
	for i in _bubbles.size():
		_tween.tween_callback(_bubbles[i].open.bind(phrases[i], feet[i] + HEAD_OFFSET))
		_tween.tween_interval(TAUNT_TIME)
	_tween.tween_callback(skip_taunts)


func is_taunting() -> bool:
	return _tween != null


func skip_taunts() -> void:
	if not _tween:
		return
	_stop_taunts()
	taunts_finished.emit()


## Two fighters that are the same do not say the same.
static func choose_taunts(characters: Array[CharacterData]) -> Array[String]:
	var first: String = characters[0].intro_phrases.pick_random()
	var others := characters[1].intro_phrases.filter(
		func(phrase: String) -> bool: return phrase != first
	)
	return [first, others.pick_random()]


func show_state(state: FightState) -> void:
	_start.show_state(state)


## [param amount] is how much of the clash is seen, from 0 to 1.
func show_clash(amount: float) -> void:
	_clash.show_amount(amount)


func open_finish(winner: int) -> void:
	_finish.open(winner, _characters)


func is_finish_open() -> bool:
	return _finish.visible


func open_winner(winner: int) -> void:
	var is_alternate := winner == 1 and _characters[0] == _characters[1]
	_winner.open(winner, _characters[winner], is_alternate)


func clear() -> void:
	_stop_taunts()
	_finish.close()
	_winner.close()


func _stop_taunts() -> void:
	if _tween:
		_tween.kill()
	_tween = null
	for bubble in _bubbles:
		bubble.close()
