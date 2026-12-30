class_name PatioChart
extends RefCounted
## The practice with the staff: what Mei throws, and when it reaches Kim. The keys are the ones of
## the harvest, now with the staff.

const NOTES: Array[Vector2i] = [
	Vector2i(36, HarvestChart.Kick.LOW),
	Vector2i(38, HarvestChart.Kick.LOW),
	Vector2i(41, HarvestChart.Kick.HIGH),
	Vector2i(43, HarvestChart.Kick.HIGH),
	Vector2i(46, HarvestChart.Kick.FLY),
	Vector2i(48, HarvestChart.Kick.FLY),
	Vector2i(51, HarvestChart.Kick.SPIN),
	Vector2i(53, HarvestChart.Kick.SPIN),
	Vector2i(56, HarvestChart.Kick.LOW),
	Vector2i(57, HarvestChart.Kick.HIGH),
	Vector2i(58, HarvestChart.Kick.LOW),
	Vector2i(62, HarvestChart.Kick.FLY),
	Vector2i(63, HarvestChart.Kick.HIGH),
	Vector2i(64, HarvestChart.Kick.SPIN),
	Vector2i(66, HarvestChart.Kick.LOW),
	Vector2i(67, HarvestChart.Kick.HIGH),
	Vector2i(68, HarvestChart.Kick.FLY),
	Vector2i(70, HarvestChart.Kick.SPIN),
	Vector2i(72, HarvestChart.Kick.LOW),
	Vector2i(73, HarvestChart.Kick.HIGH),
	Vector2i(74, HarvestChart.Kick.LOW),
	Vector2i(75, HarvestChart.Kick.HIGH),
	Vector2i(76, HarvestChart.Kick.FLY),
	Vector2i(78, HarvestChart.Kick.SPIN),
]
const START_BEAT := 32
const END_BEAT := 83.0
## Beats that a bamboo is in the air.
const FLIGHT := 1.5
## Beats of the claps of Bo. None is on time.
const CLAPS: Array[float] = [
	37.4,
	39.7,
	42.3,
	44.6,
	47.35,
	49.8,
	52.4,
	54.7,
	57.6,
	59.4,
	60.7,
	63.4,
	65.6,
	67.6,
	69.4,
	71.7,
	73.4,
	75.6,
	77.4,
	79.7
]
