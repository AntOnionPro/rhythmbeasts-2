class_name DamageCalculator
extends RefCounted
## Turns the base damage of an attack into the damage that it does.

const BASE_PERCENT := 100
const PERCENT_PER_HIT := 10
const MAX_PERCENT := 200
## Hits that do normal damage before the bonus starts.
const HITS_WITHOUT_BONUS := 2
const BLOCK_DIVISOR := 3
## For the hits off the beat in a musical fight.
const WEAK_DIVISOR := 2


static func get_percent(combo: int) -> int:
	var bonus_hits := maxi(combo - HITS_WITHOUT_BONUS, 0)
	return mini(BASE_PERCENT + PERCENT_PER_HIT * bonus_hits, MAX_PERCENT)


static func get_damage(base: int, combo: int, blocked: bool, is_weak := false) -> int:
	var divisor := BASE_PERCENT * (BLOCK_DIVISOR if blocked else 1)
	if is_weak:
		divisor *= WEAK_DIVISOR
	@warning_ignore("integer_division")
	return base * get_percent(combo) / divisor
