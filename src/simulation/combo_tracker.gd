class_name ComboTracker
extends RefCounted
## Rules of the combo. The count itself is kept in the state of each fighter.


## Returns the combo after an attack starts: being off the beat breaks it.
static func after_start(combo: int, on_time: bool) -> int:
	return combo if on_time else 0


## Returns the combo after an attack reaches the rival. A blocked one changes nothing.
static func after_contact(combo: int, on_time: bool, blocked: bool) -> int:
	return combo + 1 if on_time and not blocked else combo
