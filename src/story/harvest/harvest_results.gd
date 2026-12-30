class_name HarvestResults
extends Node2D
## How the harvest went, and what somebody who was watching says.

const BOX := Rect2(120, 10, 240, 92)
const SPEECH := Rect2(60, 110, 360, 46)
const LETTERS_PER_SECOND := 30.0
const DARK := Color("120c1c")
const GOLD := Color("dcb478")
const PAPER := Color("fff4dc")
## The keys of the last kicks do nothing here.
const READY_TIME := 0.8
const SPEAKER := "???"
## Part of the canes that each answer needs.
const WORDS: Array[Array] = [
	[0.9, "Tienes ritmo, muchacho. Ven al dojo."],
	[0.6, "Nada mal. El bambú te respeta... casi siempre. Ven al dojo."],
	[0.0, "Te pegó más el bambú a ti que tú a él. Ven al dojo, te hace falta."],
]

var _game: HarvestGame
var _time := 0.0


func open(game: HarvestGame) -> void:
	_game = game
	_time = 0.0
	show()


func is_ready() -> bool:
	return _time > READY_TIME


static func get_words(game: HarvestGame) -> String:
	var part := float(game.count_cut()) / HarvestChart.NOTES.size()
	for words in WORDS:
		if part >= words[0]:
			return words[1]
	return ""


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _draw() -> void:
	if not _game:
		return
	_draw_box(BOX)
	var middle := BOX.get_center().x
	MenuText.draw(
		self, "COSECHA TERMINADA", Vector2(middle, BOX.position.y + 15), 1.0, Color("ffd25a")
	)
	var rows: Array[PackedStringArray] = [
		["Cañas", "%d / %d" % [_game.count_cut(), HarvestChart.NOTES.size()]],
		["Perfectas", str(_game.count_perfect())],
		["Mejor racha", str(_game.best_streak)],
	]
	for i in rows.size():
		var top := BOX.position.y + 32.0 + i * 13.0
		AlbumText.draw(self, rows[i][0], Vector2(BOX.position.x + 40, top), PAPER)
		var value := rows[i][1]
		AlbumText.draw(
			self, value, Vector2(BOX.end.x - 40 - AlbumText.get_width(value), top), PAPER
		)
	var keys := Controls.fill("{accept}  Seguir    {attack_3_other}  Repetir    {cancel}  Mapa")
	AlbumText.draw_centered(self, keys, Vector2(middle, BOX.end.y - 15), GOLD)
	if _time < 0.6:
		return
	_draw_box(SPEECH)
	AlbumText.draw(self, SPEAKER, SPEECH.position + Vector2(12, 7), Color("ffd25a"))
	var words := get_words(_game).left(floori((_time - 0.6) * LETTERS_PER_SECOND))
	var lines := AlbumText.wrap(words, SPEECH.size.x - 24.0)
	for i in lines.size():
		AlbumText.draw(self, lines[i], SPEECH.position + Vector2(12, 20 + i * 11), PAPER)


func _draw_box(box: Rect2) -> void:
	draw_rect(box.grow(2.0), GOLD)
	draw_rect(box.grow(1.0), DARK)
