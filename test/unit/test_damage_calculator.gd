extends GutTest


func test_damage_percent() -> void:
	var expected := {0: 100, 2: 100, 3: 110, 5: 130, 11: 190, 12: 200, 50: 200}
	for combo: int in expected:
		assert_eq(DamageCalculator.get_percent(combo), expected[combo], "combo %d" % combo)
