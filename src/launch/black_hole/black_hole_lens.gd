class_name BlackHoleLens
extends RefCounted
## The same bend as lens.gdshader, the other way around: from a place of the art to where it is
## seen. The fighters are drawn over the lens, so they are never deformed.

const ART := Vector2(640, 360)
const HOLE := Vector2(322, -46)
const FAR_WAVE := 9999.0
## How much the small hole bends what is around it, and how far.
const VISITOR_BEND := 3.2
const VISITOR_REACH := 150.0
const STEPS := 14
## Of the threads, that are not the same in each row.
const MEAN_BEND := 0.14
const MEAN_EDGE_BEND := 0.08

var time := 0.0
var wave := FAR_WAVE
var power := 0.0
var ripple := 1.0
var tilt := 0.0
var zoom := 1.05
var shift := Vector2.ZERO
var pull := 0.0
var side := 1.0
var visitor := Vector2(-900, 0)
var visitor_size := 0.0
## Less and less when the big one takes it.
var visitor_bend := VISITOR_BEND


func apply(material: ShaderMaterial) -> void:
	for value: StringName in [
		&"ripple", &"tilt", &"zoom", &"shift", &"visitor", &"visitor_size", &"visitor_bend"
	]:
		material.set_shader_parameter(value, get(value))


## Returns the place in pixels of the art, from the corner of the screen.
func get_seen(at: Vector2) -> Vector2:
	var place := at
	for i in 2:
		var away := place - HOLE
		place = at + away.normalized() * _get_push(away.length()) * ripple
	place = _go_around(place)
	place = _stretch(place)
	return ART / 2.0 + ((place - shift - ART / 2.0) * zoom).rotated(-tilt)


## The light goes around the small hole, so everything is seen a little farther from it.
func _go_around(at: Vector2) -> Vector2:
	if visitor_size <= 0.0:
		return at
	var place := at
	for i in 4:
		var away := place - visitor
		var distance := maxf(away.length(), visitor_size)
		var bend := visitor_size * visitor_size * visitor_bend / distance
		place = at + away.normalized() * bend * exp(-distance / VISITOR_REACH)
	return place


## How much the threads take what is there, from 0 to 1.
func get_strength(at: Vector2) -> float:
	return pull * pow(clampf(at.x / ART.x if side > 0.0 else 1.0 - at.x / ART.x, 0.0, 1.0), 3.0)


func _get_push(distance: float) -> float:
	var ring := distance - wave
	var push := sin(distance * 0.04 - time * 2.0) * (0.7 + power * 1.1)
	return push + exp(-ring * ring / 700.0) * 6.0 * sin(clampf(ring / 26.0, -1.57, 1.57) * 2.0)


## Out of the art there is no bend.
func _stretch(at: Vector2) -> Vector2:
	if pull <= 0.001:
		return at
	var goal := at.x / ART.x if side > 0.0 else 1.0 - at.x / ART.x
	var x := goal
	if goal > 0.0:
		var low := 0.0
		var high := 1.0
		for i in STEPS:
			x = (low + high) / 2.0
			if _bend(x) < goal:
				low = x
			else:
				high = x
		x += maxf(goal - _bend(1.0), 0.0)
	var amount := pull * pow(clampf(x, 0.0, 1.0), 5.5)
	var y := at.y - 158.0 - sin(x * 9.0 - time * 7.0) * 5.0 * amount
	return Vector2((x if side > 0.0 else 1.0 - x) * ART.x, 158.0 + y / (1.0 + 0.9 * amount * x))


func _bend(x: float) -> float:
	var amount := pull * pow(x, 5.5)
	return x - amount * MEAN_BEND - amount * amount * amount * MEAN_EDGE_BEND
