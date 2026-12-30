class_name PatioView
extends Node2D
## The yard of the council at night. Everything depends on the beat and on what has been judged.

const SKY := preload("res://assets/story/patio/sky.png")
const YARD := preload("res://assets/story/patio/yard.png")
const PEOPLE := preload("res://assets/story/patio/people.png")
const PANDA := preload("res://assets/characters/panda/panda.png")
const LOG := preload("res://assets/story/patio/log.png")
const LOG_SIZE := Vector2(40, 20)
const PAGODA_BASE := Vector2(236, 258)
const NIGHT := Color(0.36, 0.4, 0.72)
const KIM_PLACE := Vector2(186, 214)
const MEI_PLACE := Vector2(388, 214)
const BO_PLACE := Vector2(84, 226)
const HAND := Vector2(350, 184)
const HOP := 20.0
const WINDUP := 0.5
const HOLD := 0.55
const HURT_TIME := 0.8
const TEXT_TIME := 1.3
const GRAVITY := 420.0
const SECONDS := 0.4
const RESULTS := Rect2(110, 58, 260, 96)
const LESSON_PLACE := Vector2(240, 26)
const PAPER := Color("fff4dc")
const DARK := Color("120c1c")
const YELLOW := Color("ffd25a")
## Where the staff meets the bamboo, for each key.
const HITS: Array[Vector2] = [
	Vector2(242, 196), Vector2(240, 172), Vector2(238, 126), Vector2(240, 184)
]
## The spin breaks two at once, this far from the middle.
const PAIR := Vector2(0, 17)
## Drawing, and first frame of three: he aims, hits and holds it.
const STRIKES: Array[Array] = [[PANDA, 31], [PANDA, 36], [PEOPLE, 0], [PEOPLE, 3]]
const KIM_HURT := 42
const MEI_WAITS := 6
const MEI_AIMS := 8
const MEI_THROWS := 9
const MEI_NODS := 11
const MEI_GASPS := 12
const BO_WAITS := 13
const BO_OPENS := 14
const BO_CLAPS := 15
const BO_CHEERS := 16
const CLAP_TIME := 0.4
## First beat of each one, and what it says.
const LESSONS: Array[Array] = [
	[32.3, "¡PARTE EL BAMBÚ CON TU BASTÓN!"],
	[34.6, "{attack_1}   ESTOCADA"],
	[39.0, "{attack_2}   BASTONAZO"],
	[44.0, "{attack_3}   GOLPE SALTANDO"],
	[49.0, "{attack_3_other}   GIRO: PARTE DOS"],
	[54.2, "¡AHORA TODOS!"],
	[60.0, ""],
]

var game: HarvestGame
var beat := 0.0
var shake := 0.0
var has_ended := false


func show_beat(new_beat: float) -> void:
	beat = new_beat
	position = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)).round()
	queue_redraw()


## Place of a bamboo that is still in the air. [param left] is how many beats are left.
static func get_flight(key: int, left: float) -> Vector2:
	var part := 1.0 - left / PatioChart.FLIGHT
	var place := HAND.lerp(HITS[key], part)
	return place - Vector2(0, 4.0 * part * (1.0 - part) * 46.0)


func _draw() -> void:
	draw_texture(SKY, Vector2.ZERO)
	var size := NoharaLayout.PAGODA_SIZE
	var corner := PAGODA_BASE - Vector2(size.x / 2.0, size.y)
	draw_texture_rect_region(
		NoharaTown.PAGODAS, Rect2(corner, size), Rect2(Vector2(size.x, 0), size), NIGHT
	)
	draw_texture(YARD, Vector2.ZERO)
	if not game:
		return
	_draw_bo()
	_draw_mei()
	_draw_kim()
	for i in game.results.size():
		_draw_log(i)
	if has_ended:
		ScoreBox.draw(self, RESULTS, "PRÁCTICA TERMINADA", "Bambúes", game)
		return
	for i in range(game.results.size() - 1, -1, -1):
		if game.results[i] == HarvestGame.Result.PENDING:
			var note := game.notes[i]
			HitRing.draw(self, HITS[note.y], note.y as HarvestChart.Kick, note.x - beat)
	_draw_result()
	_draw_lesson()
	if game.streak >= 3:
		var text := "RACHA %d" % game.streak
		var right := 470.0 - MenuText.get_width(text, 1.0) / 2.0
		_write(text, Vector2(right, 256 - roundf(2.0 * fmod(beat, 1.0))), YELLOW)


func _draw_kim() -> void:
	var last := _get_last()
	var next := game.get_next()
	var sheet: Texture2D = PANDA
	var frame := floori(beat * 2.0) % 4
	var hop := 0.0
	var push := 0.0
	var age: float = beat - game.moments[last] if last >= 0 else 99.0
	if last >= 0 and not game.is_cut(last) and age < HURT_TIME:
		frame = KIM_HURT + (0 if age < 0.4 else 1)
		push = -9.0 * sin(age / HURT_TIME * PI)
	elif last >= 0 and age < HOLD:
		var strike := STRIKES[game.notes[last].y]
		sheet = strike[0]
		frame = strike[1] + (1 if age < 0.22 else 2)
		if game.notes[last].y == HarvestChart.Kick.FLY:
			hop = HOP * (1.0 - pow(age / HOLD, 2.0))
	elif next >= 0 and game.notes[next].x - beat < WINDUP:
		var strike := STRIKES[game.notes[next].y]
		sheet = strike[0]
		frame = strike[1]
		if game.notes[next].y == HarvestChart.Kick.FLY:
			hop = HOP * clampf(1.0 - (game.notes[next].x - beat) / 0.3, 0.0, 1.0)
	_draw_shadow(KIM_PLACE + Vector2(push, 0), 24.0 - hop * 0.3)
	_draw_frame(sheet, frame, KIM_PLACE + Vector2(push, -hop), false)


func _draw_mei() -> void:
	var frame := MEI_WAITS + floori(beat) % 2
	var last := _get_last()
	for note in game.notes:
		var age: float = beat - (note.x - PatioChart.FLIGHT)
		if age > -0.5 and age < 0.0:
			frame = MEI_AIMS
		elif age >= 0.0 and age < 0.6:
			frame = MEI_THROWS + (0 if age < 0.25 else 1)
			break
	if has_ended or game.get_next() < 0 and beat - game.moments[last] > 0.8:
		frame = MEI_NODS if game.count_cut() * 2 >= game.notes.size() else MEI_GASPS
	_draw_shadow(MEI_PLACE, 24.0)
	_draw_frame(PEOPLE, frame, MEI_PLACE, true)


## He claps, but never on time. At the end he takes a while to notice that it is over.
func _draw_bo() -> void:
	var frame := BO_WAITS
	_draw_shadow(BO_PLACE, 27.0)
	if has_ended:
		frame = BO_CHEERS if fmod(beat * 0.37, 1.0) < 0.6 else BO_OPENS
	for clap in PatioChart.CLAPS:
		var age := beat - clap
		if age > -0.35 and age < 0.0:
			frame = BO_OPENS
		elif age >= 0.0 and age < CLAP_TIME:
			frame = BO_CLAPS
			var place := BO_PLACE + Vector2(-34, -52 - roundf(age * 14.0))
			for x in range(-1, 2):
				for y in range(-1, 2):
					AlbumText.draw(self, "CLAP", place + Vector2(x, y), DARK)
			AlbumText.draw(self, "CLAP", place, PAPER)
	_draw_frame(PEOPLE, frame, BO_PLACE, false)


func _draw_log(index: int) -> void:
	var note := game.notes[index]
	var left: float = note.x - beat
	var middles: Array[Vector2] = [Vector2.ZERO]
	if note.y == HarvestChart.Kick.SPIN:
		middles = [-PAIR, PAIR]
	if game.results[index] == HarvestGame.Result.PENDING:
		if left > PatioChart.FLIGHT:
			return
		for middle in middles:
			# A pair leaves the hand together.
			var near := clampf(1.0 - left / PatioChart.FLIGHT, 0.0, 1.0)
			_draw_part(0, get_flight(note.y, left) + middle * near, left * 5.0 + PI / 2.0)
		return
	var time: float = (beat - game.moments[index]) * SECONDS
	if time > 1.1:
		return
	var from := HITS[note.y]
	for middle in middles:
		if game.is_cut(index):
			for half: float in [-1.0, 1.0]:
				var speed := Vector2(70.0 + half * 45.0, -120.0 - half * 25.0 + middle.y * 2.0)
				var turn := PI / 2.0 + half * time * 13.0
				_draw_part(1 if half < 0 else 2, _fall(from + middle, speed, time), turn)
		else:
			# It bounces on his face.
			var face := KIM_PLACE + Vector2(20, -44) + middle * 0.4
			_draw_part(0, _fall(face, Vector2(46, -150), time), PI / 2.0 - time * 11.0)


func _fall(from: Vector2, speed: Vector2, time: float) -> Vector2:
	return from + speed * time + Vector2(0, GRAVITY * time * time * 0.5)


func _draw_part(part: int, place: Vector2, turn: float) -> void:
	if place.y > KIM_PLACE.y + 60.0:
		return
	draw_set_transform(place.round(), turn)
	var region := Rect2(Vector2(LOG_SIZE.x * part, 0), LOG_SIZE)
	draw_texture_rect_region(LOG, Rect2(-LOG_SIZE / 2.0, LOG_SIZE), region)
	draw_set_transform(Vector2.ZERO)


func _draw_result() -> void:
	var last := _get_last()
	if last < 0:
		return
	var age: float = beat - game.moments[last]
	if age > TEXT_TIME:
		return
	if game.is_cut(last):
		HitRing.draw_burst(self, HITS[game.notes[last].y], age)
	var result := game.results[last]
	var place := Vector2(KIM_PLACE.x - 46.0, 138.0 - 8.0 * minf(age * 3.0, 1.0))
	_write(HarvestOverlay.TEXTS[result], place, HarvestOverlay.TEXT_COLORS[result])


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


func _draw_shadow(feet: Vector2, size: float) -> void:
	for i in 5:
		var half := size - absf(i - 2.0) * 5.0
		draw_rect(Rect2(feet.x - half, feet.y - 3.0 + i, half * 2.0, 1), Color(DARK, 0.42))


func _draw_frame(sheet: Texture2D, frame: int, feet: Vector2, is_turned: bool) -> void:
	var size := CouncilHouse.FRAME
	var columns := floori(sheet.get_width() / size.x)
	@warning_ignore("integer_division")
	var part := Rect2(Vector2(frame % columns, frame / columns) * size, size)
	var place := Rect2((feet - CouncilHouse.FEET).round(), size)
	if is_turned:
		place.position.x = roundf(feet.x - size.x + CouncilHouse.FEET.x)
		part.size.x = -size.x
	draw_texture_rect_region(sheet, place, part)


func _get_last() -> int:
	var next := game.get_next()
	return game.results.size() - 1 if next < 0 else next - 1


func _write(text: String, middle: Vector2, color: Color) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), 1.0, DARK)
	MenuText.draw(self, text, middle, 1.0, color)
