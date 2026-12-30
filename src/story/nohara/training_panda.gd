class_name TrainingPanda
extends Sprite2D
## A panda that practices a martial art, with the beat of the music.

enum Pose { GUARD, PUNCH_RIGHT, PUNCH_LEFT, LOW, KICK_RIGHT, KICK_LEFT, ARMS_UP, BOW }

const SHEET := preload("res://assets/story/nohara/training.png")
## One for each half of a beat, and then again.
const ROUTINE: Array[Pose] = [
	Pose.GUARD,
	Pose.GUARD,
	Pose.PUNCH_RIGHT,
	Pose.PUNCH_RIGHT,
	Pose.GUARD,
	Pose.GUARD,
	Pose.PUNCH_LEFT,
	Pose.PUNCH_LEFT,
	Pose.LOW,
	Pose.LOW,
	Pose.ARMS_UP,
	Pose.ARMS_UP,
	Pose.PUNCH_RIGHT,
	Pose.PUNCH_LEFT,
	Pose.PUNCH_RIGHT,
	Pose.GUARD,
	Pose.LOW,
	Pose.LOW,
	Pose.KICK_RIGHT,
	Pose.KICK_RIGHT,
	Pose.GUARD,
	Pose.LOW,
	Pose.KICK_LEFT,
	Pose.KICK_LEFT,
	Pose.LOW,
	Pose.LOW,
	Pose.ARMS_UP,
	Pose.ARMS_UP,
	Pose.BOW,
	Pose.BOW,
	Pose.BOW,
	Pose.GUARD
]
## Where the fist or the foot arrives.
const HITS: Dictionary[Pose, Vector2] = {
	Pose.PUNCH_RIGHT: Vector2(24, -13),
	Pose.PUNCH_LEFT: Vector2(-24, -13),
	Pose.KICK_RIGHT: Vector2(24, -15),
	Pose.KICK_LEFT: Vector2(-24, -15)
}

var is_master := false
## The last one is always a little late.
var delay := 0.0

var _part := 0.0


func _ready() -> void:
	texture = SHEET
	hframes = Pose.size()
	vframes = 2
	offset = Vector2(0, -21)


## [param beat] is how many beats of the song have passed.
func follow(beat: float) -> void:
	var half := maxf((beat - delay) * 2.0, 0.0)
	var pose := ROUTINE[floori(half) % ROUTINE.size()]
	_part = fmod(half, 1.0)
	frame_coords = Vector2i(pose, 1 if is_master else 0)
	# Everybody goes down a little with each move.
	offset.y = -21.0 + (1.0 if _part < 0.3 and pose != Pose.BOW else 0.0)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(2, 0), 0.0, Vector2(1.0, 0.36))
	draw_circle(Vector2.ZERO, 11.0, Color(0.05, 0.1, 0.12, 0.32))
	draw_set_transform(Vector2.ZERO)
	var pose := frame_coords.x as Pose
	if HITS.has(pose) and _part < 0.35:
		var place := HITS[pose]
		var way := signf(place.x)
		var reach := roundf(_part * 12.0)
		for y: float in [-4.0, 0.0, 4.0]:
			var size := Vector2(4, 1)
			draw_rect(Rect2(place + Vector2(way * reach - 2.0, y), size), Color(1, 1, 1, 0.85))
