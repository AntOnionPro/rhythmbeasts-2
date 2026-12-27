class_name MatchHud
extends Control
## Shows the time, the announcements of each round and the menu of the end of the match.

signal rematch_requested
signal selection_requested
signal menu_requested

const NAMES: Array[String] = ["P1", "P2"]
## Steps of the fight in which its start is still announced.
const START_STEPS := 45
const LAST_SECONDS := 10
const LAST_SECONDS_COLOR := Color("ff6a5a")
const BANNER_SCALE := 9.0
const BANNER_POP := 1.6
const BANNER_TIME := 0.18

var _tween: Tween

@onready var _time_label: Label = %TimeLabel
@onready var _banner: Label = %Banner
@onready var _detail: Label = %BannerDetail
@onready var _end_menu: OptionList = %EndMenu
@onready var _banner_home := _banner.position


func _ready() -> void:
	(%RematchButton as Button).pressed.connect(rematch_requested.emit)
	(%SelectButton as Button).pressed.connect(selection_requested.emit)
	(%MenuButton as Button).pressed.connect(menu_requested.emit)


func show_state(state: FightState) -> void:
	_show_time(state)
	_show_banner(_get_banner_text(state))
	_detail.text = _get_detail_text(state)
	var ended := state.phase == FightState.Phase.MATCH_END
	if ended and not _end_menu.visible:
		_end_menu.open()
	_end_menu.visible = ended


## They are in the way of the pause.
func set_announcements_visible(are_visible: bool) -> void:
	if are_visible and not _banner.visible:
		_pop_banner()
	_banner.visible = are_visible
	_detail.visible = are_visible


func _show_time(state: FightState) -> void:
	_time_label.text = ""
	if state.phase != FightState.Phase.FIGHT:
		return
	var seconds := ceili(float(state.phase_steps) / FightSimulation.STEPS_PER_SECOND)
	_time_label.text = str(seconds)
	_time_label.modulate = LAST_SECONDS_COLOR if seconds <= LAST_SECONDS else Color.WHITE


## Each announcement falls on the screen.
func _show_banner(text: String) -> void:
	if text == _banner.text:
		return
	_banner.text = text
	_pop_banner()


func _pop_banner() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_scale_banner, BANNER_POP, 1.0, BANNER_TIME)


## Keeps its middle in the same place.
func _scale_banner(amount: float) -> void:
	_banner.scale = Vector2.ONE * BANNER_SCALE * amount
	_banner.position = _banner_home + _banner.size * BANNER_SCALE * (1.0 - amount) / 2.0


func _get_banner_text(state: FightState) -> String:
	match state.phase:
		FightState.Phase.INTRO:
			return "ROUND %d" % state.round_number
		FightState.Phase.FIGHT:
			var started := MatchRules.ROUND_STEPS - state.phase_steps
			return "¡PELEA!" if started < START_STEPS else ""
		FightState.Phase.ROUND_END:
			if state.round_winner == FightState.NOBODY:
				return "EMPATE"
			return "TIEMPO" if state.fighters[1 - state.round_winner].health else "K.O."
		FightState.Phase.MATCH_END:
			return "GANA %s" % NAMES[state.round_winner]
	return ""


func _get_detail_text(state: FightState) -> String:
	if state.phase != FightState.Phase.ROUND_END or state.round_winner == FightState.NOBODY:
		return ""
	return "%s GANA EL ROUND" % NAMES[state.round_winner]
