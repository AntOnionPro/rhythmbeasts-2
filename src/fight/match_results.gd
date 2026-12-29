class_name MatchResults
extends Control
## End of the match: the winner gets closer on the left, and the right side has the numbers of
## both fighters and what to do next.

signal rematch_requested
signal selection_requested
signal menu_requested

const NAMES: Array[String] = ["P1", "P2"]
const COLORS: Array[Color] = [Color("ff8a7e"), Color("7cc8f0")]
const LABEL_COLOR := Color("ffd159")
const LINE_COLOR := Color("dc9a3a")

## The winner is this many times bigger, with its feet in this part of the screen.
const ZOOM := 4.0
const WINNER_PLACE := Vector2(0.24, 0.87)
const CAMERA_TIME := 0.7
const PANEL_DELAY := 0.4
const PANEL_TIME := 0.35
const PANEL_DISTANCE := 1100.0
const ROW_TIME := 0.12

## Middle of the right side, as a part of the width.
const PANEL_MIDDLE := 0.7
const TABLE_TOP := -190.0
const ROW_HEIGHT := 58.0
const TEXT_SCALE := 3.0
const LABELS_X := -430.0
const COLUMNS_X: Array[float] = [190.0, 370.0]

## Strength of the camera and of the gray, from 0 to 1.
var amount := 0.0
var winner := FightState.NOBODY

var _rows: Array[Array] = []
var _shown_rows := 0.0
var _tween: Tween

@onready var _title: Label = %WinnerLabel
@onready var _options: OptionList = %EndMenu


func _ready() -> void:
	(%RematchButton as Button).pressed.connect(rematch_requested.emit)
	(%SelectButton as Button).pressed.connect(selection_requested.emit)
	(%MenuButton as Button).pressed.connect(menu_requested.emit)
	hide()


func is_open() -> bool:
	return winner != FightState.NOBODY


## [param has_rhythm] tells whether hitting on the beat mattered, and [param new_stamps] how many
## were unlocked in the album.
func open(state: FightState, stats: MatchStats, has_rhythm := true, new_stamps := 0) -> void:
	winner = state.round_winner
	_title.text = "GANA %s" % NAMES[winner]
	_rows = [["TIEMPO", stats.get_time_text()], ["ROUNDS"], ["MEJOR COMBO"]]
	var on_time: Array = ["A TIEMPO"]
	var damage: Array = ["DAÑO RECIBIDO"]
	_rows.append_array([on_time, damage] if has_rhythm else [damage])
	for i in state.fighters.size():
		_rows[1].append(str(state.fighters[i].rounds_won))
		_rows[2].append(str(stats.best_combos[i]))
		on_time.append("%d%%" % stats.get_on_time_percent(i))
		damage.append(str(stats.damage_received[i]))
	if new_stamps:
		_rows.append(["ÁLBUM", "+%d" % new_stamps])
	_show_rows(0.0)
	position.x = PANEL_DISTANCE
	_tween = create_tween().set_parallel()
	_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "amount", 1.0, CAMERA_TIME).set_ease(Tween.EASE_IN_OUT)
	# The options wait a little, so that the last hits do not choose any.
	_tween.tween_callback(_open_options).set_delay(PANEL_DELAY)
	_tween.tween_property(self, "position:x", 0.0, PANEL_TIME).set_delay(PANEL_DELAY)
	var rows_time := ROW_TIME * _rows.size()
	var rows := _tween.tween_method(_show_rows, 0.0, float(_rows.size()), rows_time)
	rows.set_trans(Tween.TRANS_LINEAR).set_delay(PANEL_DELAY + PANEL_TIME)


func close() -> void:
	if _tween:
		_tween.kill()
	winner = FightState.NOBODY
	amount = 0.0
	hide()


func _open_options() -> void:
	show()
	_options.open()


func _show_rows(count: float) -> void:
	_shown_rows = count
	queue_redraw()


func _draw() -> void:
	var middle := Vector2(size.x * PANEL_MIDDLE, size.y / 2.0 + TABLE_TOP)
	for i in NAMES.size():
		MenuText.draw(self, NAMES[i], middle + Vector2(COLUMNS_X[i], 0), TEXT_SCALE, COLORS[i])
	draw_rect(Rect2(middle.x + LABELS_X, middle.y + 30.0, -LABELS_X * 2.0, 3.0), LINE_COLOR)
	for i in _rows.size():
		var alpha := clampf(_shown_rows - i, 0.0, 1.0)
		_draw_row(_rows[i], middle + Vector2(0, ROW_HEIGHT * (i + 1) + 8.0), alpha)


## A row with only one value has it between both columns.
func _draw_row(row: Array, middle: Vector2, alpha: float) -> void:
	var label: String = row[0]
	var label_x := LABELS_X + MenuText.get_width(label, TEXT_SCALE) / 2.0
	var label_color := Color(LABEL_COLOR, alpha)
	MenuText.draw(self, label, middle + Vector2(label_x, 0), TEXT_SCALE, label_color)
	var columns := COLUMNS_X
	if row.size() == 2:
		columns = [(COLUMNS_X[0] + COLUMNS_X[1]) / 2.0]
	for i in columns.size():
		var at := middle + Vector2(columns[i], 0)
		MenuText.draw(self, row[i + 1], at, TEXT_SCALE, Color(Color.WHITE, alpha))
