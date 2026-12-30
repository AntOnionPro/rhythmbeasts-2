class_name CouncilScreen
extends Control
## At night, the council sends Kim, Bo and Mei to look at the beach in secret.

signal item_closed

const PATIO_SCENE := "res://src/story/patio/patio_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
## The part of the story that ends here.
const PART := "council"
## Name and face of each one.
const HANA := ["HANA", 6]
const BO := ["BO", 7]
const MEI := ["MEI", 8]
const WALK_SPEED := 62.0
## An item cannot be closed before this, in seconds.
const ITEM_TIME := 0.7
const CALM_DB := -9.0
const SILENCE_DB := -50.0
const SILENCE_TIME := 1.7

@export var song: AudioStream
@export var door_sound: SoundData
@export var light_sound: SoundData
@export var item_sound: SoundData
@export var fan_sound: SoundData
@export var chew_sound: SoundData

var _is_leaving := false
var _item_age := 0.0
var _was_flashing := false

@onready var _music: AudioStreamPlayer = %Music
@onready var _sounds: SoundPlayer = %Sounds
@onready var _house: CouncilHouse = %House
@onready var _dialogue: DialogueBox = %Dialogue
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	var stream := song.duplicate() as AudioStreamOggVorbis
	stream.loop = true
	_music.stream = stream
	_music.volume_db = CALM_DB
	_music.play()
	_play()


func _process(delta: float) -> void:
	_item_age += delta
	var is_flashing := _house.has_flashes and CouncilHouse.is_flashing(_house._flash_time)
	# It is only heard while Hana talks about it.
	if is_flashing and not _was_flashing and _house._flash_time < CouncilHouse.FLASH_PERIOD:
		_sounds.play(light_sound)
	_was_flashing = is_flashing


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_pause.open()
	elif event.is_action_pressed(&"attack_1") or event.is_action_pressed(&"ui_accept"):
		if _dialogue.is_open:
			_dialogue.advance()
		elif _house.item != CouncilHouse.Item.NONE and _item_age > ITEM_TIME:
			_house.show_item(CouncilHouse.Item.NONE)
			item_closed.emit()
	else:
		return
	get_viewport().set_input_as_handled()


func _play() -> void:
	await _come_in()
	await _plan()
	await _give_cane()
	await _give_fans()
	await _give_food()
	_leave()


func _come_in() -> void:
	await _wait(0.6)
	_sounds.play(door_sound)
	_house.is_walking = true
	while _house.kim_x < CouncilHouse.KIM_PLACE:
		await get_tree().process_frame
		var step := WALK_SPEED * get_process_delta_time()
		_house.kim_x = minf(_house.kim_x + step, CouncilHouse.KIM_PLACE)
	_house.is_walking = false
	await _wait(0.5)
	_house.hana = &"hana_talks"
	await _say(HANA, "Llegas tarde, Kim. ¿Otra vez cargándole el bambú a tu vecina?")
	_house.hana = &"hana"
	# He does not say a word until the river.
	_house.kim = &"kim_nod"
	await _wait(0.9)
	_house.kim = &"kim"
	await _wait(0.4)


func _plan() -> void:
	_house.start_flashes()
	_house.hana = &"hana_talks"
	await _say(HANA, "Llevamos semanas viendo luces en la playa. Queremos saber qué traman.")
	_house.hana = &"hana_serious"
	await _say(HANA, "Irán en secreto.")
	_house.hana = &"hana"
	_house.bo = &"bo_asks"
	await _say(BO, "¿Tan en secreto que puedo no ir?")
	_house.bo = &"bo_freezes"
	_house.mei = &"mei_talks"
	await _say(MEI, "Preparan una invasión. Es obvio.")
	_house.mei = &"mei"
	_house.bo = &"bo"


func _give_cane() -> void:
	_house.hana = &"hana_talks"
	await _say(HANA, "Por eso van a mirar, no a pelear.")
	_house.hana = &"hana_cane"
	await _say(HANA, "Kim, este bastón es para defenderte.")
	_house.hana = &"hana"
	_house.kim = &"kim_takes"
	await _show_item(CouncilHouse.Item.CANE)
	_house.kim = &"kim_cane"
	await _wait(0.5)


func _give_fans() -> void:
	_house.hana = &"hana_fans"
	await _say(HANA, "Y estos abanicos...")
	# Everybody waits for something terrible.
	_house.hana = &"hana_serious"
	_house.bo = &"bo_freezes"
	_house.mei = &"mei_doubts"
	var tween := create_tween().set_parallel()
	tween.tween_property(_music, "volume_db", SILENCE_DB, 0.25)
	tween.tween_property(_house, "drama", 1.0, 0.35)
	await _wait(SILENCE_TIME)
	_house.hana = &"hana_fans"
	await _say(HANA, "...por si hace calor.")
	_house.drama = 0.0
	_music.volume_db = CALM_DB
	_house.hana = &"hana"
	await _show_item(CouncilHouse.Item.FANS)
	_house.kim = &"kim_fan"
	for i in 4:
		_sounds.play(fan_sound)
		await _wait(0.34)


func _give_food() -> void:
	_house.mei = &"mei"
	_house.bo = &"bo_asks"
	await _say(BO, "¿Y para mí?")
	_house.kim = &"kim_cane"
	_house.bo = &"bo_freezes"
	_house.hana = &"hana_talks"
	await _say(HANA, "Tú llevas la comida.")
	_house.hana = &"hana"
	await _wait(0.7)
	_house.bo = &"bo_accepts"
	await _say(BO, "Acepto la misión.")
	_house.bo = &"bo"
	_sounds.play(chew_sound)
	_house.mei = &"mei_doubts"
	await _wait(1.1)


func _show_item(item: CouncilHouse.Item) -> void:
	_item_age = 0.0
	_sounds.play(item_sound)
	_house.show_item(item)
	await item_closed


func _leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	Progress.finish(PART)
	Transition.change_scene(PATIO_SCENE, _music)


func _say(speaker: Array, text: String) -> void:
	await _dialogue.say(speaker[0], text, speaker[1])


func _wait(seconds: float) -> void:
	# A tween ends with its node, so nothing goes on after leaving.
	var clock := create_tween()
	clock.tween_interval(seconds)
	await clock.finished
