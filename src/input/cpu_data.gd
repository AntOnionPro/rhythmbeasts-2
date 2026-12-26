class_name CpuData
extends Resource
## How well a CPU plays.

## Chance of attacking on each beat, if the rival is close.
@export_range(0.0, 1.0, 0.05) var aggression := 0.55
## Chance of blocking on each beat in which it does not attack.
@export_range(0.0, 1.0, 0.05) var defense := 0.4
## Usual distance to the beat of its attacks. The higher it is, the more it fails.
@export_range(0, 200, 5, "suffix:ms") var timing_error_ms := 50
