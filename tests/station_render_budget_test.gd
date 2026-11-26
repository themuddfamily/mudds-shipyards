extends SceneTree

## Behaviour of the station render budget on a small authored fixture: which
## lights gain a distance fade and which are left exactly as authored.

var _failures: Array[String] = []
var _assertions := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := Node3D.new()
	world.name = "FixtureWorld"
	root.add_child(world)
	var body := CharacterBody3D.new()
	world.add_child(body)
	_check_light_fades(world, body)
	world.queue_free()
	await process_frame
	_finish()


func _check_light_fades(world: Node3D, body: CharacterBody3D) -> void:
	var guide := OmniLight3D.new()
	guide.omni_range = 7.0
	world.add_child(guide)
	var mast := SpotLight3D.new()
	mast.spot_range = 36.0
	mast.spot_angle = 47.0
	mast.shadow_enabled = true
	world.add_child(mast)
	var authored := OmniLight3D.new()
	authored.distance_fade_enabled = true
	authored.distance_fade_begin = 60.0
	authored.distance_fade_length = 25.0
	world.add_child(authored)
	var mounted := OmniLight3D.new()
	body.add_child(mounted)
	var changed := StationRenderBudget.apply_light_distance_fades(world)
	_check(changed == 2, "only unfaded station omni and spot lights gain a fade: %d" % changed)
	_check(guide.distance_fade_enabled
		and is_equal_approx(guide.distance_fade_begin, 7.0 * StationRenderBudget.LIGHT_FADE_BEGIN_PER_METRE)
		and is_equal_approx(guide.distance_fade_length, 7.0 * StationRenderBudget.LIGHT_FADE_LENGTH_PER_METRE),
		"an omni fades where its pool is a few pixels wide")
	_check(mast.distance_fade_enabled
		and is_equal_approx(mast.distance_fade_shadow, mast.distance_fade_begin + mast.distance_fade_length),
		"a shadowed light keeps its shadow for as long as it is lit")
	_check(is_equal_approx(authored.distance_fade_begin, 60.0) and is_equal_approx(authored.distance_fade_length, 25.0),
		"an authored fade is left exactly as written")
	_check(not mounted.distance_fade_enabled, "a light riding a body is left to its owner")
	_check(StationRenderBudget.apply_light_distance_fades(world) == 0, "the fade pass is idempotent")


func _check(condition: bool, description: String) -> void:
	_assertions += 1
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	if _failures.is_empty():
		print("STATION_RENDER_BUDGET_TEST_OK: %d assertions" % _assertions)
		quit(0)
	else:
		print("STATION_RENDER_BUDGET_TEST_FAILED: ", "; ".join(_failures))
		quit(1)
