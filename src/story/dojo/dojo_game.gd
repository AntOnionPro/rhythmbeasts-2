class_name DojoGame
extends HarvestGame
## The same as the harvest, but each miss hurts. It is lost when there is no life left.

const LIFE := 6
## Hits in a row that give one back.
const HEAL_STREAK := 8

var life := LIFE


func _init(bpm: float) -> void:
	super(bpm, DojoChart.get_notes())


func is_lost() -> bool:
	return life <= 0


func is_won() -> bool:
	return not is_lost() and get_next() < 0


## From 1, at the start, to 0.
func get_rival_life() -> float:
	return float(results.count(Result.PENDING)) / results.size()


func _decide(index: int, result: Result, beat: float) -> void:
	super(index, result, beat)
	if not is_cut(index):
		life -= 1
	elif streak % HEAL_STREAK == 0:
		life = mini(life + 1, LIFE)
