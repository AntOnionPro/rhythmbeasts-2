extends Control
## Chooses the fighter, the rival and the stage, in that order.

enum Phase { PLAYER, RIVAL, VERSUS, STAGE, READY }

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const FIGHT_SCENE := "res://src/fight/fight_test.tscn"
const PLAYER_CURSOR := "1P"
const RIVAL_CURSOR := "CPU"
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
const LOCKED_TEXT := "PRÓXIMAMENTE"
const LOCKED_TINT := Color(0.6, 0.6, 0.68)
const VERSUS_TIME := 1.1
const FADE_TIME := 0.35
const SHAKE_DISTANCE := 12.0
const EMBERS_GLOW := 0.14

@export var song: SongData
@export var characters: Array[CharacterData] = []
@export var stages: Array[StageData] = []

var phase := Phase.PLAYER

var _index := 0
var _tween: Tween

@onready var _music: Conductor = %Music
@onready var _hall: TextureRect = %Hall
@onready var _characters_panel: Control = %CharactersPanel
@onready var _stages_panel: Control = %StagesPanel
@onready var _characters_row: SelectRow = %CharactersRow
@onready var _stages_row: SelectRow = %StagesRow
@onready var _figures: Array[SelectFigure] = [%PlayerFigure, %RivalFigure]
@onready var _names: Array[Label] = [%PlayerName, %RivalName]
@onready var _title: Label = %Title
@onready var _info: Control = %Info
@onready var _versus: Control = %Versus
@onready var _preview: TextureRect = %Preview
@onready var _stage_name: Label = %StageName
@onready var _stage_info: Label = %StageInfo
@onready var _fade: ColorRect = %Fade


func _ready() -> void:
	_characters_row.is_available.assign(
		characters.map(func(data: CharacterData) -> bool: return data.is_available)
	)
	_stages_row.is_available.assign(
		stages.map(func(data: StageData) -> bool: return data.is_available)
	)
	for row: SelectRow in [_characters_row, _stages_row]:
		row.colors = CURSOR_COLORS
		row.hovered.connect(_point_at)
		row.chosen.connect(_click)
	_music.set_song(song)
	_music.play_from_beat(song.intense_parts[0].x if song.intense_parts else 0)
	_open_phase(Phase.PLAYER, maxi(characters.find(MatchSetup.player), 0))
	_fade.modulate.a = 1.0
	create_tween().tween_property(_fade, "modulate:a", 0.0, FADE_TIME)


func _process(_delta: float) -> void:
	var beat := _music.get_beat_position()
	_characters_row.beat = beat
	_stages_row.beat = beat
	for figure in _figures:
		figure.beat = beat
	var pulse := pow(1.0 - fposmod(beat, 1.0), 2.0)
	_hall.self_modulate = Color.WHITE * (1.0 - EMBERS_GLOW + EMBERS_GLOW * pulse)
	_hall.self_modulate.a = 1.0


func _unhandled_input(event: InputEvent) -> void:
	var is_handled := true
	if event.is_action_pressed(&"ui_left", true) or event.is_action_pressed(&"move_left", true):
		_step(-1)
	elif event.is_action_pressed(&"ui_right", true) or event.is_action_pressed(&"move_right", true):
		_step(1)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack_1"):
		_choose()
	elif event.is_action_pressed(&"ui_cancel"):
		_go_back()
	else:
		is_handled = false
	if is_handled and is_inside_tree():
		get_viewport().set_input_as_handled()


func _step(direction: int) -> void:
	_point_at(posmod(_index + direction, _get_count()))


func _click(index: int) -> void:
	_point_at(index)
	_choose()


func _is_choosing() -> bool:
	return phase in [Phase.PLAYER, Phase.RIVAL, Phase.STAGE]


func _get_count() -> int:
	return stages.size() if phase == Phase.STAGE else characters.size()


func _point_at(index: int) -> void:
	if not _is_choosing() or index == _index:
		return
	_index = index
	_show_choice()


func _show_choice() -> void:
	match phase:
		Phase.PLAYER:
			_characters_row.cursors = {PLAYER_CURSOR: _index}
			_show_character(0)
		Phase.RIVAL:
			var player := characters.find(MatchSetup.player)
			_characters_row.cursors = {PLAYER_CURSOR: player, RIVAL_CURSOR: _index}
			_show_character(1)
		Phase.STAGE:
			_stages_row.cursors = {STAGE_CURSOR: _index}
			_show_stage()


func _show_character(side: int) -> void:
	var data := characters[_index]
	var is_repeated := side == 1 and data == MatchSetup.player
	_figures[side].show_character(data, _index, is_repeated)
	_names[side].text = data.title
	(%InfoName as Label).text = data.title
	(%Style as Label).text = data.style
	(%Strength as Label).text = data.strength
	(%Weakness as Label).text = data.weakness
	(%Genre as Label).text = data.music
	(%Locked as Label).text = "" if data.is_available else LOCKED_TEXT


func _show_stage() -> void:
	var data := stages[_index]
	_preview.texture = data.preview
	_preview.self_modulate = Color.WHITE if data.is_available else LOCKED_TINT
	_stage_name.text = data.title
	_stage_info.text = data.genre if data.is_available else LOCKED_TEXT


func _choose() -> void:
	if not _is_choosing():
		return
	var is_stage := phase == Phase.STAGE
	if not (stages[_index].is_available if is_stage else characters[_index].is_available):
		_shake(_stages_row if is_stage else _characters_row)
		return
	match phase:
		Phase.PLAYER:
			MatchSetup.player = characters[_index]
			_figures[0].celebrate()
			_open_phase(Phase.RIVAL, maxi(characters.find(MatchSetup.rival), 0))
		Phase.RIVAL:
			MatchSetup.rival = characters[_index]
			_figures[1].celebrate()
			_show_versus()
		Phase.STAGE:
			MatchSetup.stage = stages[_index]
			_start_fight()


func _go_back() -> void:
	match phase:
		Phase.PLAYER:
			get_tree().change_scene_to_file(MENU_SCENE)
		Phase.RIVAL:
			_figures[1].clear()
			_names[1].text = ""
			_open_phase(Phase.PLAYER, characters.find(MatchSetup.player))
		Phase.VERSUS, Phase.STAGE:
			_stop_animation()
			_open_phase(Phase.RIVAL, characters.find(MatchSetup.rival))


func _open_phase(next: Phase, index: int) -> void:
	phase = next
	_index = index
	_title.text = TITLES[phase]
	_characters_panel.visible = phase != Phase.STAGE
	_stages_panel.visible = phase == Phase.STAGE
	_info.visible = phase in [Phase.PLAYER, Phase.RIVAL]
	_versus.visible = phase == Phase.VERSUS
	_show_choice()


func _show_versus() -> void:
	_open_phase(Phase.VERSUS, _index)
	_versus.scale = Vector2.ONE * 3.0
	_versus.modulate.a = 0.0
	_stop_animation()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_versus, "scale", Vector2.ONE, 0.3)
	_tween.parallel().tween_property(_versus, "modulate:a", 1.0, 0.12)
	_tween.tween_interval(VERSUS_TIME)
	_tween.tween_callback(_open_stages)


func _open_stages() -> void:
	_open_phase(Phase.STAGE, maxi(stages.find(MatchSetup.stage), 0))


func _start_fight() -> void:
	_open_ready()
	_stop_animation()
	_tween = create_tween()
	_tween.tween_property(_fade, "modulate:a", 1.0, FADE_TIME)
	_tween.parallel().tween_property(_music, "volume_db", -40.0, FADE_TIME)
	_tween.tween_callback(get_tree().change_scene_to_file.bind(FIGHT_SCENE))


## The stage stays on the screen while it fades out.
func _open_ready() -> void:
	phase = Phase.READY
	_title.text = ""


func _stop_animation() -> void:
	if _tween:
		_tween.kill()


## What is locked cannot be chosen.
func _shake(row: Control) -> void:
	if row.has_meta(&"shake"):
		return
	row.set_meta(&"shake", true)
	var home := row.position.x
	var tween := create_tween()
	for offset: float in [SHAKE_DISTANCE, -SHAKE_DISTANCE, SHAKE_DISTANCE / 2.0, 0.0]:
		tween.tween_property(row, "position:x", home + offset, 0.04)
	tween.tween_callback(row.remove_meta.bind(&"shake"))
