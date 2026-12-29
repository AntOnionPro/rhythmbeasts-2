class_name StoryTitle
extends TextureRect
## Name of the game. It arrives in the storm, goes up with the camera and stays over the map.
## Some lightnings turn it off for a second, and only its neon is left, like in the menu.

## It arrives this time after the storm.
const ARRIVE_TIME := 1.0
const ARRIVE_LENGTH := 0.45
const ARRIVE_ZOOM := 2.2
const SHAKE_LENGTH := 0.25
const SHAKE := 3.0
## Over the map each of its pixels is one of the screen, and it fits above the first padlock.
const MAP_SCALE := 1.0 / 3.0
const MAP_MIDDLE := Vector2(320, 14)
## When it turns off, with a lightning, and for how long.
const BLACKOUTS: Array[float] = [2.4, 5.0]
const BLACKOUT_LENGTH := 1.0
const TURN_OFF := 0.06
const TURN_ON := 0.18
const NEON_BEATS := 9.0

@onready var _neon: TextureRect = %StoryTitleNeon


func show_time(time: float) -> void:
	var scene_time := time - StoryIntro.TITLE_TIME
	var arrived := clampf((scene_time - ARRIVE_TIME) / ARRIVE_LENGTH, 0.0, 1.0)
	visible = arrived > 0.0
	if not visible:
		return
	var fall := StoryIntro.get_fall(time)
	var middle := StoryIntro.MIDDLE.lerp(MAP_MIDDLE, fall)
	var after := scene_time - ARRIVE_TIME - ARRIVE_LENGTH
	if after > 0.0 and after < SHAKE_LENGTH and Settings.has_shake:
		middle.y += roundf(SHAKE * cos(scene_time * 60.0))
	scale = Vector2.ONE * (lerpf(1.0, MAP_SCALE, fall) + pow(1.0 - arrived, 2.0) * ARRIVE_ZOOM)
	position = middle - size * scale / 2.0
	var light := get_light(scene_time)
	(material as ShaderMaterial).set_shader_parameter("light", light)
	(material as ShaderMaterial).set_shader_parameter("shown", arrived)
	_neon.modulate.a = (1.0 - light) * (0.88 + 0.12 * sin(scene_time * NEON_BEATS))


## From 0, turned off, to 1. [param scene_time] counts from the start of the storm.
static func get_light(scene_time: float) -> float:
	for start in BLACKOUTS:
		var way := scene_time - start
		if way >= 0.0 and way < BLACKOUT_LENGTH:
			var off := smoothstep(0.0, TURN_OFF, way)
			return 1.0 - off * (1.0 - smoothstep(BLACKOUT_LENGTH - TURN_ON, BLACKOUT_LENGTH, way))
	return 1.0
