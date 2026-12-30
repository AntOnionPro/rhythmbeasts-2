class_name StoryZone
extends Resource
## A land of the map of the story.

@export var title := ""
@export_multiline var text := ""
@export var is_locked := true
## Row of the ramps with the colors of its title.
@export var ramp := 8
## As big as the map, with only this land.
@export var texture: Texture2D
## Middle of its padlock, in pixels of the map.
@export var lock_place := Vector2.ZERO
## Seconds that it waits to come out of the sea.
@export var rise_time := 0.0
## What is played there. Without it, nothing happens yet.
@export_file("*.tscn") var scene := ""
