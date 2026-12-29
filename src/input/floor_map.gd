class_name FloorMap
extends RefCounted
## How to go from each floor of a stage to the others, for the CPU.

enum Kind { WALK, JUMP, DROP }

const PX := FightSimulation.UNITS_PER_PIXEL
## Highest floor that a jump reaches with some margin.
const JUMP_HEIGHT := 296 * PX
const SPRING_HEIGHT := 540 * PX
## Lowest floor to which it jumps to the side.
const JUMP_FALL := 300 * PX
## Part of the longest jump that it dares to do.
const CAUTION := 0.8
## Distance between the places from which it can leave a floor.
const SPACING := 20 * PX
## How far inside a floor it lands.
const LANDING_MARGIN := 40 * PX


class Link:
	var from := 0
	var to := 0
	var kind := Kind.WALK
	## Places from which it can be used.
	var starts: Array[int] = []


## The first one is the main floor.
var floors: Array[Rect2i] = []

var _stage: StageData
var _links: Array[Array] = []


func _init(stage: StageData) -> void:
	_stage = stage
	floors = stage.get_floors()
	for i in floors.size():
		_links.append(_find_links(i))
		for link: Link in _links[i]:
			link.from = i


## Returns the floor that a fighter is stepping on, or -1.
func find_floor(fighter: FighterState) -> int:
	if not fighter.on_floor:
		return -1
	for i in floors.size():
		if _get_floor_y(i, fighter.x) == fighter.y and _stage.is_over(floors[i], fighter.x):
			return i
	return -1


## Returns the first step of the way with fewer floors, or null. It does not use the
## links of [param avoided].
func find_link(from: int, to: int, avoided: Array[Link] = []) -> Link:
	var first: Dictionary[int, Link] = {from: null}
	var pending: Array[int] = [from]
	while pending:
		var current: int = pending.pop_front()
		for link: Link in _links[current]:
			if first.has(link.to) or link in avoided:
				continue
			first[link.to] = first[current] if first[current] else link
			if link.to == to:
				return first[to]
			pending.append(link.to)
	return null


## Returns the closest way to a floor that is not one of [param burning], or null.
func find_escape(from: int, burning: Array[int], x: int) -> Link:
	var best: Link
	var best_distance := -1
	for link: Link in _links[from]:
		if link.to in burning:
			continue
		for start in link.starts:
			if best_distance < 0 or absi(start - x) < best_distance:
				best = link
				best_distance = absi(start - x)
	return best


## Returns the closest place of a floor in which it can land.
func get_landing_x(index: int, x: int) -> int:
	var left := floors[index].position.x * PX
	var right := floors[index].end.x * PX
	var margin := mini(LANDING_MARGIN, (right - left) / 2)
	return clampi(x, left + margin, right - margin)


## The main floor can go up and down.
func _get_floor_y(index: int, x: int) -> int:
	return floors[index].position.y * PX if index else _stage.get_bed_y(x)


func _find_links(from: int) -> Array[Link]:
	var links: Array[Link] = []
	for to in floors.size():
		if to == from:
			continue
		var height := (floors[from].position.y - floors[to].position.y) * PX
		if absi(height) <= FightSimulation.STEP_HEIGHT and _are_joined(from, to):
			_add_link(links, to, Kind.WALK, [get_landing_x(to, floors[from].get_center().x * PX)])
			continue
		if height < 0:
			_add_link(links, to, Kind.DROP, _find_drops(from, to))
		if height <= JUMP_HEIGHT and height >= -JUMP_FALL:
			_add_link(links, to, Kind.JUMP, _find_jumps(from, to, height))
		elif from == 0 and height > 0 and height <= SPRING_HEIGHT:
			_add_link(links, to, Kind.JUMP, _find_springs(to, height))
	return links


func _add_link(links: Array[Link], to: int, kind: Kind, starts: Array[int]) -> void:
	if starts.is_empty():
		return
	var link := Link.new()
	link.to = to
	link.kind = kind
	link.starts = starts
	links.append(link)


func _are_joined(from: int, to: int) -> bool:
	return floors[from].grow_individual(1, 0, 1, 0).intersects(
		Rect2i(floors[to].position.x, floors[from].position.y, floors[to].size.x, 1)
	)


func _get_places(index: int) -> Array:
	var left := maxi(floors[index].position.x * PX, FightSimulation.BODY_WIDTH / 2)
	var right := mini(floors[index].end.x, _stage.width) * PX
	return range(left, right + 1, SPACING)


func _find_drops(from: int, to: int) -> Array[int]:
	var starts: Array[int] = []
	var top := floors[from].position.y * PX
	for x: int in _get_places(from):
		if _stage.get_floor_y(x, top + 1) == _get_floor_y(to, x):
			if _stage.is_over(floors[to], x):
				starts.append(x)
	return starts


func _find_jumps(from: int, to: int, height: int) -> Array[int]:
	var starts: Array[int] = []
	var reach := _get_reach(FightSimulation.JUMP_SPEED, height)
	for x: int in _get_places(from):
		if absi(get_landing_x(to, x) - x) > reach:
			continue
		# From the lower part of a shore it does not arrive.
		if _get_floor_y(from, x) != floors[from].position.y * PX:
			continue
		if from > 0 or _stage.find_spring(x, _stage.floor_y * PX) < 0:
			starts.append(x)
	return starts


func _find_springs(to: int, height: int) -> Array[int]:
	var starts: Array[int] = []
	var reach := _get_reach(FightSimulation.SPRING_SPEED, height)
	for spring in _stage.springs:
		var x := spring.get_center().x * PX
		if absi(get_landing_x(to, x) - x) <= reach:
			starts.append(x)
	return starts


## Returns how far a jump goes walking, when it lands [param height] over its start.
func _get_reach(speed: int, height: int) -> int:
	var left_speed := sqrt(maxf(float(speed) * speed - 2.0 * FightSimulation.GRAVITY * height, 0.0))
	var steps := (speed + left_speed) / FightSimulation.GRAVITY
	return roundi(steps * FightSimulation.WALK_SPEED * CAUTION)
