class_name MoveBook
extends RefCounted
## Everything that a character can do, in the order in which it is shown.

const SECRET_TITLE := "???"
const SECRET_SUMMARY := "Un ritmo secreto de su escenario. Se descubre golpeando con la canción."
const PATTERN_SUMMARY := "Escenario: %s. Sigue el ritmo de las huellas con cualquier golpe."
const PATTERN_KEYS := "attack_1 / attack_2"
## Steps between two beats at 140 beats per minute.
const BEAT_STEPS := 26.0
## The first press of the moves that are shown on the beat.
const FIRST_STEP := 26
const LAST_DEMO_ATTACK := 2


## [param shows_secrets] is to also tell the combos of the song that were not discovered.
static func get_moves(
	character: CharacterData, stages: Array[StageData], shows_secrets: bool
) -> Array[MoveInfo]:
	var moves: Array[MoveInfo] = []
	for section: MoveInfo.Section in MoveInfo.Section.values():
		if section == MoveInfo.Section.COMBOS:
			for combo in character.combos:
				moves.append(_describe_combo(combo))
		for move in character.moves:
			if move.section == section:
				moves.append(move)
	for stage in stages:
		for pattern in stage.get_patterns(character):
			moves.append(_describe_pattern(pattern, stage, shows_secrets))
	return moves


static func _describe_combo(combo: ComboData) -> MoveInfo:
	var move := MoveInfo.new()
	move.section = MoveInfo.Section.COMBOS
	move.title = combo.title
	move.summary = combo.summary
	var names: PackedStringArray = []
	var presses: PackedStringArray = []
	for i in combo.keys.size():
		var action := "attack_%d" % combo.keys[i]
		names.append(action)
		presses.append("%d %s" % [FIRST_STEP + roundi(i * BEAT_STEPS), action])
	move.keys = " ".join(names)
	move.demo = ", ".join(presses)
	return move


static func _describe_pattern(
	pattern: SongPattern, stage: StageData, shows_secrets: bool
) -> MoveInfo:
	var move := MoveInfo.new()
	move.section = MoveInfo.Section.SONG
	move.is_secret = not shows_secrets and not Progress.is_unlocked(pattern.stamp)
	if move.is_secret:
		move.title = SECRET_TITLE
		move.summary = SECRET_SUMMARY
		return move
	move.pattern = pattern
	move.title = pattern.title
	move.summary = PATTERN_SUMMARY % stage.title.capitalize()
	move.keys = PATTERN_KEYS
	var presses: PackedStringArray = []
	for i in pattern.notes.size():
		var attack := LAST_DEMO_ATTACK if i == pattern.notes.size() - 1 else 1
		var step := FIRST_STEP + roundi(pattern.notes[i] * BEAT_STEPS / 2.0)
		presses.append("%d attack_%d" % [step, attack])
	move.demo = ", ".join(presses)
	return move
