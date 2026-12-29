class_name StoryNarration
extends Control
## What the narrator tells, letter by letter, over the introduction and the map.

const LETTERS_PER_SECOND := 46.0
const WIDTH := 440.0
const LAST_LINE := 338.0
const LINE_HEIGHT := 13.0
## Between a sentence and the next one.
const GAP := 0.15
const COLOR := Color("fff4dc")
const EDGE := Color("0a0818")
## When each sentence starts and ends.
const SENTENCES: Array[Array] = [
	[
		3.0,
		8.5,
		(
			"Desde el nacimiento de los tiempos, las diferentes especies del reino animal"
			+ " buscaban su supervivencia,"
		),
	],
	[8.5, 13.0, "así como sus necesidades también defendían sus perspectivas e ideales."],
	[
		13.0,
		19.5,
		(
			"Pareciera que la naturaleza de cada especie le llevaba a desarrollar diferentes"
			+ " habilidades y tener que saciarse a como diera lugar."
		),
	],
	[19.5, 24.0, "Esto en consecuencia, implicaba la no supervivencia de todos."],
	[
		24.0,
		29.5,
		"Ese fue el motivo por el que diferentes especies se decidieron separar en poblaciones,",
	],
	[29.5, 34.7, "aquellos que compartían razonamiento no tuvieron problema en mezclarse,"],
	[34.7, 40.5, "mientras otros no podían siquiera saludar a sus pueblos vecinos."],
	[
		59.4,
		63.9,
		"Hace algunos años, las poblaciones del reino animal lograron firmar un acuerdo de paz,",
	],
	[63.9, 67.9, "esto les permitía comerciar entre sí y satisfacer sus necesidades:"],
	[67.9, 71.4, "intercambiaban cosechas, recorrían otros pueblos,"],
	[71.4, 75.9, "incluso los más jóvenes de cada pueblo iban a jugar al gran parque Central."],
]

var _sentence := ""
var _letters := 0


func show_time(time: float) -> void:
	var sentence := ""
	var letters := 0
	for one in SENTENCES:
		if time >= one[0] and time < one[1] - GAP:
			sentence = one[2]
			letters = mini(int((time - one[0]) * LETTERS_PER_SECOND), sentence.length())
	if sentence != _sentence or letters != _letters:
		_sentence = sentence
		_letters = letters
		queue_redraw()


func _draw() -> void:
	var lines := AlbumText.wrap(_sentence, WIDTH)
	var top := LAST_LINE - LINE_HEIGHT * (lines.size() - 1)
	var left := _letters
	for line in lines:
		var start := Vector2((size.x - AlbumText.get_width(line)) / 2.0, top)
		var part := line.left(maxi(left, 0))
		for x in range(-1, 2):
			for y in range(-1, 3):
				AlbumText.draw(self, part, start + Vector2(x, y), EDGE)
		AlbumText.draw(self, part, start, COLOR)
		left -= line.length()
		top += LINE_HEIGHT
