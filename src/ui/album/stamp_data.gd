class_name StampData
extends Resource
## Something that the album remembers once it is unlocked.

## It is how [Progress] saves it, so it must not change.
@export var id: StringName
@export var title := ""
## Written under its picture, where there is little room.
@export var short_title := ""
@export_multiline var description := ""
## How to unlock it.
@export_multiline var hint := ""
## Short facts, by what they are about.
@export var facts: Dictionary[String, String] = {}
@export var picture: Texture2D
## Its outline while it is locked. It may be empty.
@export var shape: Texture2D
@export var photo: Texture2D
## It can be heard in the album. It may be empty.
@export var song: SongData
