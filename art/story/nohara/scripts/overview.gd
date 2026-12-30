extends Node
## Toma la foto del pueblo entero para el mapa rápido y el minimapa. La usa go.sh overview.

const OUT := "res://assets/story/nohara/"


func _ready() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(NoharaLayout.SIZE)
	view.disable_3d = true
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var town := NoharaTown.new()
	var ground := Sprite2D.new()
	ground.texture = load(OUT + "ground.png")
	ground.centered = false
	town.add_child(ground)
	var stand := Node2D.new()
	stand.name = "Standing"
	stand.y_sort_enabled = true
	town.add_child(stand)
	stand.owner = town
	stand.unique_name_in_owner = true
	view.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	town.position = Vector2.ZERO
	# Los cofres no salen: hay que encontrarlos.
	for one: Node2D in (
		town.people + town._busy + town.chests + town.keys + town.training + [town.life]
	):
		one.hide()
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var photo := view.get_texture().get_image()
	if OS.get_environment("FOTO"):
		photo.save_png(OS.get_environment("FOTO"))
	for size: Array in [["overview", 472, 344], ["minimap", 96, 70]]:
		var small := photo.duplicate() as Image
		small.resize(size[1], size[2], Image.INTERPOLATE_TRILINEAR)
		small.convert(Image.FORMAT_RGBA8)
		small.save_png(ProjectSettings.globalize_path(OUT + size[0] + ".png"))
	get_tree().quit()
