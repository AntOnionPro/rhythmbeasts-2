class_name MenuBackgroundData
extends Resource
## One of the backgrounds of the main menu.

## From back to front.
@export var layers: Array[MenuLayerData] = []
## How much of the flash of each intense part it takes. Less in the ones with a bright sky.
@export_range(0.0, 1.0) var flash := 1.0
