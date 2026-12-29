class_name SongPattern
extends Resource
## Combo of a song: a rhythm that gives extra damage to the character who hits all of it.

## What the stage does with whoever receives it.
enum Effect {
	## Throws them up.
	BURST,
	## Burns the floors, one after another. The damage is of each one.
	FLAMES,
	## Sends gusts of petals, one after another. The damage is of each one.
	PETALS,
	## The fighter flies away and falls over them again and again. The damage is of each time.
	HUNT,
	## A cloud follows them and rains acid from time to time. The damage is of each rain.
	STORM,
}

@export var title := ""
## Its stamp in the album, that is also how it is remembered. It must not change.
@export var stamp: StringName
## The only one who can do it.
@export var character: CharacterData
## Moment of each hit, in half beats from the first one. An odd one is between two beats.
@export var notes: Array[int] = []
@export var bonus_damage := 20
@export var effect := Effect.BURST
