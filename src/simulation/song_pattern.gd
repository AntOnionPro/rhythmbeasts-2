class_name SongPattern
extends Resource
## Combo of a song: a rhythm that gives extra damage to whoever hits all of it.

## It is also how the ones already discovered are remembered.
@export var title := ""
## Moment of each hit, in half beats from the first one. An odd one is between two beats.
@export var notes: Array[int] = []
@export var bonus_damage := 20
