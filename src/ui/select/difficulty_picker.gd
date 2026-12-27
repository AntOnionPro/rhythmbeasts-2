class_name DifficultyPicker
extends Control
## All the difficulties in a row, with the chosen one in color.

signal picked(index: int)

const REST_COLOR := Color(0.5, 0.5, 0.58)
const TEXT_SCALE := 2.0
const GAP := 36.0
const POP := 1.25
const POP_TIME := 0.15

var _pop := 1.0
var _tween: Tween


func _gui_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"select_click"):
		return
	var at := (event as InputEventMouse).position.x
	for i in Settings.DIFFICULTIES.size():
		var middle := _get_middle(i)
		if absf(at - middle) <= (_get_width(i) + GAP) / 2.0:
			accept_event()
			picked.emit(i)
			return


## Shows the one that has just been chosen.
func pop() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_show_pop, POP, 1.0, POP_TIME)


func _show_pop(amount: float) -> void:
	_pop = amount
	queue_redraw()


func _get_width(index: int) -> float:
	return MenuText.get_width(Settings.DIFFICULTIES[index].title, TEXT_SCALE)


## The whole row is centered.
func _get_middle(index: int) -> float:
	var total := GAP * (Settings.DIFFICULTIES.size() - 1)
	var before := 0.0
	for i in Settings.DIFFICULTIES.size():
		total += _get_width(i)
		if i < index:
			before += _get_width(i) + GAP
	return (size.x - total) / 2.0 + before + _get_width(index) / 2.0


func _draw() -> void:
	for i in Settings.DIFFICULTIES.size():
		var data := Settings.DIFFICULTIES[i]
		var is_chosen := i == Settings.difficulty
		var middle := Vector2(_get_middle(i), size.y / 2.0)
		if not is_chosen:
			MenuText.draw(self, data.title, middle, TEXT_SCALE, REST_COLOR)
			continue
		MenuText.draw(self, data.title, middle, TEXT_SCALE * _pop, data.color)
