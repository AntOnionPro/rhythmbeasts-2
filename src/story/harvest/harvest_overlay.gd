class_name HarvestOverlay
extends Node2D
## What is drawn over the grove: the rings that close, the leaves that jump and the
## lessons. It has the pixels of the grove.

const SIZE := Vector2(480, 270)
const DARK := Color("120c1c")
const PAPER := Color("fff4dc")
const LEAVES: Array[Color] = [
	Color("b4e670"), Color("74c252"), Color("3f9a48"), Color("dcf79a"), Color("f6a8c8")
]
const TEXT_TIME := 1.5
const TEXTS: Dictionary[HarvestGame.Result, String] = {
	HarvestGame.Result.PERFECT: "¡PERFECTO!",
	HarvestGame.Result.GOOD: "¡BIEN!",
	HarvestGame.Result.EARLY: "MUY PRONTO",
	HarvestGame.Result.LATE: "¡AUCH!",
	HarvestGame.Result.WRONG: "¡ESA NO!",
}
const TEXT_COLORS: Dictionary[HarvestGame.Result, Color] = {
	HarvestGame.Result.PERFECT: Color("ffd25a"),
	HarvestGame.Result.GOOD: Color("b4e670"),
	HarvestGame.Result.EARLY: Color("ffa08c"),
	HarvestGame.Result.LATE: Color("ffa08c"),
	HarvestGame.Result.WRONG: Color("ffa08c"),
}
## First beat of each one, and what it says. {actions} are changed for their keys.
const LESSONS: Array[Array] = [
	[0.5, "PRESIONA LA TECLA\nCUANDO EL ARO SE CIERRE"],
	[7.0, "{attack_1}   PATADA BAJA"],
	[21.5, "{attack_2}   PATADA ALTA"],
	[33.5, "¡AHORA LAS DOS!"],
	[47.0, "{attack_3}   PATADA VOLADORA"],
	[57.5, "{attack_3_other}   PATADA GIRATORIA"],
	[66.0, "¡AHORA TODAS!"],
	[84.5, "¡NO TE DETENGAS!"],
	[93.0, "¡LA ÚLTIMA!"],
	[96.3, ""],
]
const LESSON_PLACE := Vector2(240, 26)
const LESSON_LINE := 24.0
## Over the head of Kim, from the side.
const RESULT_TOP := 146.0
const EDGE := 10.0

var world: HarvestWorld
var game: HarvestGame
var beat := 0.0
var has_ended := false


func show_beat(new_beat: float) -> void:
	beat = new_beat
	queue_redraw()


func _draw() -> void:
	if not game:
		return
	_draw_leaves()
	_draw_bars()
	if has_ended:
		return
	# The next one goes over the others.
	for i in range(game.results.size() - 1, -1, -1):
		if game.results[i] == HarvestGame.Result.PENDING:
			var place := _get_screen_place(world.get_hit_place(i))
			HitRing.draw(self, place, game.notes[i].y, game.notes[i].x - beat)
	for i in game.results.size():
		if game.results[i] != HarvestGame.Result.PENDING:
			_draw_result(i)
	_draw_lesson()
	_draw_counts()


func _draw_result(index: int) -> void:
	var age: float = beat - game.moments[index]
	if age > TEXT_TIME:
		return
	var result := game.results[index]
	var middle := _get_screen_place(world.get_hit_place(index))
	if game.is_cut(index):
		HitRing.draw_burst(self, middle, age)
	if index != game.get_next() - 1 and game.get_next() >= 0:
		return
	var place := middle
	place.y = RESULT_TOP - 8.0 * minf(age * 3.0, 1.0)
	if HarvestChart.NOTES[index].y == HarvestChart.Kick.FLY:
		place.y -= HarvestChart.HOP_HEIGHT
	place = place.clamp(Vector2(60, 62), SIZE - Vector2(60, 20))
	_write(TEXTS[result], place, TEXT_COLORS[result], 1.0)


func _draw_lesson() -> void:
	var current := -1
	for i in LESSONS.size():
		if beat >= LESSONS[i][0]:
			current = i
	if current < 0 or not LESSONS[current][1]:
		return
	var age: float = beat - LESSONS[current][0]
	var text := Controls.fill(LESSONS[current][1])
	var lines := text.split("\n")
	var width := 0.0
	for line in lines:
		width = maxf(width, MenuText.get_width(line, 1.0) + 28.0)
	var part := smoothstep(0.0, 0.5, age)
	var corner := LESSON_PLACE - Vector2(width * part, LESSON_LINE) / 2.0
	var box := Rect2(corner, Vector2(width * part, LESSON_LINE + 17.0 * (lines.size() - 1)))
	draw_rect(box.grow(2.0), Color("dcb478"))
	draw_rect(box.grow(1.0), DARK)
	if part >= 1.0:
		for i in lines.size():
			MenuText.draw(self, lines[i], LESSON_PLACE + Vector2(0, 1 + 17 * i), 1.0, PAPER)


func _draw_counts() -> void:
	var text := "CAÑAS %d" % game.count_cut()
	_write(text, Vector2(EDGE + MenuText.get_width(text, 1.0) / 2.0, 256), PAPER, 1.0)
	if game.streak >= 3:
		var next_age := beat - floorf(beat)
		text = "RACHA %d" % game.streak
		var right := SIZE.x - EDGE - MenuText.get_width(text, 1.0) / 2.0
		_write(text, Vector2(right, 256 - roundf(2.0 * (1.0 - next_age))), Color("ffd25a"), 1.0)


## They depend on the cane and on its age, so they need no memory.
func _draw_leaves() -> void:
	for i in game.results.size():
		if game.results[i] == HarvestGame.Result.PENDING:
			continue
		var age: float = (beat - game.moments[i]) * 0.4
		if age > 1.3:
			continue
		var is_last := i == game.results.size() - 1 and game.is_cut(i)
		if is_last:
			age = minf(age, 0.14) + maxf(beat - HarvestChart.FALL_BEAT, 0.0) * 0.4
		_throw_leaves(i, _get_screen_place(world.get_hit_place(i)), age, 26 if is_last else 14)


func _throw_leaves(index: int, middle: Vector2, age: float, count: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = index * 37 + 5
	for i in count:
		var speed := Vector2(random.randf_range(-70, 130), random.randf_range(-130, 20))
		var place := middle + speed * age * (1.0 - age * 0.25) + Vector2(0, 95.0 * age * age)
		place.x += sin(age * 9.0 + i) * 4.0
		var is_turned := sin(age * 14.0 + i * 2.0) > 0.0
		var size := Vector2(2, 4) if is_turned else Vector2(5, 2)
		draw_rect(Rect2(place.round(), size), LEAVES[random.randi() % LEAVES.size()])


## Like in the cinema, while the last kick stops in the air.
func _draw_bars() -> void:
	var height := roundf(30.0 * minf(world.get_freeze(beat) * 3.0, 1.0))
	draw_rect(Rect2(0, 0, SIZE.x, height), DARK)
	draw_rect(Rect2(0, SIZE.y - height, SIZE.x, height), DARK)


func _write(text: String, middle: Vector2, color: Color, scale_factor: float) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), scale_factor, DARK)
	MenuText.draw(self, text, middle, scale_factor, color)


func _get_screen_place(place: Vector3) -> Vector2:
	if world.camera.is_position_behind(place):
		return Vector2(-200, -200)
	return world.camera.unproject_position(place).round()
