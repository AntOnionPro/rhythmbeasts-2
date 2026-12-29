class_name SongEffects
extends RefCounted
## What the combos of the song do to the stage and to the rival, once they are completed.


## [param hit] is the one that completes it.
static func complete(state: FightState, hit: FightEvent, stage: StageData) -> FightEvent:
	var event := FightEvent.new(FightEvent.Type.SONG_COMBO, hit.fighter)
	event.pattern = hit.pattern
	var attacker := state.fighters[hit.fighter]
	match hit.pattern.effect:
		SongPattern.Effect.BURST:
			_burst(state, event, stage)
		SongPattern.Effect.PETALS:
			HitEffects.end_attack(attacker, FighterState.Status.DANCING)
			attacker.status_steps = PetalDance.END_STEPS
			PetalDance.start(state, hit.fighter, hit.pattern.bonus_damage)
		SongPattern.Effect.HUNT:
			HitEffects.end_attack(attacker, FighterState.Status.HUNTING)
			SkyHunt.start(state, hit.fighter, hit.pattern.bonus_damage)
			_sound_drum(state, hit.fighter)
		SongPattern.Effect.STORM:
			HitEffects.end_attack(attacker, FighterState.Status.CASTING)
			attacker.status_steps = AcidStorm.CAST_STEPS
			AcidStorm.start(state, hit.fighter, hit.pattern.bonus_damage)
		_:
			HitEffects.end_attack(attacker, FighterState.Status.CASTING)
			attacker.status_steps = FloorFlames.CAST_STEPS
			FloorFlames.start(state, hit.fighter, stage)
			state.flame_damage = hit.pattern.bonus_damage
	return event


## Must be called when the beat changes.
static func advance_beat(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	SkyHunt.advance_beat(state)
	AcidStorm.advance_beat(state)
	if not PetalDance.advance_beat(state, stage):
		return
	_sound_drum(state, state.dance_owner)
	events.append(FightEvent.new(FightEvent.Type.DRUM, state.dance_owner))


## Must be called on each step. None of them can be blocked nor hurts who started it.
static func resolve(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	_resolve_flames(state, stage, events)
	_resolve_gusts(state, stage, events)
	_resolve_hunt(state, stage, events)
	_resolve_storm(state, stage, events)


static func stop(state: FightState, stage: StageData) -> void:
	FloorFlames.stop(state)
	PetalDance.stop(state)
	SkyHunt.stop(state, stage)
	AcidStorm.stop(state)


## The drum sounds alone, without its wave pushing anybody.
static func _sound_drum(state: FightState, owner: int) -> void:
	Drum.sound(state, owner)
	state.wave_has_pushed = true


## The stage throws the rival up. Its damage is not multiplied.
static func _burst(state: FightState, event: FightEvent, stage: StageData) -> void:
	var victim := state.fighters[1 - event.fighter]
	event.damage = event.pattern.bonus_damage
	victim.health = maxi(victim.health - event.damage, 0)
	victim.status_steps = PatternTracker.BURST_STUN_STEPS
	victim.velocity_y = -PatternTracker.BURST_LIFT
	state.burst_steps = 1
	# The hit is pushing them: it comes out where they will be.
	state.burst_x = stage.clamp_x(victim.x + victim.push_speed * victim.push_steps)
	state.burst_y = stage.get_floor_y(state.burst_x, victim.y)


static func _resolve_flames(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	FloorFlames.advance(state, stage)
	if not state.flame_steps:
		return
	var victim := state.fighters[1 - state.flame_owner]
	if not FightSimulation.can_be_hit(victim) or not FloorFlames.reaches(state, stage, victim):
		return
	state.flame_has_hit = true
	var event := FightEvent.new(FightEvent.Type.BURN, victim.index)
	_hurt(victim, event, state.flame_damage, FloorFlames.STUN_STEPS)
	victim.velocity_y = -FloorFlames.LIFT
	events.append(event)


## The dance ends a bit after the last one.
static func _resolve_gusts(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	if state.dance_owner == FightState.NOBODY:
		return
	var dancer := state.fighters[state.dance_owner]
	if state.dance_beats and dancer.status == FighterState.Status.DANCING:
		dancer.status_steps = PetalDance.END_STEPS
	var victim := state.fighters[1 - state.dance_owner]
	if not PetalDance.move(state, stage, _get_body(victim)):
		return
	var event := FightEvent.new(FightEvent.Type.PETALS, state.dance_owner)
	_hurt(victim, event, state.dance_damage, PetalDance.STUN_STEPS)
	var distance := -victim.facing * PetalDance.PUSH_DISTANCE
	HitEffects.push(victim, distance, FightSimulation.PUSH_STEPS)
	events.append(event)


static func _resolve_hunt(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	if state.hunt_owner == FightState.NOBODY:
		return
	var victim := state.fighters[1 - state.hunt_owner]
	var owner := state.hunt_owner
	if not SkyHunt.advance(state, stage, _get_body(victim)):
		return
	var event := FightEvent.new(FightEvent.Type.HUNT, owner)
	_hurt(victim, event, state.hunt_damage, SkyHunt.STUN_STEPS)
	events.append(event)


static func _resolve_storm(state: FightState, stage: StageData, events: Array[FightEvent]) -> void:
	if state.storm_owner == FightState.NOBODY:
		return
	var victim := state.fighters[1 - state.storm_owner]
	var event := FightEvent.new(FightEvent.Type.ACID, state.storm_owner)
	if not AcidStorm.advance(state, stage, _get_body(victim)):
		return
	_hurt(victim, event, state.storm_damage, AcidStorm.STUN_STEPS)
	events.append(event)


static func _hurt(victim: FighterState, event: FightEvent, damage: int, steps: int) -> void:
	event.damage = damage
	victim.health = maxi(victim.health - damage, 0)
	HitEffects.interrupt(victim, steps)


## Without area if nothing can hit it.
static func _get_body(fighter: FighterState) -> Rect2i:
	if not FightSimulation.can_be_hit(fighter):
		return Rect2i()
	return FightSimulation.get_body_rect(fighter)
