class_name MoveList
extends Control
## Moves of a character, one under the other and with their keys. The name of each group is only
## beside its first one.

signal selected(move: MoveInfo)

const ROW_HEIGHT := 66.0
const SECTION_TITLES: Dictionary[MoveInfo.Section, String] = {
	MoveInfo.Section.ATTACKS: "GOLPES",
	MoveInfo.Section.COMBOS: "COMBOS",
	MoveInfo.Section.SPECIAL: "ESPECIAL",
	MoveInfo.Section.OWN: "PROPIO",
	MoveInfo.Section.SONG: "CANCIÓN",
}
const SECTION_COLORS: Dictionary[MoveInfo.Section, Color] = {
	MoveInfo.Section.ATTACKS: Color("ff9a6a"),
	MoveInfo.Section.COMBOS: Color("ffd25a"),
	MoveInfo.Section.SPECIAL: Color("d58aff"),
	MoveInfo.Section.OWN: Color("7ae0a0"),
	MoveInfo.Section.SONG: Color("6ac8ff"),
}
const TITLE_X := 226.0
const PADDING := 16.0
const TEXT_SCALE := 2.0
const ROW_COLOR := Color(0.1, 0.06, 0.18, 0.75)
const SELECTED_COLOR := Color(0.26, 0.15, 0.42, 0.95)
const REST_TEXT := Color("cfc3e2")
const SECRET_TEXT := Color("80709c")
const MARK_WIDTH := 6.0
const PAW_PIXEL := 3.0
const PAW_EDGE := 2.0
const HALF_BEAT_WIDTH := 22.0

var moves: Array[MoveInfo] = []
var index := 0


func _ready() -> void:
	Controls.changed.connect(queue_redraw)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var row := floori(event.position.y / ROW_HEIGHT)
		if row != index and row >= 0 and row < moves.size():
			UiSounds.play(UiSounds.move)
			select(row)


## It stays in the same place if there is one there.
func show_moves(new_moves: Array[MoveInfo]) -> void:
	moves = new_moves
	select(clampi(index, 0, moves.size() - 1))


func select(new_index: int) -> void:
	index = new_index
	queue_redraw()
	selected.emit(moves[index])


## Goes around when it ends.
func step(direction: int) -> void:
	UiSounds.play(UiSounds.move)
	select(posmod(index + direction, moves.size()))


func _draw() -> void:
	for i in moves.size():
		_draw_row(i)


func _draw_row(i: int) -> void:
	var move := moves[i]
	var top := i * ROW_HEIGHT
	var middle := top + ROW_HEIGHT / 2.0
	var color := SECTION_COLORS[move.section]
	if i == 0 or moves[i - 1].section != move.section:
		_draw_text(SECTION_TITLES[move.section], Vector2(0, middle), color)
	var is_selected := i == index
	var row := Rect2(TITLE_X, top + 3.0, size.x - TITLE_X, ROW_HEIGHT - 6.0)
	draw_rect(row, SELECTED_COLOR if is_selected else ROW_COLOR)
	draw_rect(Rect2(row.position, Vector2(MARK_WIDTH, row.size.y)), color)
	if is_selected:
		draw_rect(row, color, false, 2.0)
	var text_color := Color.WHITE if is_selected else REST_TEXT
	if move.is_secret:
		text_color = SECRET_TEXT
	_draw_text(move.title, Vector2(TITLE_X + PADDING * 1.5, middle), text_color)
	var right := Vector2(size.x - PADDING, middle)
	if move.pattern:
		_draw_rhythm(move.pattern, right)
	else:
		KeyCaps.draw(self, move.keys, right)


func _draw_text(text: String, left: Vector2, color: Color) -> void:
	var middle := left + Vector2(MenuText.get_width(text, TEXT_SCALE) / 2.0, 0)
	MenuText.draw(self, text, middle, TEXT_SCALE, color)


## A paw for each hit, as far from the others as they sound.
func _draw_rhythm(pattern: SongPattern, right: Vector2) -> void:
	var last: int = pattern.notes.back()
	var paw := Paw.SIZE * PAW_PIXEL
	var corner := right - Vector2(last * HALF_BEAT_WIDTH + paw.x, paw.y / 2.0)
	for note in pattern.notes:
		var at := (corner + Vector2(note * HALF_BEAT_WIDTH, 0)).round()
		Paw.draw(self, at + Vector2.ONE * PAW_EDGE, PAW_PIXEL, Color.BLACK)
		Paw.draw(self, at, PAW_PIXEL, SECTION_COLORS[MoveInfo.Section.SONG])
