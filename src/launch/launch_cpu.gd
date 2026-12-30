class_name LaunchCpu
extends RefCounted
## Plays a launch fight. It only sees what a player would, and gives the same kind of commands.

const ART := LaunchStage.ART
## How far from the edges of the base it stays while it follows the rival.
const EDGE := 14 * ART
## It does not get closer to the rival than this.
const CLOSE := LaunchSimulation.BODY_WIDTH + 15 * LaunchStage.UNITS
const SAFE_DISTANCE := 120 * ART
const HIGH := 30 * ART
const WAIT_DISTANCE := 70 * ART
## Under this height over the base, it uses its last jump to come back.
const RESCUE_HEIGHT := 25 * ART
## What it presses out of the beat, in milliseconds.
const MISTAKE_MS := 150
## Nobody is exact, not even on the beat.
const JITTER_MS := 40
const JUMP_GAP := 22

## Part of its hits that are on the beat, of the ones that it covers itself from, and of the beats
## in which it attacks.
var accuracy := 0.6
var defense := 0.2
var eagerness := 0.7
## Hits before it launches the rival, at least and at most.
var combo_goals := Vector2i(1, 3)
var random := RandomNumberGenerator.new()

var _index: int
var _attacks: Array[AttackData]
var _judge: BeatJudge
var _bpm: float
var _first_beat_ms: float
var _planned_beat := LaunchFighter.NO_BEAT
var _press_ms := 0
var _will_attack := false
var _will_block := false
var _jump_wait := 0
var _combo_goal := 2


func _init(index: int, attacks: Array[AttackData], judge: BeatJudge, song: SongData) -> void:
	_index = index
	_attacks = attacks
	_judge = judge
	_bpm = song.bpm
	_first_beat_ms = song.first_beat * 1000.0


## [param song_ms] is the moment of the song that is being heard.
func take_command(state: LaunchState, song_ms: int) -> FighterCommand:
	var command := FighterCommand.new()
	var me := state.fighters[_index]
	var rival := state.fighters[1 - _index]
	_plan_beat(song_ms)
	_jump_wait = maxi(_jump_wait - 1, 0)
	if _is_falling_out(me):
		_come_back(command, me)
		return command
	if rival.status == LaunchFighter.Status.OUT or rival.safe_steps:
		_go_to(command, me, LaunchStage.MIDDLE + signi(me.x - LaunchStage.MIDDLE) * WAIT_DISTANCE)
		return command
	var gap := absi(rival.x - me.x)
	var is_level := absi(rival.y - me.y) < HIGH
	var is_threatened := rival.attack > 0 and gap < 90 * ART and is_level
	if is_threatened and _will_block and not me.attack and me.is_on_floor():
		command.block = true
		return command
	_follow(command, me, rival, gap, is_level)
	if _will_attack and song_ms >= _press_ms:
		_will_attack = false
		_attack(command, me, rival, gap)
	return command


## It decides once for each beat what it will do on it.
func _plan_beat(song_ms: int) -> void:
	var beat := _judge.get_beat(song_ms)
	if beat == _planned_beat:
		return
	_planned_beat = beat
	_press_ms = roundi(_first_beat_ms + beat * 60_000.0 / _bpm)
	_press_ms += random.randi_range(-JITTER_MS, JITTER_MS)
	if random.randf() > accuracy:
		_press_ms += MISTAKE_MS
	_will_attack = random.randf() < eagerness
	_will_block = random.randf() < defense


func _is_falling_out(me: LaunchFighter) -> bool:
	var is_beside := me.x < LaunchStage.BASE_LEFT or me.x > LaunchStage.BASE_RIGHT
	return not me.is_on_floor() and (is_beside or me.y > LaunchStage.BASE_Y)


func _come_back(command: FighterCommand, me: LaunchFighter) -> void:
	command.move = signi(LaunchStage.MIDDLE - me.x)
	var is_under := me.x > LaunchStage.BASE_LEFT - EDGE and me.x < LaunchStage.BASE_RIGHT + EDGE
	if is_under and me.y > LaunchStage.BASE_Y + LaunchSimulation.LEDGE.y:
		# It has to go around the edge.
		command.move = -command.move
	var is_low := me.y > LaunchStage.BASE_Y - RESCUE_HEIGHT
	command.jump = is_low and me.velocity_y > 0


func _follow(
	command: FighterCommand, me: LaunchFighter, rival: LaunchFighter, gap: int, is_level: bool
) -> void:
	if gap > CLOSE:
		_go_to(command, me, rival.x)
	elif signi(rival.x - me.x) != me.facing and not me.attack:
		command.move = signi(rival.x - me.x)
	if is_level or gap > 80 * ART or _jump_wait:
		return
	# Its last jump is to come back, so it only follows with it over the base.
	var is_safe := absi(me.x - LaunchStage.MIDDLE) < SAFE_DISTANCE
	if rival.y < me.y and (me.is_on_floor() or (me.velocity_y > 0 and is_safe)):
		command.jump = rival.status != LaunchFighter.Status.LAUNCHED
		_jump_wait = JUMP_GAP
	elif rival.y > me.y and me.is_on_floor():
		command.drop = true


## It never walks out of the base.
func _go_to(command: FighterCommand, me: LaunchFighter, x: int) -> void:
	x = clampi(x, LaunchStage.BASE_LEFT + EDGE, LaunchStage.BASE_RIGHT - EDGE)
	if absi(x - me.x) > 4 * ART:
		command.move = signi(x - me.x)


func _attack(command: FighterCommand, me: LaunchFighter, rival: LaunchFighter, gap: int) -> void:
	var attack := 2 if me.combo >= _combo_goal else 1
	var reach := _attacks[attack - 1].reach * LaunchStage.UNITS
	if gap > reach + LaunchSimulation.BODY_WIDTH or absi(rival.y - me.y) > 40 * ART:
		return
	if attack == 2:
		_combo_goal = random.randi_range(combo_goals.x, combo_goals.y)
	command.attack = attack
	command.attack_song_ms = _press_ms
	command.move = signi(rival.x - me.x)
