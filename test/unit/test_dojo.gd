extends GutTest

const DOJO_SCENE := preload("res://src/story/dojo/dojo_screen.tscn")
const BPM := 150.0

var _game: DojoGame


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_game = DojoGame.new(BPM)


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func test_the_moves_go_forward_and_last_half_a_minute() -> void:
	var seen: Array[int] = []
	var previous := DojoChart.START_BEAT
	for move in DojoChart.MOVES:
		assert_gt(move.x, previous)
		if move.y not in seen and move.y < DojoChart.Move.LOW:
			assert_gte(move.x - previous, 3, "there is time to see a new attack")
		seen.append(move.y)
		previous = move.x
	assert_between((DojoChart.END_BEAT - DojoChart.START_BEAT) * 60.0 / BPM, 28.0, 40.0)


func test_misses_hurt_until_he_loses() -> void:
	for i in DojoGame.LIFE:
		assert_false(_game.is_lost())
		assert_eq(_game.pass_time(_game.notes[i].x + 0.4), i)
	assert_true(_game.is_lost())
	assert_false(_game.is_won())


func test_a_streak_gives_life_back() -> void:
	_game.pass_time(_game.notes[0].x + 0.4)
	assert_eq(_game.life, DojoGame.LIFE - 1)
	for i in range(1, DojoGame.HEAL_STREAK + 1):
		_game.press(_game.notes[i].y, _game.notes[i].x)
	assert_eq(_game.life, DojoGame.LIFE)
	for i in range(DojoGame.HEAL_STREAK + 1, _game.notes.size()):
		_game.press(_game.notes[i].y, _game.notes[i].x)
	assert_eq(_game.life, DojoGame.LIFE, "never more than at the start")
	assert_true(_game.is_won())
	assert_eq(_game.get_rival_life(), 0.0)


func test_the_whole_fight_is_won() -> void:
	var screen := _open()
	await _play(screen, [5, 9, 20])
	assert_eq(screen.game.count_cut(), DojoChart.MOVES.size() - 3)
	assert_true(Progress.is_done(DojoScreen.PART))
	assert_true(await _hear(screen, DojoScreen.WON))
	assert_true(screen._has_results)


func test_missing_the_last_kick_still_wins() -> void:
	var screen := _open()
	await _play(screen, [DojoChart.MOVES.size() - 1])
	assert_true(Progress.is_done(DojoScreen.PART))
	assert_eq((screen.get_node("%World") as DojoWorld).get_freeze(163.5), 0.0)


func test_losing_starts_the_fight_again() -> void:
	var screen := _open()
	await _play(screen, range(DojoChart.MOVES.size()))
	assert_false(Progress.is_done(DojoScreen.PART))
	assert_true(screen.game.is_lost())
	assert_true(await _hear(screen, DojoScreen.LOST))
	await wait_until(func() -> bool: return screen._is_fighting, 4.0)
	assert_true(screen._is_fighting)
	assert_eq(screen.game.life, DojoGame.LIFE)


func test_sugi_speaks_before_the_fight() -> void:
	var screen: DojoScreen = DOJO_SCENE.instantiate()
	add_child_autofree(screen)
	for text in DojoScreen.WELCOME:
		assert_true(await _hear(screen, text))
	await wait_until(func() -> bool: return screen._is_fighting, 4.0)
	assert_true(screen._is_fighting)


## Without the welcome.
func _open() -> DojoScreen:
	var screen: DojoScreen = DOJO_SCENE.instantiate()
	screen.has_welcome = false
	add_child_autofree(screen)
	return screen


func _play(screen: DojoScreen, missed: Array) -> void:
	screen.start()
	screen.set_process(false)
	var beat := float(DojoChart.START_BEAT)
	while screen._is_fighting:
		beat += 0.125
		var next := screen.game.get_next()
		if next >= 0 and next not in missed and beat >= screen.game.notes[next].x:
			screen.press(screen.game.notes[next].y as HarvestChart.Kick, beat)
		screen.show_beat(beat)
		if int(beat * 8.0) % 16 == 0:
			await wait_process_frames(1)
	screen.set_process(true)


## Waits for a text of Sugi, and closes it.
func _hear(screen: DojoScreen, text: String) -> bool:
	var box: DialogueBox = screen.get_node("%Dialogue")
	await wait_until(func() -> bool: return box.is_open and box._text == text, 7.0)
	var is_heard := box.is_open and box._text == text
	box.advance()
	box.advance()
	await wait_process_frames(2)
	return is_heard
