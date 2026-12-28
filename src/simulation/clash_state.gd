class_name ClashState
extends RefCounted
## Everything about the clash of both fighters. See [Clash].

var is_active := false
## Beats that have started since then. The first one is the one in which its music enters.
var beats := 0
## What the loser will receive.
var damage := 0
## For each fighter: hits on their beat, and steps since the last press.
var hits: Array[int] = [0, 0]
var idle_steps: Array[int] = [0, 0]
## Whether each fighter has failed in this step.
var has_failed: Array[bool] = [false, false]
## Hits in a row in which both attacked at once, and steps left to forget them.
var trades := 0
var trade_steps := 0
## Beats left until there can be another clash.
var rest_beats := 0


func copy() -> ClashState:
	var other := ClashState.new()
	other.is_active = is_active
	other.beats = beats
	other.damage = damage
	other.hits = hits.duplicate()
	other.idle_steps = idle_steps.duplicate()
	other.has_failed = has_failed.duplicate()
	other.trades = trades
	other.trade_steps = trade_steps
	other.rest_beats = rest_beats
	return other


func to_array() -> Array:
	var values: Array = [is_active, beats, damage, trades, trade_steps, rest_beats]
	values.append_array([hits.duplicate(), idle_steps.duplicate(), has_failed.duplicate()])
	return values
