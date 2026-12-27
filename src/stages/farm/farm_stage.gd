class_name FarmStage
extends StageView
## Stage of the farm, with mud and hay.

enum Hay { WHOLE, USED }

## Frames of the art per beat.
const WHEEL_SPEED := 8.0
const MUD_SPEED := 2.0
## Beats before being whole again in which the hay blinks.
const BLINK_BEATS := 2
## Where a fighter carries it, from the feet.
const CARRY_OFFSET := Vector2(-15, -26)
const CARRY_DISTANCE := 12.0

@onready var _wheel: Sprite2D = %Wheel
@onready var _puddles: Array[Sprite2D] = [%LeftMud, %RightMud]
@onready var _piles: Array[Sprite2D] = [%LeftHay, %RightHay]
@onready var _arrows: HintArrows = %Arrows
@onready var _carried: Array[Sprite2D] = [%PlayerHay, %RivalHay]


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	_wheel.frame = posmod(floori(beat * WHEEL_SPEED), _wheel.hframes)
	for i in _puddles.size():
		_puddles[i].frame = posmod(floori(beat * MUD_SPEED) + i, _puddles[i].hframes)
	var used: Array[int] = []
	for i in _piles.size():
		var left := state.hay_beats[i] if i < state.hay_beats.size() else 0
		var is_back := not left or left <= BLINK_BEATS and fposmod(beat, 0.5) < 0.25
		_piles[i].frame = Hay.WHOLE if is_back else Hay.USED
		if left:
			used.append(i)
	_arrows.show_beat(beat, used)
	for i in _carried.size():
		var fighter := state.fighters[i]
		_carried[i].visible = fighter.has_hay and fighter.status != FighterState.Status.KO
		var feet := Vector2(fighter.x, fighter.y) / FightSimulation.UNITS_PER_PIXEL / PIXEL_SIZE
		feet.x += fighter.facing * CARRY_DISTANCE
		_carried[i].position = (feet + CARRY_OFFSET).round()
