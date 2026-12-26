class_name MenuTimeline
extends RefCounted
## Says how lit the menu is at each moment of "Steel Resolve".

## Seconds in which each intense part of the song starts and ends.
const BRIGHT_PARTS: Array[Vector2] = [Vector2(27.84, 68.98), Vector2(82.7, 98.13)]
const LIGHT_UP_TIME := 0.12
const FADE_OUT_TIME := 1.7
## Seconds before an intense part in which the glow starts to grow.
const BUILD_UP_TIME := 6.86
const FLASH_TIME := 0.5


## Returns 0.0 when the menu is dark and 1.0 when it has all its color.
static func get_light(position: float) -> float:
	var light := 0.0
	for part in BRIGHT_PARTS:
		var on := smoothstep(part.x, part.x + LIGHT_UP_TIME, position)
		var off := smoothstep(part.y, part.y + FADE_OUT_TIME, position)
		light = maxf(light, on - off)
	return light


## Returns how close the next intense part is, from 0.0 to 1.0.
static func get_build_up(position: float) -> float:
	for part in BRIGHT_PARTS:
		if position < part.x:
			return clampf(1.0 - (part.x - position) / BUILD_UP_TIME, 0.0, 1.0)
	return 0.0


## Returns the strength of the single flash that opens each intense part.
static func get_flash(position: float) -> float:
	for part in BRIGHT_PARTS:
		if position >= part.x and position < part.x + FLASH_TIME:
			return 1.0 - (position - part.x) / FLASH_TIME
	return 0.0
