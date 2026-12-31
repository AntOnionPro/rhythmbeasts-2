extends GutTest
## A fight of the wolf against the pig, with what is needed to press the attacks on their beats.

const WOLF := preload("res://data/characters/wolf.tres")
const PIG := preload("res://data/characters/pig.tres")
const PANDA := preload("res://data/characters/panda.tres")
const EAGLE := preload("res://data/characters/eagle.tres")
const TURTLE := preload("res://data/characters/turtle.tres")
const CHARACTERS: Array[CharacterData] = [
	WOLF,
	PIG,
	PANDA,
	EAGLE,
	TURTLE,
]
const BPM := 140
const BEAT_STEPS := 26
const FANG := 1
const STALK := 2
const MOON := 3
const ROCKET := 1
const BLAZE := 2
const METEOR := 3
const CATAPULT := 1
const VAULT := 2
const FLOWER := 3
const SCREW := 1
const LOOP := 2
const STORM := 3
const SURF := 1
const GEYSER := 2
const TOP := 3

var _simulation: FightSimulation
var _state: FightState
var _wolf: FighterState
var _rival: FighterState
var _events: Array[FightEvent]
var _beat := 0


func before_each() -> void:
	_start(FightSimulation.Mode.MUSICAL)


## [param player] is who does the combos, although it is always called the wolf.
func _start(mode: FightSimulation.Mode, player := WOLF, rival := PIG) -> void:
	var judge := BeatJudge.new(BPM, 0, 80)
	_simulation = FightSimulation.new(judge, player.attacks, MatchRules.new(0))
	_simulation.mode = mode
	_simulation.set_characters([player, rival])
	_state = FightSimulation.create_state()
	_wolf = _state.fighters[0]
	_rival = _state.fighters[1]
	_events = []
	_beat = 0


## Each one connects, on its own beat.
func _press_keys(keys: Array, late_ms := 0) -> void:
	for key: int in keys:
		_get_close()
		_press(key, null, late_ms)
		_wait(BEAT_STEPS)


func _press(attack: int, rival: FighterCommand = null, late_ms := 0) -> void:
	var command := FighterCommand.new()
	command.attack = attack
	command.attack_song_ms = roundi(_beat * 60000.0 / BPM) + late_ms
	_beat += 1
	_advance(command, rival)


func _wait(steps: int, rival: FighterCommand = null) -> void:
	for i in steps:
		_advance(null, rival)


func _advance(player: FighterCommand = null, rival: FighterCommand = null) -> void:
	var commands: Array[FighterCommand] = [
		player if player else FighterCommand.new(), rival if rival else FighterCommand.new()
	]
	_events.append_array(_simulation.advance(_state, commands))


func _get_close() -> void:
	_wolf.x = _rival.x - FightSimulation.BODY_WIDTH


func _is_combo(event: FightEvent) -> bool:
	return event.type == FightEvent.Type.FIXED_COMBO


func _find_combos() -> Array:
	return _events.filter(_is_combo).map(
		func(event: FightEvent) -> String: return event.combo.title
	)
