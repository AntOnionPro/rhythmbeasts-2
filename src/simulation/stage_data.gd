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
	var closest := floor_y * FightSimulation.UNITS_PER_PIXEL
	for platform in platforms:
		var top := platform.position.y * FightSimulation.UNITS_PER_PIXEL
		if top >= y and top < closest and is_over(platform, x):
			closest = top
	return closest


## Returns the main floor and then the platforms.
func get_floors() -> Array[Rect2i]:
	var floors: Array[Rect2i] = [Rect2i(0, floor_y, width, 1)]
	floors.append_array(platforms)
	return floors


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
