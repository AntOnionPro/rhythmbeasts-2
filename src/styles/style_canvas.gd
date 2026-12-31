class_name StyleCanvas
extends Node
## Shows a picture, with the things that are in it, in its own style and in the ones that are
## painted over it. With only pixel art everything keeps its first material.

const NAMES: Dictionary[ArtStyle.Kind, String] = {
	ArtStyle.Kind.WATERCOLOR: "watercolor",
	ArtStyle.Kind.FLAT: "flat_art",
	ArtStyle.Kind.JELLY: "jelly_art",
}

## Where each style was painted. Null if nothing can be painted.
var trail: StyleTrail

var _area := Vector2i.ZERO
var _home := ArtStyle.Kind.PIXEL
var _items: Array[Item] = []
var _is_painted := false


class Item:
	var node: CanvasItem
	var art: Texture2D
	var shader: Shader
	var values: Dictionary
	var first_material: Material


## [param area] is the size of the picture in pixels of its art, and [param home] its style.
func _init(area: Vector2i, home: ArtStyle.Kind) -> void:
	_area = area
	_home = home


func _ready() -> void:
	Settings.graphics_changed.connect(refresh)
	refresh()


func _process(delta: float) -> void:
	if not trail or not (get_parent() as CanvasItem).is_visible_in_tree():
		return
	trail.advance(delta)
	_show_painted(not trail.is_empty())


## [param values] are the ones of its shader. The ones of its first material are kept.
func add_item(node: CanvasItem, art: Texture2D, shader: Shader, values := {}) -> void:
	var item := Item.new()
	item.node = node
	item.art = art
	item.shader = shader
	item.values = values
	item.first_material = node.material
	_items.append(item)


## [param place] is in pixels of the art.
func stamp(place: Vector2, radius: float, kind: ArtStyle.Kind) -> void:
	if trail:
		trail.stamp(place, radius * ArtStyle.TRAIL_SIZES[Settings.style_strength], kind)


## Removes all that was painted.
func clear() -> void:
	if trail:
		trail.clear()


## Uses what is chosen in the settings.
func refresh() -> void:
	var can_paint := Settings.has_styles and Settings.style_strength > 0
	if trail and not can_paint:
		trail.queue_free()
		trail = null
	elif can_paint and not trail:
		trail = StyleTrail.new(_area)
		add_child(trail)
	if trail:
		trail.stay_time = ArtStyle.TRAIL_TIMES[Settings.style_strength]
	_is_painted = false
	for item in _items:
		item.node.material = _create_material(item) if Settings.has_styles else item.first_material


func _create_material(item: Item) -> ShaderMaterial:
	var created := ShaderMaterial.new()
	created.shader = item.shader
	var first := item.first_material as ShaderMaterial
	if first:
		for uniform: Dictionary in first.shader.get_shader_uniform_list():
			var value: Variant = first.get_shader_parameter(uniform.name)
			if value != null:
				created.set_shader_parameter(uniform.name, value)
	for value: String in item.values:
		created.set_shader_parameter(value, item.values[value])
	for kind in NAMES:
		if trail or kind == _home:
			created.set_shader_parameter(NAMES[kind], ArtStyle.find(item.art, kind))
	created.set_shader_parameter("area", Vector2(_area))
	created.set_shader_parameter("home", _home)
	if trail:
		created.set_shader_parameter("trail", trail.get_texture())
	return created


## Without anything painted, the shaders have much less to do.
func _show_painted(is_painted: bool) -> void:
	if is_painted == _is_painted:
		return
	_is_painted = is_painted
	for item in _items:
		(item.node.material as ShaderMaterial).set_shader_parameter("has_trail", is_painted)
