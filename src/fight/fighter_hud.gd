class_name FighterHud
extends Control
## Shows the health and the combo of a fighter.

@export var title := ""

@onready var _name_label: Label = %NameLabel
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _combo_label: Label = %ComboLabel
@onready var _damage_label: Label = %DamageLabel


func _ready() -> void:
	_health_bar.max_value = FighterState.MAX_HEALTH
	show_damage(0)


func show_state(fighter: FighterState) -> void:
	_name_label.text = "%s   %d" % [title, fighter.health]
	_health_bar.value = fighter.health
	var multiplier := DamageCalculator.get_percent(fighter.combo) / 100.0
	_combo_label.text = "Combo %d   x%.1f" % [fighter.combo, multiplier]


func show_damage(damage: int) -> void:
	_damage_label.text = "Último daño: %d" % damage
