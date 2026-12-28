class_name ComicFinish
extends Control
## Panel that stops the fight in the hit that wins it.

const TIME := 1.0
const SIZE := Vector2(1920, 1080)
const POP_TIME := 0.16
const POP := 1.35
## Pixels that the fighters still move, to feel the hit.
const PUSH := 36.0
## Dark, middle and light tone of each player.
const TONES: Array[PackedColorArray] = [
	[Color("8c1c2a"), Color("e8503c"), Color("ffe9c8")],
	[Color("1c4a8c"), Color("3f8fd6"), Color("d8f2ff")],
]

var _left := 0.0
var _tween: Tween

@onready var _panel: Control = %Panel
@onready var _winner: Sprite2D = %Winner
@onready var _loser: Sprite2D = %Loser
@onready var _phrase: ComicPhrase = %FinishPhrase
@onready var _winner_home := _winner.position
@onready var _loser_home := _loser.position


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if not visible:
		return
	_left -= delta
	if _left <= 0.0:
		close()


## [param characters] are the ones of both players.
func open(winner: int, characters: Array[CharacterData]) -> void:
	_left = TIME
	_winner.texture = characters[winner].comic
	_loser.texture = characters[1 - winner].comic
	_paint(_winner, TONES[winner])
	_paint(_loser, TONES[1 - winner])
	_phrase.text = characters[winner].finish_phrase
	_panel.position = ((size - SIZE) / 2.0).round()
	show()
	_tween = create_tween().set_parallel()
	_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_phrase, "scale", Vector2.ONE, POP_TIME).from(Vector2.ONE * POP)
	_tween.set_trans(Tween.TRANS_CUBIC)
	_slide(_winner, _winner_home, -PUSH)
	_slide(_loser, _loser_home, -PUSH * 2.0)


func close() -> void:
	if _tween:
		_tween.kill()
	hide()


func _slide(fighter: Sprite2D, home: Vector2, from: float) -> void:
	_tween.tween_property(fighter, "position", home, TIME * 0.6).from(home + Vector2(from, 0))


func _paint(fighter: Sprite2D, tones: PackedColorArray) -> void:
	var tones_material: ShaderMaterial = fighter.material
	tones_material.set_shader_parameter("dark", tones[0])
	tones_material.set_shader_parameter("middle", tones[1])
	tones_material.set_shader_parameter("light", tones[2])
