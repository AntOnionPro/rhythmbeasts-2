class_name ComicFont
extends Resource
## Letters of one size. The texture has the same letters once per part, one below the other, so
## that no letter covers the one beside it.

enum Part { RIM, OUTLINE, SIDE, FILL, FIRE }

@export var texture: Texture2D
@export var characters := ""
## Pixels of the art from each letter to the next one.
@export var advances := PackedInt32Array()
@export var cell := Vector2i.ONE
@export var columns := 1
## Where a letter starts inside its cell.
@export var origin := Vector2i.ZERO
@export var height := 1
@export var space := 1


func has_letter(letter: String) -> bool:
	return letter == " " or characters.contains(letter)


func get_advance(letter: String) -> int:
	var index := characters.find(letter)
	return advances[index] if index >= 0 else space


func get_region(letter: String, part: Part) -> Rect2:
	var index := characters.find(letter)
	if index < 0:
		return Rect2()
	var rows := ceili(float(characters.length()) / columns)
	@warning_ignore("integer_division")
	var place := Vector2i(index % columns, index / columns + rows * part)
	return Rect2(place * cell, cell)
