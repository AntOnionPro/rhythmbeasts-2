class_name SelectFigure
extends Node2D
## Big fighter of the selection screen. The locked ones are all the same sign,
## and the random one is a die.

signal hit

const FIGURE_SCALE := 9.0
## The skin measures its steps with the size that it has in a fight.
const STEP_SCALE := 7.5 / FIGURE_SCALE
const ENTER_DISTANCE := 640.0
const ENTER_TIME := 0.42
const SIGN_SCALE := 6.0
const SIGN_TIME := 0.2
## Pixels that the sign moves with each beat.
const SIGN_BOUNCE := 6.0
## It steps back a little before running against the rival.
const WINDUP_DISTANCE := 70.0
const WINDUP_PART := 0.35
const CHARGE_DISTANCE := 372.0
const RETURN_TIME := 0.25
## The attack that it shows when it is chosen.
const POSE_ATTACK := 2

@export var facing := 1
## Color of its player.
@export var outline := Color.WHITE
@export var unknown: Texture2D
@export var random: Texture2D

var beat := 0.0

var _character: CharacterData
var _fighter := FighterState.new()
var _attack: AttackData
var _attack_time := 0.0
var _skin: FighterSkin
var _tween: Tween
var _last_x := 0.0

@onready var _sign: Sprite2D = $Sign
@onready var _dust: CPUParticles2D = $Dust
@onready var _home := position


func _process(delta: float) -> void:
	_sign.position.y = -roundf(SIGN_BOUNCE * pow(1.0 - fposmod(beat, 1.0), 2.0))
	if not _skin or not delta:
		return
	if _attack:
		_attack_time += delta * FightSimulation.STEPS_PER_SECOND
		_fighter.attack_step = 1 + floori(_attack_time)
		if _attack.is_finished(_fighter.attack_step):
			_rest()
	var step := (position.x - _last_x) / (delta * FightSimulation.STEPS_PER_SECOND) * STEP_SCALE
	_last_x = position.x
	_skin.show_state(_fighter, _attack, step, beat)


func show_character(character: CharacterData, is_alternate: bool) -> void:
	if character == _character:
		return
	if not character.is_available:
		_show_sign(unknown)
		_character = character
		return
	clear()
	_character = character
	_skin = character.skin.instantiate()
	add_child(_skin)
	_skin.scale = Vector2.ONE * FIGURE_SCALE
	_skin.set_look(character, is_alternate, outline)
	_fighter.facing = facing
	_fighter.running = true
	_rest()
	_enter()


## Returns null if there is a sign instead.
func get_shown_character() -> CharacterData:
	return _character if _skin else null


func show_random() -> void:
	_show_sign(random)


func clear() -> void:
	if _tween:
		_tween.kill()
	if _skin:
		_skin.queue_free()
		_skin = null
	_character = null
	_sign.hide()
	position = _home


func celebrate() -> void:
	_attack = _character.attacks[POSE_ATTACK - 1]
	_attack_time = 0.0
	_fighter.status = FighterState.Status.ATTACKING
	_fighter.attack = POSE_ATTACK
	_fighter.attack_step = 1
	_fighter.attack_on_time = true
	hit.emit()


## Runs to the middle, to hit there after some seconds.
func charge(time: float) -> void:
	var windup := time * WINDUP_PART
	_restart_tween()
	_tween.set_trans(Tween.TRANS_QUAD)
	_tween.tween_property(self, "position:x", _home.x - facing * WINDUP_DISTANCE, windup).set_ease(
		Tween.EASE_OUT
	)
	var target := _home.x + facing * CHARGE_DISTANCE
	_tween.tween_property(self, "position:x", target, time - windup).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_dust.restart)
	_tween.tween_callback(celebrate)


func return_home() -> void:
	_restart_tween()
	_tween.tween_property(self, "position", _home, RETURN_TIME)


## It only grows if it was not there yet.
func _show_sign(texture: Texture2D) -> void:
	var was_shown := _sign.visible and _sign.texture == texture
	clear()
	_sign.texture = texture
	_sign.scale = Vector2.ONE * SIGN_SCALE
	_sign.show()
	if was_shown:
		return
	_restart_tween()
	_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_sign, "scale:y", SIGN_SCALE, SIGN_TIME).from(0.0)


## Comes running from its side and brakes.
func _enter() -> void:
	position.x = _home.x - facing * ENTER_DISTANCE
	_last_x = position.x
	_restart_tween()
	_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position:x", _home.x, ENTER_TIME)
	_tween.parallel().tween_callback(_dust.restart).set_delay(ENTER_TIME * 0.6)


func _restart_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()


func _rest() -> void:
	_attack = null
	_fighter.status = FighterState.Status.FREE
	_fighter.attack = 0
	_fighter.attack_step = 0
