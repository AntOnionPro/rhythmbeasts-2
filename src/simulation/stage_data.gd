class_name StageData
extends Resource
## Where a fight takes place. It never changes during a fight. Distances are in pixels.

@export var title := ""
## Its stamp in the album. It must not change.
@export var stamp: StringName
@export var genre := ""
## Whether it can be chosen. The others are shown locked.
@export var is_available := false
## Advice shown while the fight is loaded.
@export var tip := ""
## Art of the stage, that must be a [StageView].
@export var scene: PackedScene

@export var width := 1920
@export var floor_y := 860
## Heard in the fight. Without it, the one of the scene.
@export var song: SongData
## Distance from the middle to each fighter when a round starts, or 0 for a fifth of the width.
@export var start_distance := 0
## Floors over the main one. Only their top can be stepped on, and it is crossed when
## jumping from below.
@export var platforms: Array[Rect2i] = []
## Points of the main floor, from side to side, if it goes up and down like a shore. The first one
## has its usual height and [member floor_y] is its lowest one. Without them it is flat.
@export var bed: Array[Vector2i] = []
## Water, from its surface to the main floor, that is only under it. See [Swim].
@export var water := Rect2i()
## Combos of the song that is heard here.
@export var patterns: Array[SongPattern] = []
## Areas in which lava falls from time to time.
@export var lava_falls: Array[Rect2i] = []
## Bent bamboos: jumping from them goes higher.
@export var springs: Array[Rect2i] = []
## Drum that pushes the rival, if it has any area.
@export var drum := Rect2i()
## Steps after which a fan on the floor goes back to its owner, or 0 if it never does.
@export var fan_return_steps := 0
## Whether who can fly goes higher and falls even slower.
@export var has_high_winds := false
## Puddles in which nobody can run.
@export var mud: Array[Rect2i] = []
## Hay that protects from one hit the fighter who takes it.
@export var hay: Array[Rect2i] = []


## Returns the combos of the song that a character can do here.
func get_patterns(character: CharacterData) -> Array[SongPattern]:
	return patterns.filter(
		func(pattern: SongPattern) -> bool: return pattern.character == character
	)


## Returns the closest place, in units of the simulation, in which a body fits.
func clamp_x(x: int) -> int:
	@warning_ignore("integer_division")
	var margin := FightSimulation.BODY_WIDTH / 2
	return clampi(x, margin, width * FightSimulation.UNITS_PER_PIXEL - margin)


## Returns the height of the first floor at or under some feet, in units of the simulation.
func get_floor_y(x: int, y: int) -> int:
	var closest := get_bed_y(x)
	for platform in platforms:
		var top := platform.position.y * FightSimulation.UNITS_PER_PIXEL
		if top >= y and top < closest and is_over(platform, x):
			closest = top
	return closest


## Returns the height of the main floor, in units of the simulation.
func get_bed_y(x: int) -> int:
	for i in range(1, bed.size()):
		var from := bed[i - 1] * FightSimulation.UNITS_PER_PIXEL
		var to := bed[i] * FightSimulation.UNITS_PER_PIXEL
		if x <= to.x:
			@warning_ignore("integer_division")
			return from.y + (to.y - from.y) * (maxi(x, from.x) - from.x) / (to.x - from.x)
	return floor_y * FightSimulation.UNITS_PER_PIXEL


## Returns the main floor and then the platforms.
func get_floors() -> Array[Rect2i]:
	var floors: Array[Rect2i] = [Rect2i(0, bed[0].y if bed else floor_y, width, 1)]
	floors.append_array(platforms)
	return floors


## Returns whether something that flies can be in a place, in units of the simulation.
func is_open(x: int, y: int) -> bool:
	return x == clamp_x(x) and y <= get_bed_y(x)


## Returns whether there is a floor over a head, in units of the simulation.
func has_roof(x: int, y: int) -> bool:
	return platforms.any(
		func(platform: Rect2i) -> bool:
			var top := platform.position.y * FightSimulation.UNITS_PER_PIXEL
			return top <= y and is_over(platform, x)
	)


## Returns the height of something that runs over the main floor. If it comes from out of the
## water, it goes over it.
func get_wave_y(x: int, y: int) -> int:
	var surface := water.position.y * FightSimulation.UNITS_PER_PIXEL
	var is_over_water := water.has_area() and y <= surface
	return mini(get_bed_y(x), surface) if is_over_water else get_bed_y(x)


## Returns the spring under some feet, in units of the simulation, or -1.
func find_spring(x: int, y: int) -> int:
	return _find_area(springs, x, y)


func is_mud(x: int, y: int) -> bool:
	return _find_area(mud, x, y) >= 0


func find_hay(x: int, y: int) -> int:
	return _find_area(hay, x, y)


## Returns the top of a floor so close over some feet that it is climbed by walking, or
## the same height.
func get_step_y(x: int, y: int) -> int:
	for platform in platforms:
		var top := platform.position.y * FightSimulation.UNITS_PER_PIXEL
		if top < y and y - top <= FightSimulation.STEP_HEIGHT and is_over(platform, x):
			return top
	return y


## Returns whether a fighter in [param x], in units of the simulation, can step on it.
func is_over(platform: Rect2i, x: int) -> bool:
	var left := platform.position.x * FightSimulation.UNITS_PER_PIXEL
	var right := platform.end.x * FightSimulation.UNITS_PER_PIXEL
	return x >= left - FightSimulation.FEET_MARGIN and x <= right + FightSimulation.FEET_MARGIN


func _find_area(areas: Array[Rect2i], x: int, y: int) -> int:
	for i in areas.size():
		var area := areas[i]
		var is_inside := (
			x >= area.position.x * FightSimulation.UNITS_PER_PIXEL
			and x <= area.end.x * FightSimulation.UNITS_PER_PIXEL
		)
		if is_inside and y == area.end.y * FightSimulation.UNITS_PER_PIXEL:
			return i
	return -1
