class_name CharacterData
extends Resource
## Who fights. It never changes during a fight.

@export var title := ""
## Whether it can be chosen. The others are shown locked.
@export var is_available := false
@export var attacks: Array[AttackData] = []
## Move that spends the bar. It may be empty.
@export var special: SpecialData
## Art of the fighter, that must be a [WolfSkin] until there are more.
@export var skin: PackedScene
## Face shown during the fight.
@export var portrait: Texture2D

@export_group("Comic")
## Its hit, being hit and winning, one after the other.
@export var comic: Texture2D
## Challenges before the fight. They need to be two at least, to fight against itself. The lines
## that start with an asterisk are bigger.
@export var intro_phrases: Array[String] = []
@export_multiline var finish_phrase := ""
@export_multiline var win_phrase := ""

@export_group("Description")
@export var style := ""
@export var strength := ""
@export var weakness := ""
@export var music := ""
