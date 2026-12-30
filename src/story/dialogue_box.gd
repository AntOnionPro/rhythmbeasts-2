class_name DialogueBox
extends Node2D
## What somebody says, letter by letter, with a face next to it. It has the pixels of the story.

signal finished

const BOX := Rect2(20, 196, 440, 62)
const FACE := Rect2(28, 180, 60, 70)
const LETTERS_PER_SECOND := 38.0
## Letters between two sounds of the voice.
const VOICE_STEP := 3
const DARK := Color("120c1c")
const GOLD := Color("dcb478")
const PAPER := Color("fff4dc")
const TITLE := Color("ffd25a")
const LINE_HEIGHT := 12.0
const PORTRAITS := preload("res://assets/story/nohara/portraits.png")
const PORTRAIT_WIDTH := 112.0
## Head and shoulders of each frame.
const PORTRAIT_PART := Rect2(26, 24, 60, 50)
const NO_FACE := -1

@export var voice: SoundData
@export var sounds: SoundPlayer

var is_open := false

var _speaker := ""
var _text := ""
var _face := NO_FACE
var _letters := 0.0
var _time := 0.0


func _ready() -> void:
	hide()


## Waits until the player goes on.
func say(speaker: String, text: String, face := NO_FACE) -> void:
	_speaker = speaker
	_text = text
	_face = face
	_letters = 0.0
	_time = 0.0
	is_open = true
	show()
	queue_redraw()
	await finished


## Shows the whole sentence, or closes it if it could already be read.
func advance() -> void:
	if not is_open:
		return
	if _letters < _text.length():
		_letters = _text.length()
		queue_redraw()
		return
	close()


func close() -> void:
	if not is_open:
		return
	is_open = false
	hide()
	finished.emit()


func _process(delta: float) -> void:
	if not is_open:
		return
	_time += delta
	var before := floori(_letters)
	_letters = minf(_letters + delta * LETTERS_PER_SECOND, _text.length())
	var after := floori(_letters)
	@warning_ignore("integer_division")
	if after / VOICE_STEP > before / VOICE_STEP and _speaker and sounds:
		sounds.play(voice)
	queue_redraw()


func _draw() -> void:
	draw_rect(BOX.grow(2.0), GOLD)
	draw_rect(BOX.grow(1.0), DARK)
	var left := BOX.position.x + 14.0
	if _face != NO_FACE:
		draw_rect(FACE.grow(2.0), GOLD)
		draw_rect(FACE.grow(1.0), Color("7fae8e"))
		var part := PORTRAIT_PART
		part.position.x += PORTRAIT_WIDTH * _face
		var place := Rect2(FACE.position + Vector2(0, FACE.size.y - part.size.y), part.size)
		draw_texture_rect_region(PORTRAITS, place, part)
		left = FACE.end.x + 14.0
	var top := BOX.position.y + 9.0
	if _speaker:
		AlbumText.draw(self, _speaker, Vector2(left, top), TITLE)
		top += LINE_HEIGHT + 2.0
	var letters := floori(_letters)
	for line in AlbumText.wrap(_text, BOX.end.x - left - 16.0):
		AlbumText.draw(self, line.left(maxi(letters, 0)), Vector2(left, top), PAPER)
		letters -= line.length()
		top += LINE_HEIGHT
	if _letters >= _text.length() and fmod(_time, 0.7) < 0.45:
		var tip := BOX.end - Vector2(12, 7)
		var arrow: PackedVector2Array = [tip - Vector2(5, 5), tip + Vector2(5, -5), tip]
		draw_colored_polygon(arrow, GOLD)
