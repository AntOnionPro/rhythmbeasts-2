class_name MenuLayerData
extends Resource
## One of the images of a [MenuBackgroundData] and how it moves and shines.

enum Kind {
	## Dark grays that take their color when the menu lights up.
	ART,
	## The same, but it is only seen while the menu is dark.
	NIGHT_ART,
	## It never loses its color.
	LIT,
	## Light that is only seen while the menu is dark.
	GLOW,
}
enum Beat {
	STEADY,
	## Slow waves that become a pulse when the song is about to break.
	BREATH,
	## Strongest on each beat.
	PULSE,
	## Goes out for a moment from time to time. The ones with art show their second texture.
	BLINK,
	## A single flash from time to time.
	STRIKE,
	## Appears little by little once the menu has been dark for a while.
	GATHER,
}

## Several of them are the frames of an animation.
@export var textures: Array[Texture2D] = []
@export var kind := Kind.ART
@export var beat := Beat.STEADY
## While the menu is dark.
@export_range(0.0, 1.0) var opacity := 1.0
## A glow that also beats when everything has color.
@export var beats_in_light := false
## Its frames change the light of a big area, so they follow the option for the flashes.
@export var has_flashes := false
## It makes no sense if it does not move, so it hides without movement.
@export var needs_movement := false

@export_group("Movement")
@export var beats_per_frame := 1.0
## Pixels of the art that it goes to each side.
@export var sway := Vector2.ZERO
@export var sway_beats := 24.0
## Pixels of the art per beat. What leaves by one side comes back by the other.
@export var scroll := Vector2.ZERO
## Pixels that the rows slide, like water. It grows from [member wave_top] to the bottom.
@export var wave := 0.0
@export var wave_top := 0.0
## Pixels that the top would lean, with the bottom still, like grass.
@export var bend := 0.0
## Row from which gusts of light go through it, or -1.
@export var gust_top := -1.0
## How much each part of it shines on its own.
@export_range(0.0, 1.0) var twinkle := 0.0
