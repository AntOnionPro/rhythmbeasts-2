class_name NoharaMap
extends Resource
## Where each thing of Nohara is: the middle of its base, in pixels of the town, and which one it
## is. The script that draws the ground writes it, so that both always agree.

@export var trees: PackedVector3Array
@export var houses: PackedVector3Array
@export var pagodas: PackedVector3Array
@export var things: PackedVector3Array
## The last number is how many coins it has.
@export var chests: PackedVector3Array
## They have a ruby too, and need one of the keys.
@export var locked_chests: PackedVector3Array
@export var keys: PackedVector3Array
@export var waterfall: Rect2
