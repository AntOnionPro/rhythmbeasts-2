extends GutTest

var _timeline: MenuTimeline


func before_each() -> void:
	_timeline = MenuTimeline.new(preload("res://data/songs/steel_resolve.tres"))


func test_starts_dark_and_lights_up_when_the_song_breaks() -> void:
	assert_eq(_timeline.get_light(0.0), 0.0)
	assert_eq(_timeline.get_light(27.8), 0.0)
	assert_eq(_timeline.get_light(28.0), 1.0)
	assert_eq(_timeline.get_light(60.0), 1.0)


func test_goes_dark_in_the_calm_parts() -> void:
	assert_eq(_timeline.get_light(75.0), 0.0)
	assert_eq(_timeline.get_light(83.0), 1.0)
	assert_eq(_timeline.get_light(100.0), 0.0)


func test_build_up_grows_until_the_song_breaks() -> void:
	assert_eq(_timeline.get_build_up(10.0), 0.0)
	assert_between(_timeline.get_build_up(25.0), 0.4, 0.8)
	assert_almost_eq(_timeline.get_build_up(27.83), 1.0, 0.01)
	assert_eq(_timeline.get_build_up(100.0), 0.0)


func test_flashes_once_when_the_song_breaks() -> void:
	assert_eq(_timeline.get_flash(27.8), 0.0)
	assert_almost_eq(_timeline.get_flash(27.85), 1.0, 0.05)
	assert_eq(_timeline.get_flash(28.5), 0.0)


func test_everything_fades_between_songs() -> void:
	assert_eq(_timeline.get_presence(0.0), 0.0)
	assert_eq(_timeline.get_presence(50.0), 1.0)
	assert_almost_eq(_timeline.get_presence(106.8), 0.0, 0.01)
