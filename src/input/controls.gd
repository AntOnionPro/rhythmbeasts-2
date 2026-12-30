extends Node
## Keys and buttons of each action. The player can change them, and the texts show the ones of
## what was used last. [Settings] saves them.

## Something that the texts show has changed.
signal changed

## The ones that can be changed, in the order in which they are shown.
const TITLES: Dictionary[StringName, String] = {
	&"move_left": "IZQUIERDA",
	&"move_right": "DERECHA",
	&"jump": "SALTAR",
	&"move_down": "BAJAR",
	&"attack_1": "GOLPE 1",
	&"attack_2": "GOLPE 2",
	&"attack_3": "ESPECIAL 1",
	&"attack_3_other": "ESPECIAL 2",
	&"block": "BLOQUEAR",
}
const KEYS: Dictionary[StringName, int] = {
	&"move_left": KEY_A,
	&"move_right": KEY_D,
	&"jump": KEY_W,
	&"move_down": KEY_S,
	&"attack_1": KEY_J,
	&"attack_2": KEY_I,
	&"attack_3": KEY_O,
	&"attack_3_other": KEY_K,
	&"block": KEY_P,
}
## They also work, unless they are given to another action.
const EXTRA_KEYS: Dictionary[StringName, Array] = {
	&"move_left": [KEY_LEFT],
	&"move_right": [KEY_RIGHT],
	&"jump": [KEY_UP, KEY_SPACE],
	&"move_down": [KEY_DOWN],
}
## A trigger is an axis: its number comes after this one.
const TRIGGER := 100
const BUTTONS: Dictionary[StringName, int] = {
	&"move_left": JOY_BUTTON_DPAD_LEFT,
	&"move_right": JOY_BUTTON_DPAD_RIGHT,
	&"jump": JOY_BUTTON_A,
	&"move_down": JOY_BUTTON_DPAD_DOWN,
	&"attack_1": JOY_BUTTON_X,
	&"attack_2": JOY_BUTTON_Y,
	&"attack_3": JOY_BUTTON_LEFT_SHOULDER,
	&"attack_3_other": JOY_BUTTON_RIGHT_SHOULDER,
	&"block": JOY_BUTTON_B,
}
## They cannot be changed, so that the menus can always be used.
const FIXED_BUTTONS: Dictionary[StringName, int] = {
	&"ui_accept": JOY_BUTTON_A,
	&"ui_cancel": JOY_BUTTON_B,
	&"pause": JOY_BUTTON_START,
	&"tutorial_skip": JOY_BUTTON_BACK,
	&"training_rival": JOY_BUTTON_BACK,
	&"map": JOY_BUTTON_BACK,
}
const MENU_ACTIONS: Array[StringName] = [
	&"ui_left", &"ui_right", &"ui_up", &"ui_down", &"ui_accept", &"ui_cancel"
]
## They open the map of the story, unless they are given to another action.
const MAP_KEYS: Array[int] = [KEY_M, KEY_TAB]
const FORBIDDEN_KEYS: Array[int] = [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]
const FORBIDDEN_BUTTONS: Array[int] = [JOY_BUTTON_START, JOY_BUTTON_BACK, JOY_BUTTON_GUIDE]
const KEY_NAMES: Dictionary[int, String] = {
	KEY_SPACE: "ESPACIO",
	KEY_LEFT: "FLECHA IZQ",
	KEY_RIGHT: "FLECHA DER",
	KEY_UP: "FLECHA ARR",
	KEY_DOWN: "FLECHA ABA",
	KEY_ENTER: "ENTER",
	KEY_ESCAPE: "ESC",
	KEY_BACKSPACE: "BORRAR",
}
## Names of the buttons of each kind of pad, by a part of its name. The first one is for the rest.
const PAD_NAMES: Dictionary[String, Dictionary] = {
	"":
	{0: "A", 1: "B", 2: "X", 3: "Y", 4: "VIEW", 6: "MENU", 9: "LB", 10: "RB", 104: "LT", 105: "RT"},
	"PS":
	{
		0: "CRUZ",
		1: "CÍRCULO",
		2: "CUADRADO",
		3: "TRIÁNGULO",
		4: "SELECT",
		6: "START",
		9: "L1",
		10: "R1",
		104: "L2",
		105: "R2",
	},
	"NINTENDO":
	{0: "B", 1: "A", 2: "Y", 3: "X", 4: "-", 6: "+", 9: "L", 10: "R", 104: "ZL", 105: "ZR"},
}
const SHARED_PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_DPAD_UP: "ARR",
	JOY_BUTTON_DPAD_DOWN: "ABA",
	JOY_BUTTON_DPAD_LEFT: "IZQ",
	JOY_BUTTON_DPAD_RIGHT: "DER",
}
const SONY_WORDS: Array[String] = ["PS", "DUALS", "SONY", "PLAYSTATION"]
const NINTENDO_WORDS: Array[String] = ["NINTENDO", "SWITCH", "JOY-CON"]
## How far the stick has to go to count as the pad, and how close to the middle to stop.
const STICK_ON := 0.5
const STICK_OFF := 0.35
const TRIGGER_ON := 0.5

var keys: Dictionary[StringName, int] = KEYS.duplicate()
var buttons: Dictionary[StringName, int] = BUTTONS.duplicate()
## Whether a pad was used last.
var is_pad := false:
	set(value):
		if value != is_pad:
			is_pad = value
			changed.emit()

var _device := 0
## Directions of the stick that are held, by the button of the pad that does the same.
var _held := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	InputMap.add_action(&"pause")
	InputMap.action_add_event(&"pause", _create_key(KEY_ESCAPE))
	InputMap.add_action(&"map")
	for key in MAP_KEYS:
		InputMap.action_add_event(&"map", _create_key(key))
	for action in FIXED_BUTTONS:
		InputMap.action_add_event(action, _create_button(FIXED_BUTTONS[action]))
	# The stick presses the buttons of the pad, so it must not count twice.
	for action: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion:
				InputMap.action_erase_event(action, event)
	Input.joy_connection_changed.connect(_change_connection)
	_apply()


func _input(event: InputEvent) -> void:
	var motion := event as InputEventJoypadMotion
	if event is InputEventKey:
		is_pad = false
	elif event is InputEventJoypadButton:
		_use_pad(event.device)
	elif motion and motion.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		_follow_stick(motion)
	elif motion and absf(motion.axis_value) > TRIGGER_ON:
		_use_pad(event.device)


## Returns the code of a key that can be given to an action, or -1.
static func get_key_code(event: InputEvent) -> int:
	var key := event as InputEventKey
	if not key or not key.pressed or key.echo:
		return -1
	var code: int = key.physical_keycode if key.physical_keycode else key.keycode
	var is_function := code >= KEY_F1 and code <= KEY_F35
	return -1 if code in FORBIDDEN_KEYS or is_function or not code else code


## The same for a button or a trigger of a pad.
static func get_button_code(event: InputEvent) -> int:
	var button := event as InputEventJoypadButton
	if button and button.pressed and button.button_index not in FORBIDDEN_BUTTONS:
		return button.button_index
	var motion := event as InputEventJoypadMotion
	if motion and motion.axis >= JOY_AXIS_TRIGGER_LEFT and motion.axis_value > TRIGGER_ON:
		return TRIGGER + motion.axis
	return -1


## Gives a key or a button to an action. If another one had it, they are exchanged, and it
## returns that one.
func bind(action: StringName, code: int, for_pad: bool) -> StringName:
	var codes := buttons if for_pad else keys
	var other: Variant = codes.find_key(code)
	if other != null and other != action:
		codes[other] = codes[action]
	codes[action] = code
	_apply()
	return other if other != null and other != action else &""


func reset() -> void:
	keys = KEYS.duplicate()
	buttons = BUTTONS.duplicate()
	_apply()


func save() -> Dictionary:
	return {"keys": keys, "buttons": buttons}


## If something is missing, repeated or broken, everything of that device has its first value.
func restore(saved: Variant) -> void:
	var values: Dictionary = saved if saved is Dictionary else {}
	keys = _read(values.get("keys"), KEYS)
	buttons = _read(values.get("buttons"), BUTTONS)
	_apply()


## Changes each {action} of a text for its key or its button.
func fill(text: String) -> String:
	var names := {}
	for action: StringName in TITLES:
		names[action] = get_text(action)
	# In the menus the pad is always used with the same buttons.
	names["up"] = get_button_text(JOY_BUTTON_DPAD_UP) if is_pad else get_text(&"jump")
	names["accept"] = _get_fixed_text(&"ui_accept", "ENTER")
	names["cancel"] = _get_fixed_text(&"ui_cancel", "ESC")
	names["skip"] = _get_fixed_text(&"tutorial_skip", "ENTER")
	names["rival"] = _get_fixed_text(&"training_rival", "F3")
	return text.format(names)


func get_text(action: StringName, for_pad := is_pad) -> String:
	return get_button_text(buttons[action]) if for_pad else get_key_text(keys[action])


func get_key_text(code: int) -> String:
	if code in KEY_NAMES:
		return KEY_NAMES[code]
	# What is written on the key depends on the keyboard. Without a screen there is none.
	var label := KEY_NONE
	if DisplayServer.get_name() != "headless":
		label = DisplayServer.keyboard_get_label_from_physical(code as Key)
	var text := OS.get_keycode_string(label if label else code as Key).to_upper()
	for letter in text:
		if not MenuText.FONT.has_char(letter.unicode_at(0)):
			return OS.get_keycode_string(code as Key).to_upper()
	return text


func get_button_text(code: int) -> String:
	if code in SHARED_PAD_NAMES:
		return SHARED_PAD_NAMES[code]
	var names: Dictionary = PAD_NAMES[_get_pad_kind(Input.get_joy_name(_device))]
	return names.get(code, "BOTÓN %d" % code)


## Returns whether the event does [param menu_action] in a menu. The key of [param action] also
## does it, unless it already does something else there.
static func is_menu_pressed(
	event: InputEvent, menu_action: StringName, action: StringName, allows_echo := false
) -> bool:
	if event.is_action_pressed(menu_action, allows_echo):
		return true
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return false
	if MENU_ACTIONS.any(func(other: StringName) -> bool: return event.is_action(other)):
		return false
	return event.is_action_pressed(action, allows_echo)


## Only with a pad, and if the player wants it.
func vibrate(strength: float, time: float) -> void:
	if is_pad and Settings.has_vibration:
		Input.start_joy_vibration(_device, strength, strength, time)


func _get_fixed_text(action: StringName, key: String) -> String:
	return get_button_text(FIXED_BUTTONS[action]) if is_pad else key


static func _get_pad_kind(pad_name: String) -> String:
	var upper := pad_name.to_upper()
	if NINTENDO_WORDS.any(func(word: String) -> bool: return word in upper):
		return "NINTENDO"
	return "PS" if SONY_WORDS.any(func(word: String) -> bool: return word in upper) else ""


func _use_pad(device: int) -> void:
	if device != _device:
		_device = device
		changed.emit()
	is_pad = true


func _change_connection(device: int, is_connected_now: bool) -> void:
	if device != _device or is_connected_now:
		return
	# Nothing would release them.
	for button: JoyButton in _held.keys():
		_press_direction(device, button, false)
	is_pad = false


func _follow_stick(motion: InputEventJoypadMotion) -> void:
	var is_x := motion.axis == JOY_AXIS_LEFT_X
	var sides: Array[JoyButton] = [
		JOY_BUTTON_DPAD_LEFT if is_x else JOY_BUTTON_DPAD_UP,
		JOY_BUTTON_DPAD_RIGHT if is_x else JOY_BUTTON_DPAD_DOWN,
	]
	for i in sides.size():
		var amount := motion.axis_value * (1 if i else -1)
		if amount > STICK_ON and sides[i] not in _held:
			_press_direction(motion.device, sides[i], true)
		elif amount < STICK_OFF and sides[i] in _held:
			_press_direction(motion.device, sides[i], false)


func _press_direction(device: int, button: JoyButton, is_pressed: bool) -> void:
	if is_pressed:
		_held[button] = true
	else:
		_held.erase(button)
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = is_pressed
	Input.parse_input_event(event)


func _apply() -> void:
	for action in TITLES:
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, _create_key(keys[action]))
		for extra: int in EXTRA_KEYS.get(action, []):
			if extra not in keys.values():
				InputMap.action_add_event(action, _create_key(extra))
		InputMap.action_add_event(action, _create_button(buttons[action]))
	changed.emit()


static func _create_key(code: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code as Key
	event.device = -1
	return event


static func _create_button(code: int) -> InputEvent:
	if code >= TRIGGER:
		var motion := InputEventJoypadMotion.new()
		motion.axis = (code - TRIGGER) as JoyAxis
		motion.axis_value = 1.0
		motion.device = -1
		return motion
	var event := InputEventJoypadButton.new()
	event.button_index = code as JoyButton
	event.device = -1
	return event


static func _read(
	saved: Variant, defaults: Dictionary[StringName, int]
) -> Dictionary[StringName, int]:
	var codes: Dictionary[StringName, int] = {}
	for action in defaults:
		var code: Variant = saved.get(action) if saved is Dictionary else null
		if not code is float or code < 0 or roundi(code) in codes.values():
			return defaults.duplicate()
		codes[action] = roundi(code)
	return codes
