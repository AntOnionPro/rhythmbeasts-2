class_name LaunchFigure
extends FighterView
## Shows a fighter of a launch fight with the same art as in the other modes. It stands where the
## lens shows its floor, and only leans a little with the pull, so that it is always recognized.

## Pixels of the screen in one of the world.
const SCALE := 0.8
const LEAN := 0.22
const LONGER := 0.12
const THINNER := 0.07
## Pixels that it shakes while a hit stops it.
const FREEZE_SHAKE := 9.0
## Faster than this, it turns in the air.
const SPIN_SPEED := 1500
const DROP_SPEED := 28.0
const BLINK_STEPS := 6

var _shown := FighterState.new()
## How much lower than in the rules it is drawn, because the letters are crooked.
var _drop := 0.0


## Returns what the art needs to know, as if it was in a normal fight.
static func to_fighter_state(fighter: LaunchFighter) -> FighterState:
	var state := FighterState.new()
	state.index = fighter.index
	state.x = fighter.x
	state.y = fighter.y
	state.velocity_y = fighter.velocity_y
	state.on_floor = fighter.is_on_floor()
	state.facing = fighter.facing
	state.running = fighter.running
	state.attack = fighter.attack
	state.attack_step = fighter.attack_step
	state.attack_on_time = fighter.attack_on_time
	state.guard_hits = fighter.guard_hits
	state.status = _get_status(fighter)
	if state.status != FighterState.Status.KO:
		state.status_steps = fighter.status_steps
	return state


static func _get_status(fighter: LaunchFighter) -> FighterState.Status:
	match fighter.status:
		LaunchFighter.Status.ATTACKING:
			return FighterState.Status.ATTACKING
		LaunchFighter.Status.BLOCKING:
			return FighterState.Status.BLOCKING
		LaunchFighter.Status.HIT:
			return FighterState.Status.HIT
		LaunchFighter.Status.LAUNCHED:
			var is_fast := absi(fighter.velocity_x) + absi(fighter.velocity_y) > SPIN_SPEED
			var is_spinning := is_fast and not fighter.freeze_steps
			return FighterState.Status.KO if is_spinning else FighterState.Status.LAUNCHED
	return FighterState.Status.FREE


func show_fighter(
	before: LaunchFighter,
	now: LaunchFighter,
	weight: float,
	data: AttackData,
	stage: BlackHoleView,
	clock: int
) -> void:
	_shown = to_fighter_state(now)
	var last := to_fighter_state(before)
	# The floor that carries it does not make it walk.
	last.x = now.x - now.velocity_x
	if now.status == LaunchFighter.Status.LAUNCHED:
		# It looks at who hit it.
		_shown.facing = -signi(now.velocity_x) if now.velocity_x else now.facing
	show_state(last, _shown, weight, data)
	var place := Vector2(before.x, before.y).lerp(Vector2(now.x, now.y), weight)
	var drop := stage.get_drop(now.floor_id, place, clock)
	_drop = lerpf(_drop, drop, 1.0 - exp(-get_process_delta_time() * DROP_SPEED))
	place.y += _drop * LaunchStage.ART
	var at := place / LaunchStage.ART
	var strength := stage.lens.get_strength(at)
	position = stage.get_seen(place)
	if now.freeze_steps and now.status != LaunchFighter.Status.ATTACKING:
		position.x += FREEZE_SHAKE * (1.0 if now.freeze_steps % 2 else -1.0)
	rotation = -stage.lens.tilt
	skew = -LEAN * strength * stage.lens.side
	scale = Vector2(1.0 + LONGER * strength, 1.0 - THINNER * strength)
	scale *= SCALE * stage.lens.zoom / 1.05
	visible = now.status != LaunchFighter.Status.OUT
	var blinks := now.safe_steps / BLINK_STEPS % 2 == 1
	modulate.a = 0.45 if blinks else 1.0


## Returns its sheet, to draw it as threads.
func get_sprite() -> Sprite2D:
	return skin.get_node("%Sprite") as Sprite2D
