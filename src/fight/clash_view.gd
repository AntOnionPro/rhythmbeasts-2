class_name ClashView
extends RefCounted
## How a clash is shown: the camera gets closer, everything behind goes dark and the song gives
## way to its music.

const ENTER_TIME := 0.25
const LEAVE_TIME := 0.45
const MUSIC_TIME := 0.3
const ZOOM := 5.0 / 3.0
const DARKNESS := 0.8

## Strength of the camera and of the darkness, from 0 to 1.
var amount := 0.0
## How much of the song has given way to the music of the clash, from 0 to 1.
var music_amount := 0.0
## Middle of both fighters, in pixels of the simulation.
var focus := Vector2.ZERO

var _player: AudioStreamPlayer
var _volume_db := 0.0
var _has_started := false


## [param player] is only for the music of the clash.
func _init(player: AudioStreamPlayer) -> void:
	_player = player
	_volume_db = player.volume_db


func advance(delta: float, state: FightState, music: Conductor) -> void:
	var is_active := state.clash.is_active
	amount = move_toward(
		amount, float(is_active), delta / (ENTER_TIME if is_active else LEAVE_TIME)
	)
	if is_active:
		var middle := Vector2.ZERO
		for fighter in state.fighters:
			middle += Vector2(fighter.x, fighter.y) / 2.0 / FightSimulation.UNITS_PER_PIXEL
		focus = middle + RoundFinish.BODY_CENTER
		if state.clash.beats and not _has_started:
			_has_started = true
			_start_music(music)
	else:
		_has_started = false
	var is_heard := is_active and _player.playing
	music_amount = move_toward(music_amount, float(is_heard), delta / MUSIC_TIME)
	if is_active:
		_player.volume_db = _volume_db
	elif _player.playing:
		_player.volume_db = _volume_db + linear_to_db(maxf(music_amount, 0.001))
		if not music_amount:
			_player.stop()


## Returns the camera of the moment, without jumps.
func get_smooth_amount() -> float:
	return smoothstep(0.0, 1.0, amount)


## Returns how loud the song is while it goes on in silence, in decibels to add to its volume.
func get_song_drop() -> float:
	return linear_to_db(maxf(1.0 - music_amount, 0.0001))


## The beat has already started, so it skips what should have been heard.
func _start_music(music: Conductor) -> void:
	if not _player.stream:
		return
	var late := fposmod(music.get_beat_position(), 1.0) * BeatClock.seconds_per_beat(music.bpm)
	_player.volume_db = _volume_db
	_player.play(late + AudioServer.get_output_latency() + AudioServer.get_time_to_next_mix())
