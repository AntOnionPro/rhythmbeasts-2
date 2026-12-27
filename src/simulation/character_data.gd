class_name CharacterData
extends Resource
## Who fights. It never changes during a fight.

@export var title := ""
## Whether it can be chosen. The others are shown locked.
@export var is_available := false
@export var attacks: Array[AttackData] = []
## Art of the fighter, that must be a [WolfSkin] until there are more.
@export var skin: PackedScene
## Face shown during the fight.
@export var portrait: Texture2D

@export_group("Description")
@export var style := ""
@export var strength := ""
@export var weakness := ""
@export var music := ""
