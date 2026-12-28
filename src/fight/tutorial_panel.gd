class_name TutorialPanel
extends Control
## Instruction of the current step of the tutorial, and what to do next when it ends.

signal fight_requested
signal practice_requested
signal menu_requested

const SKIP_TEXT := "{skip}: SALTAR PASO"
const DONE_TEXT := "¡BIEN!"
const END_TEXT := "¡YA SABES JUGAR!"
const BACK_COLOR := Color(0.05, 0.035, 0.09, 0.8)
const TITLE_COLOR := Color("ffd159")
const KEYS_COLOR := Color("8fe3ff")
const DONE_COLOR := Color("5dff8f")
const HINT_COLOR := Color(1, 1, 1, 0.6)
const MIDDLE_Y := 352.0
const SIZE := Vector2(1520, 192)
const LINE_HEIGHT := 44.0
## Room at each side of the text, for the count.
const COUNT_WIDTH := 160.0
const END_Y := 400.0
const TEXT_SCALE := 2.0
const DONE_SCALE := 4.0
const END_SCALE := 8.0
const POP := 1.5
const POP_TIME := 0.18
## The options wait a little, so that the last keys do not choose any.
const END_DELAY := 0.5

var tutorial: Tutorial

var _pop := 1.0
var _tween: Tween

@onready var _options: OptionList = %TutorialMenu


func _ready() -> void:
	(%TutorialFightButton as Button).pressed.connect(fight_requested.emit)
	(%TutorialPracticeButton as Button).pressed.connect(practice_requested.emit)
	(%TutorialMenuButton as Button).pressed.connect(menu_requested.emit)
	hide()


func _process(_delta: float) -> void:
	queue_redraw()


func open(shown: Tutorial) -> void:
	tutorial = shown
	_options.hide()
	show()


func close() -> void:
	tutorial = null
	if _tween:
		_tween.kill()
	_options.hide()
	hide()


## The text falls on the screen when it changes.
func pop() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "_pop", 1.0, POP_TIME).from(POP)


func finish() -> void:
	pop()
	_tween.tween_interval(END_DELAY)
	_tween.tween_callback(_options.open)


## Some keys have long names.
static func get_fitting_scale(text: String) -> float:
	var room := SIZE.x - COUNT_WIDTH * 2.0
	return minf(TEXT_SCALE, TEXT_SCALE * room / MenuText.get_width(text, TEXT_SCALE))


func _draw() -> void:
	if not tutorial:
		return
	if tutorial.is_finished:
		draw_rect(Rect2(Vector2.ZERO, size), Color(BACK_COLOR, 0.6))
		_write(END_TEXT, END_Y, END_SCALE * _pop, TITLE_COLOR)
		return
	draw_rect(Rect2(Vector2(size.x / 2.0, MIDDLE_Y) - SIZE / 2.0, SIZE), BACK_COLOR)
	if tutorial.is_resting():
		_write(DONE_TEXT, MIDDLE_Y, DONE_SCALE * _pop, DONE_COLOR)
		return
	var step := tutorial.step
	var title := "PASO %d DE %d" % [step + 1, Tutorial.GOALS.size()]
	_write(title, MIDDLE_Y - LINE_HEIGHT * 1.5, TEXT_SCALE, TITLE_COLOR)
	_write(Tutorial.TEXTS[step], MIDDLE_Y - LINE_HEIGHT * 0.5, TEXT_SCALE * _pop)
	var keys := Controls.fill(Tutorial.KEYS[step])
	_write(keys, MIDDLE_Y + LINE_HEIGHT * 0.5, get_fitting_scale(keys), KEYS_COLOR)
	_write(Controls.fill(SKIP_TEXT), MIDDLE_Y + LINE_HEIGHT * 1.5, TEXT_SCALE, HINT_COLOR)
	var count := "%d/%d" % [tutorial.progress, Tutorial.GOALS[step]]
	var at := Vector2((size.x + SIZE.x - COUNT_WIDTH) / 2.0, MIDDLE_Y)
	MenuText.draw(self, count, at, TEXT_SCALE * 2.0, DONE_COLOR)


func _write(text: String, y: float, text_scale: float, color := Color.WHITE) -> void:
	MenuText.draw(self, text, Vector2(size.x / 2.0, y), text_scale, color)
