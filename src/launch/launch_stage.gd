class_name LaunchStage
extends RefCounted
## Floors of the black hole: a base that never moves and others that turn around the hole. Where
## they are depends only on the clock of the fight. Only uses integers.

## Units of the simulation in a pixel of the art.
const ART := 375
const UNITS := 100
const HOLE := Vector2i(322 * ART, -46 * ART)
const BASE_LEFT := 136 * ART
const BASE_RIGHT := 504 * ART
const BASE_Y := 268 * ART
const MIDDLE := 320 * ART
## Past these lines, a fighter is out.
const OUT_LEFT := -90 * ART
const OUT_RIGHT := 730 * ART
const OUT_TOP := -150 * ART
const OUT_BOTTOM := 430 * ART
## How far from the edge of a floor it can still stand.
const FEET_MARGIN := 25 * UNITS

const BEAT := 1000
## The hole pulls once in each era, at its end, and then other floors come.
const ERA := 64 * BEAT
const WARNING := 52 * BEAT
const PULL := 56 * BEAT
const PULL_RISE := 1500
const PULL_FALL := 63_600
const FULL_PULL := 1000

## In the middle of an era, a small hole may go up along a side until the big one takes it.
const VISIT := 18 * BEAT
const VISIT_TIME := 22 * BEAT
## What it takes to come out, before moving.
const VISIT_BIRTH := 5 * BEAT
## Its way when it comes from the left: up along the edge, and then to the big one.
const VISIT_WAY: Array[Vector2i] = [
	Vector2i(60, 248), Vector2i(10, 150), Vector2i(40, 10), Vector2i(222, 40)
]
## Thousandths of the way in which the big one starts to take it.
const VISIT_END := 930
const FULL_VISIT := 1000

const FLOORS_PER_ERA := 7
const FIRST_ENTRY := -22 * BEAT
const ENTRY_GAP := 11 * BEAT
const CROSS_TIME := 32 * BEAT
## Angles in hundredths of a degree: 9000 is right under the hole.
const START_ANGLE := 16_500
const TURN := 15_000
const LEAVE_ANGLE := 3_800
const END_ANGLE := 1_500
## Time that a floor takes to be made, and that the pull takes to break it.
const MAKE_TIME := 2500
const BREAK_TIME := 1000
const RADII: Array[int] = [232, 192, 218, 204]
const KINDS: Array[int] = [2, 1, 0]
## Half of the width of each kind, in pixels of the art: RH, YT and HM.
const HALF_WIDTHS: Array[int] = [44, 44, 44]


static func get_era(clock: int) -> int:
	@warning_ignore("integer_division")
	return maxi(clock, 0) / ERA


## How much the hole pulls, up to [constant FULL_PULL].
static func get_pull(clock: int) -> int:
	var time := clock - get_era(clock) * ERA
	if time < PULL:
		return 0
	if time < PULL_FALL:
		@warning_ignore("integer_division")
		return mini((time - PULL) * FULL_PULL / PULL_RISE, FULL_PULL)
	@warning_ignore("integer_division")
	return (ERA - time) * FULL_PULL / (ERA - PULL_FALL)


static func is_warning(clock: int) -> bool:
	var time := clock - get_era(clock) * ERA
	return time >= WARNING and time < PULL


## Time since the small hole of this era started to come, if there is one. It is out of the range of
## [constant VISIT_TIME] the rest of the time.
static func get_visit_time(clock: int) -> int:
	return clock - get_era(clock) * ERA - VISIT


## Thousandths of its way, that it goes faster and faster.
static func get_visit_part(clock: int) -> int:
	@warning_ignore("integer_division")
	var part := (get_visit_time(clock) - VISIT_BIRTH) * 1000 / (VISIT_TIME - VISIT_BIRTH)
	part = clampi(part, 0, 1000)
	@warning_ignore("integer_division")
	return (part * 450 + part * part * 550 / 1000) / 1000


## How big the small hole is, up to [constant FULL_VISIT].
static func get_visit_strength(clock: int, side: int) -> int:
	var time := get_visit_time(clock)
	if not side or time < 0 or time >= VISIT_TIME:
		return 0
	@warning_ignore("integer_division")
	var born := mini(time * FULL_VISIT / VISIT_BIRTH, FULL_VISIT)
	@warning_ignore("integer_division")
	var left := (1000 - get_visit_part(clock)) * FULL_VISIT / (1000 - VISIT_END)
	return mini(born, left)


static func get_visit_place(clock: int, side: int) -> Vector2i:
	var part := get_visit_part(clock)
	var points := VISIT_WAY.map(func(point: Vector2i) -> int: return point.x)
	var x := _follow_curve(points, part)
	points = VISIT_WAY.map(func(point: Vector2i) -> int: return point.y)
	return Vector2i(2 * HOLE.x - x if side > 0 else x, _follow_curve(points, part))


## One coordinate of a curve with four points. The vectors do not have room for these numbers.
static func _follow_curve(points: Array, part: int) -> int:
	var rest := 1000 - part
	var sum: int = points[0] * rest * rest * rest
	sum += points[1] * 3 * rest * rest * part
	sum += points[2] * 3 * rest * part * part
	sum += points[3] * part * part * part
	@warning_ignore("integer_division")
	return sum * ART / 1_000_000_000


## Returns the floors that turn and that can be seen, even if nobody can stand on them.
static func get_floors(clock: int) -> Array[int]:
	var found: Array[int] = []
	for i in FLOORS_PER_ERA:
		var id := get_era(clock) * FLOORS_PER_ERA + i + 1
		if get_angle(id, clock) > END_ANGLE and clock >= get_birth(id):
			found.append(id)
	return found


## Each one enters on its own time, but the first ones of an era appear half way.
static func get_birth(id: int) -> int:
	var era := _get_era_of(id)
	return _get_entry(id) if not era else maxi(_get_entry(id), era * ERA)


static func get_angle(id: int, clock: int) -> int:
	@warning_ignore("integer_division")
	return START_ANGLE - TURN * (clock - _get_entry(id)) / CROSS_TIME


## Middle of its top.
static func get_place(id: int, clock: int) -> Vector2i:
	var angle := get_angle(id, clock)
	var radius := RADII[(id - 1) % RADII.size()] * ART
	@warning_ignore("integer_division")
	return HOLE + Vector2i(get_cosine(angle) * radius / 10_000, get_sine(angle) * radius / 10_000)


static func get_kind(id: int) -> int:
	return KINDS[(id - 1) % KINDS.size()]


static func is_solid(id: int, clock: int) -> bool:
	if clock < get_birth(id) + MAKE_TIME or get_angle(id, clock) < LEAVE_ANGLE:
		return false
	return clock < _get_era_of(id) * ERA + PULL + BREAK_TIME


## Whether some feet are over a floor.
static func is_over(id: int, x: int, clock: int) -> bool:
	if id == LaunchFighter.BASE_FLOOR:
		return x >= BASE_LEFT - FEET_MARGIN and x <= BASE_RIGHT + FEET_MARGIN
	var half := HALF_WIDTHS[get_kind(id)] * ART + FEET_MARGIN
	return absi(x - get_place(id, clock).x) <= half


static func get_top(id: int, clock: int) -> int:
	return BASE_Y if id == LaunchFighter.BASE_FLOOR else get_place(id, clock).y


static func is_out(x: int, y: int) -> bool:
	return x < OUT_LEFT or x > OUT_RIGHT or y < OUT_TOP or y > OUT_BOTTOM


## In ten thousandths, between 0 and 180 degrees. It is the formula of Bhaskara, that fails by less
## than two thousandths and gives the same result in every computer.
static func get_sine(angle: int) -> int:
	var part := angle * (18_000 - angle)
	@warning_ignore("integer_division")
	return 40_000 * part / (405_000_000 - part)


static func get_cosine(angle: int) -> int:
	return get_sine(9_000 + angle) if angle <= 9_000 else -get_sine(angle - 9_000)


static func _get_era_of(id: int) -> int:
	@warning_ignore("integer_division")
	return (id - 1) / FLOORS_PER_ERA


static func _get_entry(id: int) -> int:
	return _get_era_of(id) * ERA + FIRST_ENTRY + (id - 1) % FLOORS_PER_ERA * ENTRY_GAP
