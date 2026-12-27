class_name ComicLook
extends Resource
## How some comic letters are painted.

@export var font: ComicFont
@export var color := Color.WHITE
## Uses the colors of fire instead of [member color].
@export var is_fire := false
@export var has_rim := false
@export var has_outline := true
@export var side_color := Color("b8242e")
## Pixels of the art that each letter is over the previous one.
@export var rise := 0.0
## Between lines, as times the height of the letters.
@export var line_height := 1.5
