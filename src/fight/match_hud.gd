class_name MatchHud
extends Control
## Shows the time, the announcements of each round and the menu of the end of the match.

signal rematch_requested
signal selection_requested
signal menu_requested

const NAMES: Array[String] = ["JUGADOR", "RIVAL"]
## Steps of the fight in which its start is still announced.
const START_STEPS := 45

@onready var _time_label: Label = %TimeLabel
@onready var _banner: Label = %Banner
@onready var _end_menu: Control = %EndMenu
@onready var _rematch_button: Button = %RematchButton


func _ready() -> void:
	_rematch_button.pressed.connect(rematch_requested.emit)
	(%SelectButton as Button).pressed.connect(selection_requested.emit)
	(%MenuButton as Button).pressed.connect(menu_requested.emit)


func show_state(state: FightState) -> void:
	_time_label.text = _get_time_text(state)
	_banner.text = _get_banner_text(state)
	var ended := state.phase == FightState.Phase.MATCH_END
	if ended and not _end_menu.visible:
		_end_menu.show()
		_rematch_button.grab_focus()
	_end_menu.visible = ended


func _get_time_text(state: FightState) -> String:
	match state.phase:
		FightState.Phase.FIGHT:
			return str(ceili(float(state.phase_steps) / FightSimulation.STEPS_PER_SECOND))
		FightState.Phase.TRAINING:
			return "PRÁCTICA"
	return ""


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
			var loser := state.fighters[1 - state.round_winner]
			var reason := "TIEMPO" if loser.health else "K.O."
			return "%s\n%s gana el round" % [reason, NAMES[state.round_winner]]
		FightState.Phase.MATCH_END:
			return "GANA %s" % NAMES[state.round_winner]
	return ""
