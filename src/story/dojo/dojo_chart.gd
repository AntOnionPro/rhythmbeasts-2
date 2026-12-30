class_name DojoChart
extends RefCounted
## The fight against Sugi, over the second half of the song: first she attacks, and then both
## do.

## The first three are for defending: what Kim does. The others are his kicks.
enum Move { BLOCK, DUCK, JUMP, LOW, HIGH, SPIN, FLY }

## The keys of the harvest: each kick has the same one.
const KEYS: Dictionary[Move, HarvestChart.Kick] = {
	Move.BLOCK: HarvestChart.Kick.LOW,
	Move.DUCK: HarvestChart.Kick.HIGH,
	Move.JUMP: HarvestChart.Kick.FLY,
	Move.LOW: HarvestChart.Kick.LOW,
	Move.HIGH: HarvestChart.Kick.HIGH,
	Move.SPIN: HarvestChart.Kick.SPIN,
	Move.FLY: HarvestChart.Kick.FLY,
}
## Beat of the song and move.
const MOVES: Array[Vector2i] = [
	Vector2i(102, Move.BLOCK),
	Vector2i(105, Move.BLOCK),
	Vector2i(108, Move.DUCK),
	Vector2i(110, Move.DUCK),
	Vector2i(113, Move.JUMP),
	Vector2i(115, Move.JUMP),
	Vector2i(117, Move.BLOCK),
	Vector2i(118, Move.DUCK),
	Vector2i(119, Move.JUMP),
	Vector2i(122, Move.BLOCK),
	Vector2i(124, Move.DUCK),
	Vector2i(126, Move.BLOCK),
	Vector2i(127, Move.JUMP),
	Vector2i(132, Move.LOW),
	Vector2i(133, Move.HIGH),
	Vector2i(134, Move.LOW),
	Vector2i(135, Move.HIGH),
	Vector2i(137, Move.BLOCK),
	Vector2i(138, Move.DUCK),
	Vector2i(140, Move.SPIN),
	Vector2i(142, Move.LOW),
	Vector2i(143, Move.HIGH),
	Vector2i(144, Move.SPIN),
	Vector2i(146, Move.JUMP),
	Vector2i(147, Move.BLOCK),
	Vector2i(148, Move.DUCK),
	Vector2i(150, Move.SPIN),
	Vector2i(152, Move.BLOCK),
	Vector2i(153, Move.DUCK),
	Vector2i(154, Move.JUMP),
	Vector2i(156, Move.LOW),
	Vector2i(157, Move.HIGH),
	Vector2i(158, Move.SPIN),
	Vector2i(162, Move.FLY),
]
const START_BEAT := 95
## The last kick stops in the air until here.
const FALL_BEAT := 164.0
const BOW_BEAT := 167.0
const END_BEAT := 170.0


static func get_notes() -> Array[Vector2i]:
	var notes: Array[Vector2i] = []
	for move in MOVES:
		notes.append(Vector2i(move.x, KEYS[move.y as Move]))
	return notes


static func is_attack(index: int) -> bool:
	return MOVES[index].y >= Move.LOW
