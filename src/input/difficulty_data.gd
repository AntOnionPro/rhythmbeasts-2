class_name DifficultyData
extends Resource
## What changes with the difficulty of a fight. The health and the damage are always the same.

@export var title := ""
@export var color := Color.WHITE
## How far from the beat an attack of the player still counts, before or after it.
@export_range(10, 200, 5, "suffix:ms") var window_ms := 80
@export var cpu: CpuData
