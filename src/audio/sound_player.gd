class_name SoundPlayer
extends Node
## Plays sound effects. Those of a scene stop with it, for example during the pause.

signal played(sound: SoundData)

const BUS := &"Effects"

var _players: Dictionary[SoundData, AudioStreamPlayer] = {}


## A sound without a file is silent.
func play(sound: SoundData) -> void:
	if not sound or not sound.stream:
		return
	if not _players.has(sound):
		_players[sound] = _create_player(sound)
	_players[sound].play()
	played.emit(sound)


func _create_player(sound: SoundData) -> AudioStreamPlayer:
	var varied := AudioStreamRandomizer.new()
	varied.add_stream(-1, sound.stream)
	varied.random_pitch = 1.0 + sound.pitch_variation
	var player := AudioStreamPlayer.new()
	player.stream = varied
	player.volume_db = sound.volume_db
	player.max_polyphony = sound.voices
	player.bus = BUS
	add_child(player)
	return player
