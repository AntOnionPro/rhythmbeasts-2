class_name CharacterData
extends Resource
## Who fights. It never changes during a fight.

@export var title := ""
## Its stamp in the album. It must not change.
@export var stamp: StringName
## Whether it can be chosen. The others are shown locked.
@export var is_available := false
@export var attacks: Array[AttackData] = []
## The same attacks in the air. They must take as long, because an attack can start on the floor
## and end in the air. Without them, the ones of the floor are used.
@export var air_attacks: Array[AttackData] = []
## The ones of always the same keys.
@export var combos: Array[ComboData] = []
## Steps that it takes to be covered since the key is held.
@export var block_delay_steps := 0
## Speed at which it walks and runs, compared to the usual one.
@export_range(50, 150, 5, "suffix:%") var speed_percent := 100
## Whether it can go under the ground from a puddle.
@export var can_burrow := false
## Whether it jumps again in the air and falls slowly, but without attacking. See [Flight].
@export var can_fly := false
## Whether it is very fast in the water. See [Swim].
@export var can_swim := false
## Move that spends the bar. It may be empty.
@export var special: SpecialData
## Art of the fighter, that must be a [FighterSkin].
@export var skin: PackedScene
## What it leaves on the stage, that must be a [FighterEffects]. It may be empty.
@export var effects: PackedScene
## Face shown during the fight.
@export var portrait: Texture2D

@export_group("Style")
## How it is drawn, and what it paints on the stage. It is an [enum ArtStyle.Kind], but the
## simulation does not know how anything is drawn.
@export_enum("Pixel", "Watercolor", "Flat", "Jelly") var art_style := 0
## What it splashes when moving and hitting.
@export var drop_colors: PackedColorArray = []
## Main colors of its painted art and the ones that they have if both fighters are the same. The
## pixel art has its own in its shader.
@export var painted_colors: PackedColorArray = []
@export var alternate_colors: PackedColorArray = []
## What the last hit of its combos opens around the rival, and what it leaves behind when it runs.
## Without them, they are of air. See [ImpactRings] and [SpeedLines].
@export var rings: Texture2D
@export var run_marks: Texture2D

@export_group("Comic")
## Its hit, being hit and winning, one after the other.
@export var comic: Texture2D
## Challenges before the fight. They need to be two at least, to fight against itself. The lines
## that start with an asterisk are bigger.
@export var intro_phrases: Array[String] = []
@export_multiline var finish_phrase := ""
@export_multiline var win_phrase := ""

@export_group("Description")
## Its attacks, special and own moves, as they are explained. The combos explain themselves.
@export var moves: Array[MoveInfo] = []
@export var style := ""
@export var strength := ""
@export var weakness := ""
@export var music := ""
