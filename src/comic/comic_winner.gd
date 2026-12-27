class_name ComicWinner
extends Control
## Panel with the winner, on the left of the results.

const DELAY := 0.35
const TIME := 0.35
const DISTANCE := 1000.0
const LEFT := 36.0

var _tween: Tween

@onready var _panel: Sprite2D = %WinnerPanel
@onready var _figure: Sprite2D = %WinnerFigure
@onready var _shadow: Sprite2D = %WinnerShadow
@onready var _phrase: ComicPhrase = %WinnerPhrase


func _ready() -> void:
	hide()


## [param is_alternate] is for the second of two fighters that are the same.
func open(winner: int, character: CharacterData, is_alternate: bool) -> void:
	_panel.frame = winner
	_figure.texture = character.comic
	_shadow.texture = character.comic
	(_figure.material as ShaderMaterial).set_shader_parameter("alternate", is_alternate)
	_phrase.text = character.win_phrase
	_panel.position = Vector2(-DISTANCE, _get_top())
	show()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_panel, "position:x", LEFT, TIME).set_delay(DELAY)


func close() -> void:
	if _tween:
		_tween.kill()
	hide()


func _get_top() -> float:
	return roundf((size.y - _panel.texture.get_height() * ComicText.PIXEL) / 2.0)
