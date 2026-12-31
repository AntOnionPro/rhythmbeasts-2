class_name MovesScreen
extends Control
## What each character can do, over the pause: its attacks, combos and special moves, with their
## keys. The chosen one is shown with the rules of the fight.

signal closed

const HINT := (
	"ELEGIR: {up} {move_down}" + "     PERSONAJE: {move_left} {move_right}     VOLVER: {cancel}"
)
const SUMMARY_SCALE := 3.0
const SUMMARY_LINE := 40.0
const SUMMARY_COLOR := Color("efe6ff")

@export var characters: Array[CharacterData] = []
@export var stages: Array[StageData] = []

var _rival: CharacterData
var _shows_secrets := false
var _summary := ""

@onready var _tabs: MoveTabs = %MoveTabs
@onready var _list: MoveList = %MoveList
@onready var _demo: MoveDemo = %MoveDemo
@onready var _name: Label = %MovesName
@onready var _style: Label = %MovesStyle
@onready var _text: Control = %MovesSummary
@onready var _hint: Label = %MovesHint


func _ready() -> void:
	_tabs.characters = characters
	_tabs.picked.connect(_pick)
	_list.selected.connect(_show_move)
	_text.draw.connect(_draw_summary)
	Controls.changed.connect(_show_hint)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		UiSounds.play(UiSounds.back)
		close()
	elif Controls.is_menu_pressed(event, &"ui_down", &"move_down", true):
		_list.step(1)
	elif Controls.is_menu_pressed(event, &"ui_up", &"jump", true):
		_list.step(-1)
	elif Controls.is_menu_pressed(event, &"ui_right", &"move_right"):
		_pick(posmod(_tabs.index + 1, characters.size()))
	elif Controls.is_menu_pressed(event, &"ui_left", &"move_left"):
		_pick(posmod(_tabs.index - 1, characters.size()))
	else:
		return
	get_viewport().set_input_as_handled()


## It starts with [param character], and the moves are shown against [param rival]. With [param
## shows_secrets], the combos of the song do not have to be discovered first.
func open(character: CharacterData, rival: CharacterData, shows_secrets: bool) -> void:
	_rival = rival
	_shows_secrets = shows_secrets
	_list.index = 0
	show()
	_show_hint()
	_show_character(maxi(characters.find(character), 0))


func close() -> void:
	hide()
	closed.emit()


func _pick(index: int) -> void:
	UiSounds.play(UiSounds.choose)
	_show_character(index)


func _show_character(index: int) -> void:
	var character := characters[index]
	_tabs.index = index
	_name.text = character.title
	_style.text = character.style
	_demo.set_characters(character, _rival)
	_list.show_moves(MoveBook.get_moves(character, stages, _shows_secrets))


func _show_move(move: MoveInfo) -> void:
	_summary = move.summary
	_text.queue_redraw()
	_demo.show_move(move)


func _show_hint() -> void:
	_hint.text = Controls.fill(HINT)


func _draw_summary() -> void:
	var lines := AlbumText.wrap(_summary, _text.size.x / SUMMARY_SCALE)
	_text.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * SUMMARY_SCALE)
	for i in lines.size():
		var corner := Vector2(0, i * SUMMARY_LINE / SUMMARY_SCALE)
		AlbumText.draw(_text, lines[i], corner, SUMMARY_COLOR)
	_text.draw_set_transform(Vector2.ZERO)
