class_name LaunchHud
extends Control
## Damage and lives of both fighters, combos, warnings and the result of a launch fight.

const PIXEL := 3.0
const DARK := Color("0c0916")
const GOLD := Color("dc9a3a")
const PAPER := Color("fff4dc")
const WARNING_COLOR := Color("ff7a2a")
const SPENT := Color("4a3a58")
const PLAYER_COLORS: Array[Color] = [Color("ff5a4a"), Color("4ab8f0")]
## The more damage, the redder. Each one ends in its limit.
const DAMAGE_COLORS: Array[Color] = [
	Color("fff4dc"), Color("ffd25a"), Color("ff8a2a"), Color("f0483c"), Color("c0203a")
]
const DAMAGE_LIMITS: Array[int] = [30, 70, 110, 160]
const PANEL := Vector2(384, 138)
const PANEL_MARGIN := Vector2(24, 24)
const FACE := 108.0
const POP_TIME := 0.25
const COMBO_TIME := 1.1
const TEXT_TIME := 1.1
const HINT_BEATS := 10.0
const HINT := (
	"MOVERSE: {move_left} {move_right}   SALTAR: {jump} (DOS VECES)   CAER: {move_down}"
	+ "   GOLPES: {attack_1} {attack_2}   BLOQUEAR: {block}"
)
const RULE := "A TIEMPO:  {attack_1} LO SUJETA   {attack_2} LO LANZA"
## How far from the edge of the screen the mark of who is outside is.
const MARK_MARGIN := 66.0

## Middle of the body of each fighter in the screen.
var places: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var result_amount := 0.0

var _characters: Array[CharacterData] = []
var _state: LaunchState
var _pops: Array[float] = [0.0, 0.0]
var _combos: Array[int] = [0, 0]
var _combo_times: Array[float] = [0.0, 0.0]
var _text := ""
var _text_time := 0.0
var _text_color := PAPER


func set_characters(characters: Array[CharacterData]) -> void:
	_characters = characters


func clear() -> void:
	_combo_times.fill(0.0)
	_pops.fill(0.0)
	_text_time = 0.0
	result_amount = 0.0


func show_state(state: LaunchState, delta: float) -> void:
	_state = state
	_text_time = maxf(_text_time - delta, 0.0)
	for i in _pops.size():
		_pops[i] = maxf(_pops[i] - delta, 0.0)
		_combo_times[i] = maxf(_combo_times[i] - delta, 0.0)
	queue_redraw()


func say(text: String, color := PAPER, time := TEXT_TIME) -> void:
	_text = text
	_text_color = color
	_text_time = time


## [param victim] was hit, and [param combo] is the one of the rival.
func show_hit(victim: int, combo: int) -> void:
	_pops[victim] = POP_TIME
	if combo > 1:
		_combos[1 - victim] = combo
		_combo_times[1 - victim] = COMBO_TIME


static func get_damage_color(damage: int) -> Color:
	for i in DAMAGE_LIMITS.size():
		if damage < DAMAGE_LIMITS[i]:
			return DAMAGE_COLORS[i]
	return DAMAGE_COLORS[-1]


func _draw() -> void:
	if not _state:
		return
	for i in _state.fighters.size():
		_draw_panel(i)
		_draw_combo(i)
		_draw_mark(i)
	if _state.phase == LaunchState.Phase.END:
		_draw_result()
	else:
		_draw_warning()
		_draw_hint()
	if _text_time > 0.0:
		var pop := 1.0 + maxf(_text_time - TEXT_TIME + 0.12, 0.0) * 5.0
		_write(
			_text, Vector2(size.x / 2.0, 400), 6.0 * pop, _text_color, minf(_text_time * 4.0, 1.0)
		)


func _draw_panel(index: int) -> void:
	var fighter := _state.fighters[index]
	var corner := Vector2(PANEL_MARGIN.x, size.y - PANEL_MARGIN.y - PANEL.y)
	if index:
		corner.x = size.x - PANEL_MARGIN.x - PANEL.x
	var color := PLAYER_COLORS[index]
	var panel := Rect2(corner, PANEL)
	draw_rect(panel.grow(PIXEL * 2.0), DARK)
	draw_rect(panel.grow(PIXEL), color)
	draw_rect(panel, Color(DARK, 0.92))
	var face := Rect2(corner + Vector2(15, 15), Vector2.ONE * FACE)
	draw_rect(face.grow(PIXEL), GOLD)
	draw_rect(face, color.darkened(0.55))
	var portrait := _characters[index].portrait
	if portrait:
		draw_texture_rect(portrait, face, false)
	var middle := corner.x + (PANEL.x + FACE + 15.0) / 2.0
	var pop := _pops[index] / POP_TIME
	var number := "%d%%" % fighter.damage
	var place := Vector2(middle + sin(pop * 30.0) * 9.0 * pop, corner.y + 50)
	var big := 5.0 if fighter.damage < 100 else 4.0
	_write(number, place, big + pop * 1.5, get_damage_color(fighter.damage))
	for i in LaunchFighter.LIVES:
		var at := Vector2(middle + (i - 1) * 54.0 - 15.0, corner.y + 96)
		Paw.draw(self, at + Vector2(PIXEL, PIXEL), 6.0, DARK)
		Paw.draw(self, at, 6.0, color if i < fighter.lives else SPENT)


func _draw_combo(index: int) -> void:
	var left := _combo_times[index]
	if left <= 0.0:
		return
	var at := places[index] + Vector2(0, -150.0 - (COMBO_TIME - left) * 40.0)
	at = at.clamp(Vector2(150, 230), size - Vector2(150, 260))
	var pop := maxf(left - COMBO_TIME + 0.12, 0.0) * 8.0
	_write("COMBO x%d" % _combos[index], at, 3.0 + pop, GOLD.lightened(0.35), minf(left * 4.0, 1.0))


## Shows where somebody who is out of the screen is, while they can still come back.
func _draw_mark(index: int) -> void:
	var fighter := _state.fighters[index]
	var is_seen := Rect2(Vector2.ZERO, size).grow(-10.0).has_point(places[index])
	if is_seen or fighter.status == LaunchFighter.Status.OUT:
		return
	var edge := Vector2.ONE * MARK_MARGIN
	var at := places[index].clamp(edge, size - edge)
	var way := (places[index] - at).normalized()
	var tip := at + way * 60.0
	var wing := way.orthogonal() * 24.0
	draw_colored_polygon([tip, at + way * 30.0 + wing, at + way * 30.0 - wing], DARK)
	var face := Rect2(at - Vector2.ONE * 36.0, Vector2.ONE * 72.0)
	draw_rect(face.grow(PIXEL * 2.0), DARK)
	draw_rect(face.grow(PIXEL), PLAYER_COLORS[index])
	draw_rect(face, DARK)
	if _characters[index].portrait:
		draw_texture_rect(_characters[index].portrait, face, false)


## The arrows tell where the hole is going to pull.
func _draw_warning() -> void:
	if not LaunchStage.is_warning(_state.clock):
		return
	var part := fposmod(_state.clock / 1000.0, 1.0)
	var side := _state.pull_side
	var middle := Vector2(size.x / 2.0, 300)
	_write("¡EL AGUJERO DESPIERTA!", middle, 3.0, WARNING_COLOR, 1.0 - part * 0.5)
	for i in 3:
		var alpha := clampf(1.0 - absf(part * 3.0 - i), 0.25, 1.0)
		var at := middle + Vector2(side * (490.0 + i * 60.0), 0)
		for edge: float in [6.0, 0.0]:
			var reach := 24.0 + edge
			var points: PackedVector2Array = [
				at + Vector2(-side * reach, -reach),
				at + Vector2(side * reach, 0),
				at + Vector2(-side * reach, reach),
			]
			draw_colored_polygon(points, Color(DARK if edge else WARNING_COLOR, alpha))


func _draw_hint() -> void:
	var left := HINT_BEATS - _state.clock / 1000.0
	if left <= 0.0:
		return
	var alpha := minf(left, 1.0)
	_write(Controls.fill(HINT), Vector2(size.x / 2.0, 40), 2.0, PAPER, alpha)
	_write(Controls.fill(RULE), Vector2(size.x / 2.0, 82), 2.0, GOLD.lightened(0.3), alpha)


func _draw_result() -> void:
	if result_amount <= 0.0:
		return
	var bar := 150.0 * smoothstep(0.0, 1.0, result_amount)
	draw_rect(Rect2(0, 0, size.x, bar), DARK)
	var title := "EMPATE"
	var color := PAPER
	if _state.winner != LaunchState.NOBODY:
		title = "¡GANA %s!" % _characters[_state.winner].title.to_upper()
		color = PLAYER_COLORS[_state.winner].lightened(0.25)
	var middle := size.x / 2.0
	_write(title, Vector2(middle, bar - 88.0), 6.0, color, result_amount)
	if result_amount >= 1.0:
		var options := Controls.fill("{accept}: OTRA VEZ     {cancel}: MENÚ")
		_write(options, Vector2(middle, 196), 2.0, PAPER)


## With an edge, to read it over anything.
func _write(text: String, middle: Vector2, pixel: float, color: Color, alpha := 1.0) -> void:
	for way: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2.ONE]:
		MenuText.draw(self, text, middle + way * PIXEL, pixel, Color(DARK, alpha))
	MenuText.draw(self, text, middle, pixel, Color(color, alpha))
