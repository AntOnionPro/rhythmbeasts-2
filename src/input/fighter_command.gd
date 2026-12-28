class_name FighterCommand
extends RefCounted
## What a fighter is told to do in one step, no matter who controls it.

## -1 left, 0 still, 1 right.
var move := 0
var jump := false
## Whether the key of the jump is held, to fall slowly.
var glide := false
## Goes down to the floor below.
var drop := false
var block := false
## 1, 2 or 3 if an attack was pressed, 0 if not.
var attack := 0
## [enum SpecialMove.Hand] that was pressed, if any.
var special := SpecialMove.Hand.NONE
## Whether both keys of the special move are held.
var charge := false
## Moment of the song, in milliseconds, in which the attack was pressed.
var attack_song_ms := 0
