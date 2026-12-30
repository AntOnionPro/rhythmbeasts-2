class_name DojoOverlay
extends Node2D
## What is drawn over the dojo: the rings that close, the life of both, and how it went.
## It has the pixels of the dojo.

const SIZE := Vector2(480, 270)
const DARK := Color("120c1c")
const PAPER := Color("fff4dc")
const GOLD := Color("dcb478")
const YELLOW := Color("ffd25a")
const CANE: Array[Color] = [Color("4c9444"), Color("84c458"), Color("c6ec8c")]
const RIVAL: Array[Color] = [Color("7c5cb0"), Color("a884dc"), Color("d8c0fc")]
const TEXT_TIME := 1.3
const KIM_BAR := Vector2(16, 24)
const SUGI_BAR := Vector2(344, 24)
const BAR := Vector2(120, 9)
const RESULTS := Rect2(120, 58, 240, 96)
## First beat of each one, and what it says.
const LESSONS: Array[Array] = [
	[96.0, "¡DEFIÉNDETE!"],
	[99.5, "{attack_1}   CÚBRETE"],
	[106.2, "{attack_2}   AGÁCHATE"],
	[111.2, "{attack_3}   SALTA"],
	[116.0, ""],
	[129.4, "¡TU TURNO!"],
	[132.6, ""],
	[159.2, "¡LA ÚLTIMA!"],
	[162.4, ""],
]
const LESSON_PLACE := Vector2(240, 56)

var world: DojoWorld
var game: DojoGame
var beat := 0.0
var is_fighting := false
var has_results := false


func show_beat(new_beat: float) -> void:
	beat = new_beat
	queue_redraw()


func _draw() -> void:
	if not game:
		return
	if has_results:
		_draw_results()
	if not is_fighting:
		return
	_draw_movie_bars()
	if beat > DojoChart.FALL_BEAT + 2.0:
		return
	if world.get_freeze(beat) < 0.05:
		_draw_lives()
	# The next one goes over the others.
	for i in range(game.results.size() - 1, -1, -1):
		if game.results[i] == HarvestGame.Result.PENDING:
			HitRing.draw(self, _get_place(i), game.notes[i].y, game.notes[i].x - beat)
	_draw_result()
	_draw_lesson()


func _get_place(index: int) -> Vector2:
	return world.camera.unproject_position(world.get_hit_place(index)).round()


func _draw_result() -> void:
	var next := game.get_next()
	var last := game.results.size() - 1 if next < 0 else next - 1
	if last < 0:
		return
	var age: float = beat - game.moments[last]
	if age > TEXT_TIME:
		return
	var result := game.results[last]
	var place := _get_place(last)
	if game.is_cut(last):
		HitRing.draw_burst(self, place, age)
	var top := Vector2(240, 122) - Vector2(0, 8.0 * minf(age * 3.0, 1.0))
	_write(HarvestOverlay.TEXTS[result], top, HarvestOverlay.TEXT_COLORS[result])


func _draw_lesson() -> void:
	var current := -1
	for i in LESSONS.size():
		if beat >= LESSONS[i][0]:
			current = i
	if current < 0 or not LESSONS[current][1]:
		return
	var text := Controls.fill(LESSONS[current][1])
	var part := smoothstep(0.0, 0.5, beat - LESSONS[current][0])
	var size := Vector2((MenuText.get_width(text, 1.0) + 28.0) * part, 24)
	ScoreBox.draw_frame(self, Rect2(LESSON_PLACE - size / 2.0, size))
	if part >= 1.0:
		MenuText.draw(self, text, LESSON_PLACE + Vector2(0, 1), 1.0, PAPER)


func _draw_lives() -> void:
	_write_small("KIM", KIM_BAR - Vector2(0, 14))
	ScoreBox.draw_frame(self, Rect2(KIM_BAR, BAR))
	# A cane with a joint for each miss that he can take.
	var width := BAR.x / DojoGame.LIFE
	var is_low := game.life <= 2 and fmod(beat, 1.0) < 0.5
	for i in game.life:
		var part := Rect2(KIM_BAR + Vector2(width * i, 0), Vector2(width - 1.0, BAR.y))
		draw_rect(part, Color("e85848") if is_low else CANE[1])
		draw_rect(Rect2(part.position, Vector2(part.size.x, 2)), CANE[2])
		draw_rect(Rect2(part.position + Vector2(0, BAR.y - 2), Vector2(part.size.x, 2)), CANE[0])
	var name_width := AlbumText.get_width("SUGI")
	_write_small("SUGI", SUGI_BAR + Vector2(BAR.x - name_width, -14))
	ScoreBox.draw_frame(self, Rect2(SUGI_BAR, BAR))
	var left := roundf(BAR.x * game.get_rival_life())
	var corner := SUGI_BAR + Vector2(BAR.x - left, 0)
	draw_rect(Rect2(corner, Vector2(left, BAR.y)), RIVAL[1])
	draw_rect(Rect2(corner, Vector2(left, 2)), RIVAL[2])
	draw_rect(Rect2(corner + Vector2(0, BAR.y - 2), Vector2(left, 2)), RIVAL[0])
	if game.streak >= 3:
		var text := "RACHA %d" % game.streak
		var place := Vector2(SIZE.x - 10.0 - MenuText.get_width(text, 1.0) / 2.0, 256)
		_write(text, place - Vector2(0, roundf(2.0 * fmod(beat, 1.0))), YELLOW)


## Like in the cinema, while the last kick stops in the air.
func _draw_movie_bars() -> void:
	var height := roundf(30.0 * minf(world.get_freeze(beat) * 3.0, 1.0))
	draw_rect(Rect2(0, 0, SIZE.x, height), DARK)
	draw_rect(Rect2(0, SIZE.y - height, SIZE.x, height), DARK)


func _draw_results() -> void:
	ScoreBox.draw(self, RESULTS, "¡SUGI TE APRUEBA!", "A tiempo", game)


func _write_small(text: String, corner: Vector2) -> void:
	for x in range(-1, 2):
		for y in range(-1, 2):
			AlbumText.draw(self, text, corner + Vector2(x, y), DARK)
	AlbumText.draw(self, text, corner, PAPER)


func _write(text: String, middle: Vector2, color: Color) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), 1.0, DARK)
	MenuText.draw(self, text, middle, 1.0, color)
