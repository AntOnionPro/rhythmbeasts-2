class_name BeatClock
extends RefCounted
## Converts between musical beats and seconds.


## Returns the duration of one beat in seconds, or 0.0 if [param bpm] is not positive.
static func seconds_per_beat(bpm: float) -> float:
	if bpm <= 0.0:
		return 0.0
	return 60.0 / bpm
