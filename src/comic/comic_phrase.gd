class_name ComicPhrase
extends Control
## A phrase in comic letters, around its own position.

@export var big_look: ComicLook
@export var small_look: ComicLook

var text := "":
	set(value):
		text = value
		queue_redraw()


func _draw() -> void:
	if text:
		ComicText.draw_phrase(self, text, Vector2.ZERO, big_look, small_look)
