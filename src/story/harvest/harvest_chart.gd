class_name HarvestChart
extends RefCounted
## What has to be kicked in the bamboo harvest, and where Kim is at each beat. The first time
## that a kick appears it comes alone, and there is time to see it.

enum Kick { LOW, HIGH, FLY, SPIN }

const ACTIONS: Array[StringName] = [&"attack_1", &"attack_2", &"attack_3", &"attack_3_other"]
const NOTES: Array[Vector2i] = [
	Vector2i(8, Kick.LOW),
	Vector2i(12, Kick.LOW),
	Vector2i(16, Kick.LOW),
	Vector2i(20, Kick.LOW),
	Vector2i(24, Kick.HIGH),
	Vector2i(28, Kick.HIGH),
	Vector2i(30, Kick.HIGH),
	Vector2i(32, Kick.HIGH),
	Vector2i(36, Kick.LOW),
	Vector2i(38, Kick.HIGH),
	Vector2i(40, Kick.LOW),
	Vector2i(42, Kick.HIGH),
	Vector2i(44, Kick.LOW),
	Vector2i(45, Kick.LOW),
	Vector2i(46, Kick.HIGH),
	Vector2i(50, Kick.FLY),
	Vector2i(52, Kick.FLY),
	Vector2i(54, Kick.FLY),
	Vector2i(56, Kick.FLY),
	Vector2i(60, Kick.SPIN),
	Vector2i(62, Kick.SPIN),
	Vector2i(64, Kick.SPIN),
	Vector2i(68, Kick.LOW),
	Vector2i(70, Kick.HIGH),
	Vector2i(72, Kick.LOW),
	Vector2i(73, Kick.HIGH),
	Vector2i(74, Kick.FLY),
	Vector2i(76, Kick.SPIN),
	Vector2i(78, Kick.LOW),
	Vector2i(79, Kick.HIGH),
	Vector2i(80, Kick.FLY),
	Vector2i(82, Kick.SPIN),
	Vector2i(86, Kick.LOW),
	Vector2i(87, Kick.HIGH),
	Vector2i(88, Kick.LOW),
	Vector2i(89, Kick.HIGH),
	Vector2i(90, Kick.FLY),
	Vector2i(92, Kick.SPIN),
	Vector2i(96, Kick.FLY),
]
## The song breathes at 100, and everything left falls with its next strong beat.
const FALL_BEAT := 100.0
const SIT_BEAT := 104.0
const END_BEAT := 108.0
const PIXELS_PER_BEAT := 42.0
const REACH := 37.0
## How long Kim stays after a kick, and before the next one.
const STAY := 0.4
const WAIT := 0.3
const START := -290.0
const START_BEAT := 5.0
const HOP_HEIGHT := 25.0
const HOP := Vector2(-0.4, 0.5)
## Pixels over the ground where each kick cuts.
const CUTS: Array[int] = [13, 33, 47, 22]


static func get_cut(index: int) -> int:
	return CUTS[NOTES[index].y]


## Where the cane of each note is.
static func get_place(index: int) -> Vector3:
	return Vector3(NOTES[index].x * PIXELS_PER_BEAT, 0.0, 0.0)


static func get_station(index: int) -> float:
	return get_place(index).x - REACH


## Place of Kim along the path.
static func get_walk(beat: float) -> float:
	var from := START
	var leave := START_BEAT
	for i in NOTES.size():
		var arrive := NOTES[i].x - WAIT
		if beat < arrive:
			var part := clampf((beat - leave) / (arrive - leave), 0.0, 1.0)
			# Only a little softer at the ends, so that long ways do not look like a slide.
			return lerpf(from, get_station(i), lerpf(part, smoothstep(0.0, 1.0, part), 0.6))
		from = get_station(i)
		leave = NOTES[i].x + STAY
	return from


static func is_walking(beat: float) -> bool:
	return not is_equal_approx(get_walk(beat - 0.02), get_walk(beat + 0.02))


## Height of Kim during the flying kicks.
static func get_hop(beat: float) -> float:
	for note in NOTES:
		var part := (beat - note.x - HOP.x) / (HOP.y - HOP.x)
		if note.y == Kick.FLY and part > 0.0 and part < 1.0:
			return HOP_HEIGHT * 4.0 * part * (1.0 - part)
	return 0.0
