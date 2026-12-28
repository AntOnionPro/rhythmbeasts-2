class_name ClashPanel
extends Control
## Damage of the clash, that grows with each hit, and what has to be done.

const TITLE := "¡CHOQUE!"
const MUSICAL_TEXT := "UN GOLPE POR MARCA: {attack_1} {attack_2}"
const FREE_TEXT := "NO DEJES DE GOLPEAR: {attack_1} {attack_2}"
const TITLE_COLOR := Color("ffd25a")
const DAMAGE_COLOR := Color("ff5a5a")
const TITLE_Y := 36.0
const DAMAGE_Y := 150.0
const TEXT_Y := 250.0
const TITLE_SCALE := 5.0
const TEXT_SCALE := 3.0
const DAMAGE_SCALES := Vector2(5, 8)
const POP_TIME := 0.15
const POP := 0.25

var is_musical := true

var _damage := 0
var _pop := 0.0


func _process(delta: float) -> void:
	_pop = maxf(_pop - delta / POP_TIME, 0.0)
	queue_redraw()


## When it ends, the damage that it had is still seen while it fades.
func show_state(clash: ClashState, amount: float) -> void:
	visible = amount > 0.0
	modulate.a = amount
	if clash.is_active and clash.damage != _damage:
		_damage = clash.damage
		_pop = 1.0


func _draw() -> void:
	var middle := size.x / 2.0
	var font_color := DAMAGE_COLOR.lerp(Color.WHITE, _pop * 0.5)
	var part := float(_damage) / Clash.MAX_DAMAGE
	var number_scale := lerpf(DAMAGE_SCALES.x, DAMAGE_SCALES.y, part) * (1.0 + POP * _pop)
	MenuText.draw(self, TITLE, Vector2(middle, TITLE_Y), TITLE_SCALE, TITLE_COLOR)
	MenuText.draw(self, str(_damage), Vector2(middle, DAMAGE_Y), number_scale, font_color)
	var text := Controls.fill(MUSICAL_TEXT if is_musical else FREE_TEXT)
	MenuText.draw(self, text, Vector2(middle, TEXT_Y), TEXT_SCALE, Color.WHITE)
