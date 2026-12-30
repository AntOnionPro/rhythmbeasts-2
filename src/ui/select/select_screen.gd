extends Control
## Chooses the fighter, the rival and the stage, in that order.

enum Phase { PLAYER, RIVAL, VERSUS, STAGE, READY }

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const FIGHT_SCENE := "res://src/fight/fight_test.tscn"
const LAUNCH_SCENE := "res://src/launch/launch_fight.tscn"
const PLAYER_CURSOR := "P1"
const RIVAL_CURSOR := "P2"
const STAGE_CURSOR := ""
const CURSOR_COLORS: Dictionary[String, Color] = {
	PLAYER_CURSOR: Color("ff5a4a"),
	RIVAL_CURSOR: Color("5cb4ea"),
	STAGE_CURSOR: Color("ffd25a"),
}
const TITLES: Dictionary[Phase, String] = {
	Phase.PLAYER: "ELIGE A TU PELEADOR",
	Phase.RIVAL: "ELIGE A TU RIVAL",
	Phase.VERSUS: "",
	Phase.STAGE: "ELIGE EL ESCENARIO",
	Phase.READY: "",
}
const HINT := "MOVER: {move_left} {move_right}    ELEGIR: {accept}    VOLVER: {cancel}"
const RIVAL_HINT := (
	"MOVER: {move_left} {move_right}    DIFICULTAD: {up} {move_down}\n"
	+ "ELEGIR: {accept}    VOLVER: {cancel}"
)
## The one with two lines starts higher.
const HINT_Y := 1030.0
const RIVAL_HINT_Y := 994.0
const CPU_TAG := "CPU"
## All that is known about the locked ones.
const LOCKED_TEXT := "?"
const RANDOM_TEXT := "ALEATORIO"
const LUCK_TEXT := "QUE DECIDA LA SUERTE"
## Pictures that the cursor goes through before it stops, each one slower than the last.
const ROLL_HOPS := 10
const ROLL_TIMES := Vector2(0.045, 0.15)
## Time to see what came out.
const ROLL_WAIT := 0.5
## Beats that each stage is seen behind the random one.
const SHUFFLE_BEATS := 2.0
const SHAKE_DISTANCE := 12.0
const HALL_GLOW := 0.08
const FLASH_ALPHA := 0.5
const FLASH_TIME := 0.35
const HIT_SHAKE_TIME := 0.3
const NAME_SCALE := 4.0
const NAME_TIME := 0.22
## Beats that both fighters take to crash, and then the time to see it.
const CHARGE_BEATS := 2
const VERSUS_TIME := 1.1
const VERSUS_SHAKE := 24.0
const BOARD_DROP := 420.0
const BOARD_TIME := 0.25
## The fight takes less to load, but the advice has to be read.
const READY_TIME := 2.4
const LOADING_FADE := 0.25
const MUSIC_TAIL := 1.6

@export var song: SongData
@export var characters: Array[CharacterData] = []
@export var stages: Array[StageData] = []

var phase := Phase.PLAYER

## What each picture is. The one in the middle is null: the random one.
var _character_slots: Array[CharacterData] = []
var _stage_slots: Array[StageData] = []
var _index := 0
var _is_rolling := false
var _shuffle_step := 0
var _tween: Tween
var _hit_shake := 0.0
var _loader := StyleLoader.new()
var _hit_shake_distance := 0.0

@onready var _music: Conductor = %Music
@onready var _hall: TextureRect = %Hall
@onready var _board: Control = %Board
@onready var _characters_panel: Control = %CharactersPanel
@onready var _stages_panel: Control = %StagesPanel
@onready var _characters_row: SelectRow = %CharactersRow
@onready var _stages_row: SelectRow = %StagesRow
@onready var _figures: Array[SelectFigure] = [%PlayerFigure, %RivalFigure]
@onready var _styles: SelectStyles = %Styles
@onready var _names: Array[Label] = [%PlayerName, %RivalName]
@onready var _title: Label = %Title
@onready var _info: Control = %Info
@onready var _versus: Control = %Versus
@onready var _showcase: StageShowcase = %Showcase
@onready var _stage_texts: Control = %StageTexts
@onready var _stage_name: Label = %StageName
@onready var _stage_info: Label = %StageInfo
@onready var _hint: Label = %Hint
@onready var _difficulty: DifficultyPicker = %Difficulty
@onready var _rival_tag: Label = %RivalTag
@onready var _bars: CinemaBars = %Bars
@onready var _loading: Control = %Loading
@onready var _paws: LoadingPaws = %Paws
@onready var _flash: ColorRect = %Flash
@onready var _panel_home := _characters_panel.position.x
@onready var _name_homes := _names.map(func(label: Label) -> Vector2: return label.position)


func _ready() -> void:
	_character_slots.assign(characters)
	_character_slots.insert(characters.size() / 2, null)
	_stage_slots.assign(stages)
	_stage_slots.insert(stages.size() / 2, null)
	_characters_row.is_available.assign(_character_slots.map(_is_slot_available))
	_stages_row.is_available.assign(_stage_slots.map(_is_slot_available))
	for row: SelectRow in [_characters_row, _stages_row]:
		row.colors = CURSOR_COLORS
		row.hovered.connect(_point_at)
		row.chosen.connect(_click)
	_styles.watch(_hall, _figures)
	_loader.load_characters(characters)
	_loader.load_stages(stages)
	Controls.changed.connect(_show_hint)
	_difficulty.picked.connect(_set_difficulty)
	_music.set_song(song)
	_music.play_from_beat(song.intense_parts[0].x if song.intense_parts else 0)
	_open_phase(Phase.PLAYER, _find_slot(_character_slots, MatchSetup.player))


func _process(delta: float) -> void:
	var beat := _music.get_beat_position()
	_characters_row.beat = beat
	_stages_row.beat = beat
	for figure in _figures:
		figure.beat = beat
	var pulse := pow(1.0 - fposmod(beat, 1.0), 2.0)
	_hall.self_modulate = Color.WHITE * (1.0 - HALL_GLOW + HALL_GLOW * pulse)
	_hall.self_modulate.a = 1.0
	_paws.beat = beat
	if _characters_panel.visible:
		_styles.advance(delta, _hall.position.x)
	if _stages_panel.visible:
		_showcase.show_beat(beat)
		_shuffle_stages(beat)
	_shake_panel(delta)


func _unhandled_input(event: InputEvent) -> void:
	var is_handled := true
	if Controls.is_menu_pressed(event, &"ui_left", &"move_left", true):
		_step(-1)
	elif Controls.is_menu_pressed(event, &"ui_right", &"move_right", true):
		_step(1)
	elif Controls.is_menu_pressed(event, &"ui_accept", &"attack_1"):
		_choose()
	elif event.is_action_pressed(&"ui_cancel"):
		_go_back()
	elif Controls.is_menu_pressed(event, &"ui_up", &"jump"):
		_set_difficulty(Settings.difficulty + 1)
	elif Controls.is_menu_pressed(event, &"ui_down", &"move_down"):
		_set_difficulty(Settings.difficulty - 1)
	else:
		is_handled = false
	if is_handled and is_inside_tree():
		get_viewport().set_input_as_handled()


func _step(direction: int) -> void:
	if _is_choosing():
		UiSounds.play(UiSounds.move)
		_move_to(posmod(_index + direction, _get_slots().size()), direction)


## It is chosen together with the rival.
func _set_difficulty(index: int) -> void:
	if phase != Phase.RIVAL or _is_rolling:
		return
	var before := Settings.difficulty
	Settings.set_difficulty(index)
	if Settings.difficulty != before:
		UiSounds.play(UiSounds.move)
		_difficulty.pop()


func _click(index: int) -> void:
	_point_at(index)
	_choose()


func _is_choosing() -> bool:
	return phase in [Phase.PLAYER, Phase.RIVAL, Phase.STAGE] and not _is_rolling


func _get_row() -> SelectRow:
	return _stages_row if phase == Phase.STAGE else _characters_row


func _get_slots() -> Array:
	return _stage_slots if phase == Phase.STAGE else _character_slots


## [param slot] is a character, a stage, or null for the random one.
func _is_slot_available(slot: Resource) -> bool:
	return not slot or slot.is_available


## Returns the first one if nothing was chosen yet.
func _find_slot(slots: Array, data: Resource) -> int:
	return maxi(slots.find(data), 0) if data else 0


func _point_at(index: int) -> void:
	if _is_choosing() and index != _index:
		UiSounds.play(UiSounds.move)
		_move_to(index, signi(index - _index))


## [param direction] is the side from which the new one comes.
func _move_to(index: int, direction: int) -> void:
	_index = index
	_show_choice(direction)


func _show_choice(direction := 0) -> void:
	_show_cursors()
	match phase:
		Phase.PLAYER:
			_show_character(0)
		Phase.RIVAL:
			_show_character(1)
		Phase.STAGE:
			_show_stage(direction)


func _show_cursors() -> void:
	match phase:
		Phase.PLAYER:
			_characters_row.cursors = {PLAYER_CURSOR: _index}
		Phase.RIVAL:
			var player := _find_slot(_character_slots, MatchSetup.player)
			_characters_row.cursors = {PLAYER_CURSOR: player, RIVAL_CURSOR: _index}
		Phase.STAGE:
			_stages_row.cursors = {STAGE_CURSOR: _index}


func _show_character(side: int) -> void:
	var data := _character_slots[_index]
	for label: Label in _info.get_children():
		label.visible = data != null
	(%InfoName as Label).show()
	(%Luck as Label).visible = not data
	if not data:
		_figures[side].show_random()
		_names[side].text = RANDOM_TEXT
		(%InfoName as Label).text = RANDOM_TEXT
		(%Luck as Label).text = LUCK_TEXT
		return
	var is_repeated := side == 1 and data == MatchSetup.player
	_figures[side].show_character(data, is_repeated)
	_names[side].text = _get_known(data, data.title)
	(%InfoName as Label).text = _get_known(data, data.title)
	(%Style as Label).text = _get_known(data, data.style)
	(%Strength as Label).text = _get_known(data, data.strength)
	(%Weakness as Label).text = _get_known(data, data.weakness)
	(%Genre as Label).text = _get_known(data, data.music)


func _get_known(data: CharacterData, text: String) -> String:
	return text if data.is_available else LOCKED_TEXT


func _show_stage(direction: int) -> void:
	var data := _stage_slots[_index]
	if not data:
		_stage_name.text = RANDOM_TEXT
		_stage_info.text = LUCK_TEXT
		return
	_showcase.show_stage(data, direction)
	_stage_name.text = data.title if data.is_available else LOCKED_TEXT
	_stage_info.text = data.genre if data.is_available else LOCKED_TEXT


func _choose() -> void:
	if not _is_choosing():
		return
	var slot: Resource = _get_slots()[_index]
	if not slot:
		UiSounds.play(UiSounds.choose)
		_roll()
		return
	if not _is_slot_available(slot):
		UiSounds.play(UiSounds.locked)
		_shake(_get_row())
		return
	match phase:
		Phase.PLAYER:
			MatchSetup.player = _character_slots[_index]
			_show_chosen(0)
			_open_phase(Phase.RIVAL, _find_slot(_character_slots, MatchSetup.rival))
		Phase.RIVAL:
			MatchSetup.rival = _character_slots[_index]
			_show_chosen(1)
			_show_versus()
		Phase.STAGE:
			MatchSetup.stage = _stage_slots[_index]
			UiSounds.play(UiSounds.stage)
			_start_fight()


## The cursor goes through the pictures and stops in one that can be chosen.
func _roll() -> void:
	var slots := _get_slots()
	var results := range(slots.size()).filter(
		func(i: int) -> bool: return slots[i] and slots[i].is_available
	)
	var result: int = results.pick_random()
	_is_rolling = true
	_hint.hide()
	_stop_animation()
	_tween = create_tween()
	for hop in range(1, ROLL_HOPS + 1):
		_tween.tween_callback(_hop.bind(posmod(result - ROLL_HOPS + hop, slots.size())))
		_tween.tween_interval(lerpf(ROLL_TIMES.x, ROLL_TIMES.y, float(hop) / ROLL_HOPS))
	_tween.tween_callback(_move_to.bind(result, 1))
	_tween.tween_interval(ROLL_WAIT)
	_tween.tween_callback(_choose_result)


func _hop(index: int) -> void:
	UiSounds.play(UiSounds.move)
	_index = index
	_show_cursors()


func _choose_result() -> void:
	_is_rolling = false
	_choose()


## Behind the random stage all of them are seen, one after the other.
func _shuffle_stages(beat: float) -> void:
	var step := floori(beat / SHUFFLE_BEATS)
	if step == _shuffle_step:
		return
	_shuffle_step = step
	if _is_choosing() and not _stage_slots[_index]:
		var available := stages.filter(_is_slot_available)
		_showcase.show_stage(available[posmod(step, available.size())], 1)


func _go_back() -> void:
	if _is_rolling or phase == Phase.READY:
		return
	UiSounds.play(UiSounds.back)
	match phase:
		Phase.PLAYER:
			Transition.change_scene(MENU_SCENE, _music)
		Phase.RIVAL:
			_figures[1].clear()
			_names[1].text = ""
			_open_phase(Phase.PLAYER, _find_slot(_character_slots, MatchSetup.player))
		Phase.VERSUS:
			_return_to_rival()
		Phase.STAGE:
			Transition.cover(_return_to_rival)


func _return_to_rival() -> void:
	_stop_animation()
	_board.position.y = 0.0
	for figure in _figures:
		figure.return_home()
	_open_phase(Phase.RIVAL, _find_slot(_character_slots, MatchSetup.rival))


func _open_phase(next: Phase, index: int) -> void:
	phase = next
	_index = index
	_title.text = TITLES[phase]
	_characters_panel.visible = phase != Phase.STAGE
	_stages_panel.visible = phase == Phase.STAGE
	_info.visible = phase in [Phase.PLAYER, Phase.RIVAL]
	_versus.visible = false
	_hint.visible = _is_choosing()
	_show_hint()
	_hint.position.y = RIVAL_HINT_Y if phase == Phase.RIVAL else HINT_Y
	_difficulty.visible = phase == Phase.RIVAL
	_rival_tag.visible = phase != Phase.RIVAL
	_rival_tag.text = CPU_TAG
	if phase == Phase.VERSUS:
		_rival_tag.text += ": " + Settings.get_difficulty().title
	_show_choice()


## The fighter hits, its side lights up and its name falls.
func _show_chosen(side: int) -> void:
	UiSounds.play(UiSounds.fighter)
	_figures[side].celebrate()
	_flash_screen(CURSOR_COLORS[PLAYER_CURSOR if side == 0 else RIVAL_CURSOR])
	_hit_shake = 1.0
	_hit_shake_distance = SHAKE_DISTANCE
	create_tween().tween_method(_scale_name.bind(side), 2.0, 1.0, NAME_TIME).set_trans(
		Tween.TRANS_BACK
	)


## Keeps the middle of the name in its place.
func _scale_name(amount: float, side: int) -> void:
	var label := _names[side]
	label.scale = Vector2.ONE * NAME_SCALE * amount
	label.position = _name_homes[side] + label.size * NAME_SCALE * (1.0 - amount) / 2.0


func _show_hint() -> void:
	_hint.text = Controls.fill(RIVAL_HINT if phase == Phase.RIVAL else HINT)


func _flash_screen(color: Color) -> void:
	_flash.color = color
	_flash.modulate.a = FLASH_ALPHA * Settings.get_flash_strength()
	create_tween().tween_property(_flash, "modulate:a", 0.0, FLASH_TIME)


## Both run to the middle and crash on a beat.
func _show_versus() -> void:
	_open_phase(Phase.VERSUS, _index)
	var beat := _music.get_beat_position()
	var beats := ceilf(beat) - beat + CHARGE_BEATS
	var time := beats * BeatClock.seconds_per_beat(song.bpm)
	_stop_animation()
	_tween = create_tween()
	_tween.tween_property(_board, "position:y", BOARD_DROP, BOARD_TIME).set_trans(Tween.TRANS_BACK)
	_tween.parallel().tween_callback(_charge.bind(time - BOARD_TIME)).set_delay(BOARD_TIME)
	_tween.tween_interval(time - BOARD_TIME)
	_tween.tween_callback(_crash)
	_tween.tween_property(_versus, "scale", Vector2.ONE, 0.2).from(Vector2.ONE * 2.5)
	_tween.tween_interval(VERSUS_TIME)
	if MatchSetup.is_launch:
		_tween.tween_callback(Transition.change_scene.bind(LAUNCH_SCENE, _music))
	else:
		_tween.tween_callback(Transition.cover.bind(_open_stages))


func _charge(time: float) -> void:
	for figure in _figures:
		figure.charge(time)


func _crash() -> void:
	UiSounds.play(UiSounds.versus)
	_versus.show()
	_flash_screen(Color.WHITE)
	_hit_shake = 1.0
	_hit_shake_distance = VERSUS_SHAKE


func _open_stages() -> void:
	_showcase.prepare(stages)
	_showcase.set_styles([MatchSetup.player, MatchSetup.rival])
	ResourceLoader.load_threaded_request(FIGHT_SCENE)
	_open_phase(Phase.STAGE, _find_slot(_stage_slots, MatchSetup.stage))


## The stage stays on the screen: the fight starts over it.
func _start_fight() -> void:
	phase = Phase.READY
	_title.text = ""
	_hint.hide()
	(%LoadingTitle as Label).text = MatchSetup.stage.title
	(%Tip as Label).text = MatchSetup.stage.tip
	_showcase.approach(READY_TIME)
	_stop_animation()
	_tween = create_tween()
	_tween.tween_property(_stage_texts, "modulate:a", 0.0, LOADING_FADE)
	(
		_tween
		. parallel()
		. tween_property(_stages_row, "position:y", BOARD_DROP, LOADING_FADE)
		. as_relative()
	)
	_tween.tween_property(_bars, "amount", 1.0, LOADING_FADE)
	_tween.tween_property(_loading, "modulate:a", 1.0, LOADING_FADE)
	_tween.tween_interval(READY_TIME - LOADING_FADE * 4.0)
	_tween.tween_callback(_wait_for_fight)


func _wait_for_fight() -> void:
	while (
		ResourceLoader.load_threaded_get_status(FIGHT_SCENE)
		== ResourceLoader.THREAD_LOAD_IN_PROGRESS
	):
		await get_tree().process_frame
	_tween = create_tween()
	_tween.tween_property(_loading, "modulate:a", 0.0, LOADING_FADE)
	_tween.tween_callback(_open_fight)


func _open_fight() -> void:
	var fight := (ResourceLoader.load_threaded_get(FIGHT_SCENE) as PackedScene).instantiate()
	Transition.fade_out_copy(_music, MUSIC_TAIL)
	MatchSetup.give_stage_view(_showcase.take_view())
	# Changing the scene in the usual way leaves a frame with nothing on the screen.
	var tree := get_tree()
	tree.root.add_child(fight)
	tree.current_scene = fight
	queue_free()


func _stop_animation() -> void:
	if _tween:
		_tween.kill()


func _shake_panel(delta: float) -> void:
	_hit_shake = maxf(_hit_shake - delta / HIT_SHAKE_TIME, 0.0)
	var reach := _hit_shake * _hit_shake * _hit_shake_distance * float(Settings.has_shake)
	var offset := Vector2(randf_range(-reach, reach), randf_range(-reach, reach)).snappedf(3.0)
	_characters_panel.position = Vector2(_panel_home, 0) + offset


## What is locked cannot be chosen.
func _shake(row: Control) -> void:
	if row.has_meta(&"shake") or not Settings.has_shake:
		return
	row.set_meta(&"shake", true)
	var home := row.position.x
	var tween := create_tween()
	for offset: float in [SHAKE_DISTANCE, -SHAKE_DISTANCE, SHAKE_DISTANCE / 2.0, 0.0]:
		tween.tween_property(row, "position:x", home + offset, 0.04)
	tween.tween_callback(row.remove_meta.bind(&"shake"))
