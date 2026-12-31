class_name MoveInfo
extends Resource
## A move as it is explained to the player.

enum Section { ATTACKS, COMBOS, SPECIAL, OWN, SONG }

@export var section := Section.ATTACKS
@export var title := ""
@export var summary := ""
## Actions of [member Controls.TITLES] and words, separated by spaces.
@export var keys := ""
## What the fighter presses to show it: a step and an action each one, separated by commas. An
## action that is held has its last step after a dash. The rival can also jump, with rival_jump,
## and wait only makes it longer. Without it, the fighter does nothing.
@export var demo := ""
## From the fighter to the rival, in pixels, or 0 to be together all the time.
@export var distance := 0

## Its rhythm, if it is a combo of the song.
var pattern: SongPattern
## It is not told until it is discovered.
var is_secret := false
