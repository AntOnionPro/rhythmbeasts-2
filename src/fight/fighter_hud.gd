class_name FighterHud
extends Control
## Face, name, health, rhythm, won rounds and combo of a fighter. The one of the rival is drawn
## as in a mirror.

## Size of the pixels of the drawing.
const PIXEL := 3.0
const DARK := Color("0c0916")
const GOLD := Color("dc9a3a")
const GOLD_SHADOW := Color("6e3a26")
const EMPTY_COLOR := Color("2c1a30")
const LOST_COLOR := Color("fff0b0")
const PAW_REST_COLOR := Color("6a5880")
const PAW_COLOR := Color("ffd25a")
## Health colors, from more to less, and the part of the health where each one ends.
const HEALTH_COLORS: Array[Color] = [Color("54dc64"), Color("f7cc42"), Color("f0483c")]
const SAFE_HEALTH_COLORS: Array[Color] = [Color("56b4e9"), Color("f0e442"), Color("e0660a")]
const HEALTH_LIMITS: Array[float] = [0.5, 0.25, 0.0]
const FACE_RECT := Rect2(0, 0, 120, 120)
const BAR_RECT := Rect2(126, 54, 514, 39)
## Bar of the special move, under the health.
const METER_RECT := Rect2(126, 99, 330, 21)
const METER_COLOR := Color("4ab8f0")
const METER_FULL_COLOR := Color("f08cff")
const METER_HOT_COLOR := Color("ff7a2a")
## Part of the bar that it goes up in a second, and flashes per second when it is full.
const METER_SPEED := 1.2
const METER_BLINKS := 4.0
const PAW_PIXEL := 6.0
const PAW_GAP := 42.0
## The health that was just lost stays for a moment and then leaves.
const LOST_WAIT := 0.4
const LOST_SPEED := 0.6
const MIN_COMBO := 2
const COMBO_POP := 1.5
const COMBO_POP_TIME := 0.15
## Seconds that the name of a combo is seen, and that it takes to leave.
const NAME_TIME := 1.1
const NAME_FADE := 0.25

@export var tag := "P1"
@export var color := Color("ff5a4a")
@export var is_mirrored := false

## In a free fight the combo does not make the hits stronger.
var shows_multiplier := true

var _character: CharacterData
var _is_alternate := false
var _health := 1.0
var _shown_health := 1.0
var _wait := 0.0
var _meter := 0.0
var _shown_meter := 0.0
var _hot_meter := 0.0
var _full_time := 0.0
var _rounds_won := 0
var _combo := 0
var _damage := 0
var _tween: Tween
var _name_tween: Tween

@onready var _face: TextureRect = %Face
@onready var _name_label: Label = %NameLabel
@onready var _combo_label: Label = %ComboLabel
@onready var _damage_label: Label = %DamageLabel
@onready var _combo_name_label: Label = %ComboNameLabel


func _ready() -> void:
	_face.flip_h = is_mirrored
	_face.position = _mirror(Rect2(_face.position, _face.size)).position
	for label: Label in [_name_label, _combo_label, _damage_label, _combo_name_label]:
		if is_mirrored:
			label.position.x = size.x - label.position.x - label.size.x * label.scale.x
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if is_mirrored:
		# It grows from its right side, that has to stay where it is.
		for label: Label in [_combo_label, _combo_name_label]:
			label.pivot_offset.x = label.size.x
			label.position.x += label.size.x * (label.scale.x - 1.0)
	show_damage(0)
	Settings.graphics_changed.connect(_show_face)


func _process(delta: float) -> void:
	if _shown_health > _health:
		_wait -= delta
		if _wait <= 0.0:
			_shown_health = maxf(_shown_health - LOST_SPEED * delta, _health)
			queue_redraw()
	if _shown_meter != _meter:
		# It is spent at once, as it is used.
		_shown_meter = minf(_shown_meter + METER_SPEED * delta, _meter)
		queue_redraw()
	if _shown_meter >= 1.0:
		_full_time += delta
		queue_redraw()
	else:
		_full_time = 0.0


func set_character(character: CharacterData, is_alternate: bool) -> void:
	_name_label.text = character.title
	_character = character
	_is_alternate = is_alternate
	_show_face()


func _show_face() -> void:
	if not _character:
		return
	var painted := ArtStyle.find(
		_character.portrait, ArtStyle.get_shown(_character.art_style as ArtStyle.Kind)
	)
	_face.texture = painted if painted else _character.portrait
	_face.texture_filter = ArtStyle.get_filter(painted != null)
	FighterLook.color(_face, _character, _is_alternate)


func show_state(fighter: FighterState) -> void:
	var health := float(fighter.health) / FighterState.MAX_HEALTH
	if health != _health or fighter.rounds_won != _rounds_won:
		if health < _health:
			_wait = LOST_WAIT
		else:
			_shown_health = health
		_health = health
		_rounds_won = fighter.rounds_won
		queue_redraw()
	_meter = float(fighter.meter) / SpecialMove.FULL
	_hot_meter = float(fighter.hot_meter) / SpecialMove.FULL
	if fighter.combo != _combo:
		_show_combo(fighter.combo)


func show_damage(damage: int) -> void:
	_damage = damage
	_damage_label.text = "DAÑO: %d" % damage


## For the damage that comes with the last hit.
func add_damage(damage: int) -> void:
	show_damage(_damage + damage)


## Name of a combo of always the same keys, when it is completed.
func show_combo_name(title: String) -> void:
	if _name_tween:
		_name_tween.kill()
	_combo_name_label.text = "¡%s!" % title
	_combo_name_label.modulate.a = 1.0
	_combo_name_label.show()
	var rest := Vector2.ONE * PIXEL
	_name_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_name_tween.tween_property(_combo_name_label, "scale", rest, COMBO_POP_TIME).from(
		rest * COMBO_POP
	)
	_name_tween.tween_interval(NAME_TIME)
	_name_tween.tween_property(_combo_name_label, "modulate:a", 0.0, NAME_FADE)
	_name_tween.tween_callback(_combo_name_label.hide)


## Only the practice needs the numbers.
func show_details(are_shown: bool) -> void:
	_damage_label.visible = are_shown


func _show_combo(combo: int) -> void:
	_combo_label.visible = combo >= MIN_COMBO
	if combo > _combo and _combo_label.visible:
		if _tween:
			_tween.kill()
		_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var rest := Vector2.ONE * PIXEL
		_tween.tween_property(_combo_label, "scale", rest, COMBO_POP_TIME).from(rest * COMBO_POP)
	_combo = combo
	_combo_label.text = "COMBO %d" % combo
	if shows_multiplier:
		_combo_label.text += "  X%.1f" % (DamageCalculator.get_percent(combo) / 100.0)


func _draw() -> void:
	_draw_box(FACE_RECT, color.darkened(0.55), color)
	_draw_box(BAR_RECT, EMPTY_COLOR, GOLD)
	var inside := BAR_RECT.grow(-PIXEL * 2.0)
	_draw_fill(inside, _shown_health, LOST_COLOR)
	_draw_fill(inside, _health, _get_health_color())
	_draw_meter()
	for i in MatchRules.ROUNDS_TO_WIN:
		var corner := Vector2(BAR_RECT.end.x - PAW_GAP * (i + 1) + 6.0, 9.0)
		var paw := _mirror(Rect2(corner, Paw.SIZE * PAW_PIXEL)).position
		Paw.draw(self, paw + Vector2.ONE * PIXEL, PAW_PIXEL, DARK)
		Paw.draw(self, paw, PAW_PIXEL, PAW_COLOR if i < _rounds_won else PAW_REST_COLOR)
	var tag_at := _mirror(Rect2(FACE_RECT.position.x, FACE_RECT.end.y - 6.0, 120, 30))
	MenuText.draw(self, tag, tag_at.get_center(), 2.0, color.lightened(0.35))


## Dark edge, frame and background.
func _draw_box(rect: Rect2, background: Color, frame: Color) -> void:
	var box := _mirror(rect)
	draw_rect(box.grow(PIXEL), DARK)
	draw_rect(box, frame)
	draw_rect(box.grow_individual(0, -box.size.y / 2.0, 0, 0), frame.lerp(GOLD_SHADOW, 0.6))
	draw_rect(box.grow(-PIXEL), DARK)
	draw_rect(box.grow(-PIXEL * 2.0), background)


## It flashes when it is full. The heat of the lava is the last to be spent.
func _draw_meter() -> void:
	# Full, it has another color even if it does not flash.
	var can_flash := _full_time > 0.0 and not Settings.flashes
	var is_lit := can_flash and fmod(_full_time * METER_BLINKS, 1.0) < 0.5
	_draw_box(METER_RECT, EMPTY_COLOR, Color.WHITE if is_lit else GOLD)
	var inside := METER_RECT.grow(-PIXEL * 2.0)
	var fill := METER_FULL_COLOR if _full_time > 0.0 else METER_COLOR
	_draw_fill(inside, _shown_meter, fill.lightened(0.4) if is_lit else fill)
	_draw_fill(inside, minf(_hot_meter, _shown_meter), METER_HOT_COLOR)


## It empties towards the face, with a light over it and a shadow under it.
func _draw_fill(inside: Rect2, part: float, fill: Color) -> void:
	var width := ceilf(inside.size.x * part / PIXEL) * PIXEL
	if width <= 0.0:
		return
	var rect := Rect2(inside.position, Vector2(minf(width, inside.size.x), inside.size.y))
	draw_rect(_mirror(rect), fill)
	var edge := minf(PIXEL * 2.0, inside.size.y / 3.0)
	draw_rect(_mirror(Rect2(rect.position, Vector2(rect.size.x, edge))), fill.lightened(0.45))
	var shadow := Rect2(rect.position.x, rect.end.y - edge, rect.size.x, edge)
	draw_rect(_mirror(shadow), fill.darkened(0.3))


func _get_health_color() -> Color:
	var colors := SAFE_HEALTH_COLORS if Settings.has_safe_colors else HEALTH_COLORS
	for i in HEALTH_LIMITS.size():
		if _health > HEALTH_LIMITS[i]:
			return colors[i]
	return colors.back()


func _mirror(rect: Rect2) -> Rect2:
	if is_mirrored:
		rect.position.x = size.x - rect.end.x
	return rect
