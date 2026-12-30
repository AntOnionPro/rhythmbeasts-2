class_name ScoreBox
extends RefCounted
## How it went, at the end of a fight or a practice.

const DARK := Color("120c1c")
const GOLD := Color("dcb478")
const PAPER := Color("fff4dc")
const TITLE := Color("ffd25a")


## [param hits] is the name of what is counted.
static func draw(
	canvas: CanvasItem, box: Rect2, title: String, hits: String, game: HarvestGame
) -> void:
	draw_frame(canvas, box)
	var middle := box.get_center().x
	MenuText.draw(canvas, title, Vector2(middle, box.position.y + 16), 1.0, TITLE)
	var rows: Array[PackedStringArray] = [
		[hits, "%d / %d" % [game.count_cut(), game.notes.size()]],
		["Perfectos", str(game.count_perfect())],
		["Mejor racha", str(game.best_streak)],
	]
	for i in rows.size():
		var top := box.position.y + 34.0 + i * 13.0
		AlbumText.draw(canvas, rows[i][0], Vector2(box.position.x + 40, top), PAPER)
		var value := rows[i][1]
		var left := box.end.x - 40.0 - AlbumText.get_width(value)
		AlbumText.draw(canvas, value, Vector2(left, top), PAPER)
	var keys := Controls.fill("{accept}  Volver al pueblo      {attack_3_other}  Repetir")
	AlbumText.draw_centered(canvas, keys, Vector2(middle, box.end.y - 15), GOLD)


static func draw_frame(canvas: CanvasItem, box: Rect2) -> void:
	canvas.draw_rect(box.grow(2.0), GOLD)
	canvas.draw_rect(box.grow(1.0), DARK)
