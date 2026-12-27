extends CanvasLayer
## Covers the screen with a claw attack to change what is behind it. It is always loaded, to
## stay between two scenes.

const COVER_TIME := 0.34
const OPEN_TIME := 0.42
const SILENCE_DB := -40.0

## Nothing can be pressed while it covers the screen.
var is_covering := false

var _tween: Tween

@onready var _wipe: ColorRect = %Wipe
@onready var _material: ShaderMaterial = _wipe.material


func _input(_event: InputEvent) -> void:
	if is_covering:
		get_viewport().set_input_as_handled()


## [param music] fades out in the meantime, if there is any.
func change_scene(path: String, music: AudioStreamPlayer = null) -> void:
	if is_covering:
		return
	ResourceLoader.load_threaded_request(path)
	cover(_open_scene.bind(path))
	if music:
		_tween.parallel().tween_property(music, "volume_db", SILENCE_DB, COVER_TIME)


## Calls [param change] when nothing can be seen, and then shows the screen again.
func cover(change: Callable) -> void:
	if is_covering:
		return
	is_covering = true
	UiSounds.play(UiSounds.wipe)
	_start(false)
	await _tween.finished
	change.call()
	# What was just opened may take a while to draw for the first time.
	for i in 2:
		await get_tree().process_frame
	is_covering = false
	_start(true)
	await _tween.finished
	_wipe.visible = is_covering


## Keeps playing some music for a while, without the scene that was playing it.
func fade_out_copy(music: AudioStreamPlayer, time: float) -> void:
	if not music.playing:
		return
	var tail := AudioStreamPlayer.new()
	tail.stream = music.stream
	tail.volume_db = music.volume_db
	tail.bus = music.bus
	add_child(tail)
	tail.play(music.get_playback_position())
	var tween := tail.create_tween()
	tween.tween_property(tail, "volume_db", SILENCE_DB, time)
	tween.tween_callback(tail.queue_free)


func _open_scene(path: String) -> void:
	# It may come from the pause.
	get_tree().paused = false
	get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(path))


func _start(opens: bool) -> void:
	if _tween:
		_tween.kill()
	_wipe.show()
	_material.set_shader_parameter("area", _wipe.size)
	_material.set_shader_parameter("opens", opens)
	_show_progress(0.0)
	_tween = create_tween()
	_tween.tween_method(_show_progress, 0.0, 1.0, OPEN_TIME if opens else COVER_TIME)


func _show_progress(progress: float) -> void:
	_material.set_shader_parameter("progress", progress)
