class_name SongPattern
extends Resource
## Combo of a song: a rhythm that gives extra damage to the character who hits all of it.

## It is also how the ones already discovered are remembered.
@export var title := ""
## The only one who can do it.
@export var character: CharacterData
## Moment of each hit, in half beats from the first one. An odd one is between two beats.
@export var notes: Array[int] = []
@export var bonus_damage := 20
