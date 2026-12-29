class_name AlbumSection
extends Resource
## One of the tabs of the album.

enum Layout {
	## Twelve in each page.
	SMALL,
	## Twelve in each page, for the stages.
	WIDE,
	## Four in each page.
	BIG,
}

@export var title := ""
@export var layout := Layout.SMALL
## Places that are seen, also for the stamps that do not exist yet.
@export var slots := 12
@export var stamps: Array[StampData] = []


## Returns null if that place has nothing yet.
func get_stamp(index: int) -> StampData:
	return stamps[index] if index < stamps.size() else null


func count_unlocked() -> int:
	return (
		stamps.filter(func(stamp: StampData) -> bool: return Progress.is_unlocked(stamp.id)).size()
	)


func has_new() -> bool:
	return stamps.any(func(stamp: StampData) -> bool: return Progress.is_new(stamp.id))
