class_name SelectFigure
extends Node2D
## Big fighter of the selection screen. The locked ones are only a silhouette.

const FIGURE_SCALE := 9.0
const SILHOUETTE_SCALE := 8.0
const ENTER_DISTANCE := 160.0
const ENTER_TIME := 0.22
## The attack that it shows when it is chosen.
const POSE_ATTACK := 2

@export var facing := 1
@export var silhouettes: Texture2D
@export var silhouette_size := Vector2(52, 52)

var beat := 0.0

var _character: CharacterData
var _fighter := FighterState.new()
var _attack: AttackData
var _attack_time := 0.0
var _skin: WolfSkin
var _tween: Tween

@onready var _silhouette: Sprite2D = $Silhouette
@onready var _home := position


func _process(delta: float) -> void:
	if not _skin:
		return
	if _attack:
		_attack_time += delta * FightSimulation.STEPS_PER_SECOND
		_fighter.attack_step = 1 + floori(_attack_time)
		if _attack.is_finished(_fighter.attack_step):
			_rest()
	_skin.show_state(_fighter, _attack, 0.0, beat)


## [param index] is the one of its picture.
func show_character(character: CharacterData, index: int, is_alternate: bool) -> void:
	if character == _character:
		return
	clear()
	_character = character
	_silhouette.visible = not character.is_available
	if character.is_available:
		_skin = character.skin.instantiate()
		add_child(_skin)
		_skin.scale = Vector2.ONE * FIGURE_SCALE
		_skin.set_alternate(is_alternate)
		_fighter.facing = facing
		_rest()
	else:
		_silhouette.texture = silhouettes
		_silhouette.region_rect = Rect2(Vector2(index * silhouette_size.x, 0.0), silhouette_size)
		_silhouette.scale = Vector2.ONE * SILHOUETTE_SCALE
	position = _home - Vector2(facing * ENTER_DISTANCE, 0)
	modulate.a = 0.0
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position", _home, ENTER_TIME)
	_tween.tween_property(self, "modulate:a", 1.0, ENTER_TIME)


func clear() -> void:
	if _tween:
		_tween.kill()
	if _skin:
		_skin.queue_free()
		_skin = null
	_character = null
	_silhouette.hide()


func celebrate() -> void:
	_attack = _character.attacks[POSE_ATTACK - 1]
	_attack_time = 0.0
	_fighter.status = FighterState.Status.ATTACKING
	_fighter.attack = POSE_ATTACK
	_fighter.attack_step = 1
	_fighter.attack_on_time = true


func _rest() -> void:
	_attack = null
	_fighter.status = FighterState.Status.FREE
	_fighter.attack = 0
	_fighter.attack_step = 0
