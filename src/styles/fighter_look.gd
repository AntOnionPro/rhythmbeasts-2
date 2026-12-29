class_name FighterLook
extends RefCounted
## Colors of a fighter in each style, also when both are the same.

const PIXEL_SHADER := preload("res://src/characters/flash.gdshader")
const PAINTED_SHADER := preload("res://src/characters/painted.gdshader")
## The most that its shader can change.
const MAX_COLORS := 12
## What each choice of [member Settings.outline] draws, in pixels of the pixel art.
const OUTLINES: Array[float] = [0.0, 1.0, 2.0]


## Shows a sprite in the style of its fighter. It needs a [ShaderMaterial] to change its colors.
static func dress(sprite: Sprite2D, character: CharacterData, is_alternate: bool) -> void:
	ArtStyle.dress(sprite, ArtStyle.get_shown(character.art_style as ArtStyle.Kind))
	color(sprite, character, is_alternate)


## The shaders are different, because pixel art has few colors.
static func color(item: CanvasItem, character: CharacterData, is_alternate: bool) -> void:
	var material := item.material as ShaderMaterial
	if not material:
		return
	var is_painted := (
		ArtStyle.get_shown(character.art_style as ArtStyle.Kind) != ArtStyle.Kind.PIXEL
	)
	material.shader = PAINTED_SHADER if is_painted else PIXEL_SHADER
	material.set_shader_parameter("alternate", is_alternate)
	if is_painted:
		material.set_shader_parameter("from_colors", _fill(character.painted_colors))
		material.set_shader_parameter("to_colors", _fill(character.alternate_colors))
		material.set_shader_parameter("color_count", character.painted_colors.size())


static func show_outline(sprite: Sprite2D, line: Color) -> void:
	var material: ShaderMaterial = sprite.material
	var is_painted := material.shader == PAINTED_SHADER
	var width := OUTLINES[Settings.outline] * (ArtStyle.DETAIL if is_painted else 1.0)
	material.set_shader_parameter("outline", line)
	material.set_shader_parameter("outline_width", width)
	material.set_shader_parameter("frames", Vector2(sprite.hframes, sprite.vframes))


static func _fill(colors: PackedColorArray) -> PackedColorArray:
	var filled := colors.duplicate()
	filled.resize(MAX_COLORS)
	return filled
