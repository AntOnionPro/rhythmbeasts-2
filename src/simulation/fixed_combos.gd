class_name FixedCombos
extends RefCounted
## Rules of the combos of always the same keys. See [ComboData].

## Room between both bodies after going over the rival.
const BEHIND_GAP := 12 * FightSimulation.UNITS_PER_PIXEL
## Steps that somebody who is pulled takes to get there.
const PULL_STEPS := 12


## Returns the number of the combo whose last hit would be this attack, or 0.
static func find(fighter: FighterState, attack: int, combos: Array[ComboData]) -> int:
	var hits: Array[int] = fighter.combo_keys.duplicate()
	hits.append(attack)
	for i in combos.size():
		var keys := combos[i].keys
		if hits.size() >= keys.size() and hits.slice(-keys.size()) == keys:
			return i + 1
	return 0


## Returns the attack that follows the combo that is closest to its end.
static func get_next_key(fighter: FighterState, combos: Array[ComboData]) -> int:
	var best := -1
	var next := 0
	for combo in combos:
		for count in range(mini(fighter.combo_keys.size(), combo.keys.size() - 1), -1, -1):
			if count > best and _ends_with(fighter.combo_keys, combo.keys.slice(0, count)):
				best = count
				next = combo.keys[count]
	return next


static func _ends_with(hits: Array[int], keys: Array[int]) -> bool:
	return keys.is_empty() or hits.slice(-keys.size()) == keys


## Must be called when an attack on time connects.
static func add_hit(fighter: FighterState) -> void:
	if fighter.finisher:
		fighter.combo_keys.clear()
		return
	fighter.combo_keys.append(fighter.attack)
	if fighter.combo_keys.size() > ComboData.MAX_KEYS:
		fighter.combo_keys.pop_front()


## Moves the fighter during the last hit. Must be called on each step, after the gravity.
static func advance(
	fighter: FighterState, rival: FighterState, combo: ComboData, stage: StageData
) -> void:
	if combo.flight_steps:
		_throw(fighter, rival, combo)
	if fighter.attack_step == combo.move_step and combo.move_steps:
		if combo.move_height:
			fighter.velocity_y = -combo.get_jump_speed()
		var distance := combo.move_distance * FightSimulation.UNITS_PER_PIXEL
		if combo.move_height and distance > 0:
			# Falling on their head, the hit would pass over them.
			var room := absi(rival.x - fighter.x) - FightSimulation.BODY_WIDTH
			distance = clampi(room, 0, distance)
		distance *= fighter.facing
		if combo.effect == ComboData.Effect.BEHIND:
			distance = _get_place_behind(fighter, rival, stage) - fighter.x
		if distance:
			HitEffects.push(fighter, distance, combo.move_steps)
	elif fighter.attack_step == combo.move_step + combo.move_steps:
		if combo.effect == ComboData.Effect.BEHIND:
			HitEffects.make_room(fighter, rival, stage)
			if rival.x != fighter.x:
				fighter.facing = signi(rival.x - fighter.x)


## It goes as far as the hit reaches in each step, and then with the rival, who may have a wall
## behind.
static func _throw(fighter: FighterState, rival: FighterState, combo: ComboData) -> void:
	var step := fighter.attack_step
	if fighter.attack_contact != FighterState.Contact.NONE:
		if step < combo.return_step:
			fighter.thrown_distance = absi(rival.x - fighter.x)
	elif step <= combo.startup_steps + combo.active_steps:
		@warning_ignore("integer_division")
		var edge := FightSimulation.BODY_WIDTH / 2
		fighter.thrown_distance = edge + combo.get_reach(step) * FightSimulation.UNITS_PER_PIXEL


## Without room behind the rival, it falls where it was.
static func _get_place_behind(fighter: FighterState, rival: FighterState, stage: StageData) -> int:
	var place := rival.x + fighter.facing * (FightSimulation.BODY_WIDTH + BEHIND_GAP)
	return place if stage.clamp_x(place) == place else fighter.x


## Whether one of them is going over the other, who does not stop them.
static func is_over(fighter: FighterState, combo: ComboData) -> bool:
	if combo.effect == ComboData.Effect.OVER:
		return fighter.attack_contact == FighterState.Contact.HIT
	return combo.effect == ComboData.Effect.BEHIND and combo.is_moving(fighter.attack_step)


## Whether an attack that connected can already be left. [param combo] is the one whose last hit
## it is, or null.
static func can_chain(fighter: FighterState, combo: ComboData) -> bool:
	if fighter.attack_contact != FighterState.Contact.HIT:
		return false
	return not combo or fighter.attack_step >= combo.chain_step


## The jump of a combo is higher and faster than the usual ones.
static func get_gravity(fighter: FighterState, combo: ComboData) -> int:
	if combo and combo.move_height and combo.is_moving(fighter.attack_step - 1):
		return combo.get_gravity()
	return FightSimulation.GRAVITY


## Must be called after the hit has stunned the rival. [param move] is the attacker when it
## connected. Returns the event of the combo.
static func complete(
	attacker: FighterState,
	victim: FighterState,
	move: FighterState,
	combo: ComboData,
	stage: StageData
) -> FightEvent:
	var event := FightEvent.new(FightEvent.Type.FIXED_COMBO, attacker.index)
	event.combo = combo
	if attacker.last_combo != move.finisher:
		event.damage = combo.bonus_damage
		victim.health = maxi(victim.health - event.damage, 0)
	attacker.last_combo = move.finisher
	if combo.lift_speed:
		victim.velocity_y = -combo.lift_speed
		victim.air_hits = 0
	if combo.effect == ComboData.Effect.OVER:
		_throw_over(attacker, victim, combo, stage)
	if combo.carries:
		var steps := maxi(combo.move_step + combo.move_steps - move.attack_step, 1)
		var distance := move.facing * combo.knockback * FightSimulation.UNITS_PER_PIXEL
		HitEffects.push(victim, distance, steps)
	if combo.pulls:
		_pull(attacker, victim)
	if combo.calls_fans:
		FanMove.call_back(attacker)
	if combo.dizzy_steps:
		WindMove.daze(victim, combo.dizzy_steps)
	if combo.burn_hits:
		Burning.start(victim, combo.burn_hits)
	return event


## Who is already beside it stays there.
static func _pull(attacker: FighterState, victim: FighterState) -> void:
	var side := signi(victim.x - attacker.x)
	var room := absi(victim.x - attacker.x) - FightSimulation.BODY_WIDTH - BEHIND_GAP
	HitEffects.push(victim, -side * maxi(room, 0), PULL_STEPS)


## The push is how far behind they fall. Without room there, they are only pushed forward.
static func _throw_over(
	attacker: FighterState, victim: FighterState, combo: ComboData, stage: StageData
) -> void:
	var distance := FightSimulation.BODY_WIDTH + combo.knockback * FightSimulation.UNITS_PER_PIXEL
	var place := attacker.x - attacker.facing * distance
	if stage.clamp_x(place) != place:
		return
	@warning_ignore("integer_division")
	var steps := 2 * combo.lift_speed / FightSimulation.GRAVITY
	HitEffects.push(victim, place - victim.x, steps)
