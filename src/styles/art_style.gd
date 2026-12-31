class_name ArtStyle
extends RefCounted
## Every character and every stage has its own style of drawing. The pixel art is the one of the
## game: the others are the same drawings, bigger and in the same places, in assets/styles.

enum Kind { PIXEL, WATERCOLOR, FLAT, JELLY }

const ART_FOLDER := "res://assets/"
const STYLES_FOLDER := "res://assets/styles/"
const FOLDERS: Dictionary[Kind, String] = {
	Kind.WATERCOLOR: "watercolor", Kind.FLAT: "flat", Kind.JELLY: "jelly"
}
const FORMAT := ".webp"
## How many times bigger they are than the pixel art. Only the ones that go around the body in its
## moves are smaller, because they have many big frames.
const DETAIL := 4.0
## What each choice of [member Settings.style_strength] does with the size and the seconds of
## what each fighter paints on the stage, and with how many drops they splash.
const TRAIL_SIZES: Array[float] = [0.0, 0.65, 1.0, 1.35]
const TRAIL_TIMES: Array[float] = [0.0, 1.2, 2.8, 5.5]
const DROP_AMOUNTS: Array[float] = [0.0, 0.35, 1.0, 2.0]

const _PIXEL_META := &"pixel_art"


## Returns the style that is seen, that can be only pixel art.
static func get_shown(kind: Kind) -> Kind:
	return kind if Settings.has_styles else Kind.PIXEL


## Returns the same drawing in another style, or null if there is not one.
static func find(art: Texture2D, kind: Kind) -> Texture2D:
	return _find_file(art, FOLDERS[kind] + "/") if kind != Kind.PIXEL else null


## Unlike [method find], it does not load it.
static func has(art: Texture2D, kind: Kind) -> bool:
	return kind != Kind.PIXEL and ResourceLoader.exists(_get_path(art, FOLDERS[kind] + "/"))


## Returns the drawing in which every thing has its own style, or null if they are not shown.
static func find_mixed(art: Texture2D) -> Texture2D:
	return _find_file(art, "mixed/") if Settings.has_styles else null


## Changes what a sprite shows to a style, or back to its pixel art. It keeps its size.
static func dress(sprite: Sprite2D, kind: Kind) -> void:
	if not sprite.has_meta(_PIXEL_META):
		sprite.set_meta(_PIXEL_META, sprite.texture)
	var art: Texture2D = sprite.get_meta(_PIXEL_META)
	var painted := find(art, kind)
	var detail := 1.0 / get_detail(sprite.texture, art)
	sprite.texture = painted if painted else art
	sprite.texture_filter = get_filter(painted != null)
	detail *= get_detail(sprite.texture, art)
	sprite.scale /= detail
	sprite.offset *= detail


## Returns the drawing in the style that is seen, or its pixel art if there is not one.
static func pick(art: Texture2D, kind: Kind) -> Texture2D:
	var painted := find(art, get_shown(kind))
	return painted if painted else art


## Returns how many times bigger than its pixel art a drawing is.
static func get_detail(shown: Texture2D, art: Texture2D) -> float:
	return float(shown.get_width()) / art.get_width()


static func get_filter(is_painted: bool) -> CanvasItem.TextureFilter:
	if is_painted:
		return CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return CanvasItem.TEXTURE_FILTER_PARENT_NODE


static func _find_file(art: Texture2D, folder: String) -> Texture2D:
	var path := _get_path(art, folder)
	return load(path) if ResourceLoader.exists(path) else null


static func _get_path(art: Texture2D, folder: String) -> String:
	var file := art.resource_path.trim_prefix(ART_FOLDER).get_basename()
	return STYLES_FOLDER + folder + file + FORMAT
