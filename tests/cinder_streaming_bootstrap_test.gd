extends SceneTree

## Focused journey and lifecycle contract for the opt-in Cinder composition.
## It never instantiates ShipyardWorld or Main.

const BOOTSTRAP_SCENE := preload("res://scenes/world/components/cinder_streaming_bootstrap.tscn")
const LOCATION := preload("res://assets/world/locations/cinder_reach.tres")
const ROUTE := preload("res://assets/activities/cinder_reach_checkpoint_route.tres")
const CLUSTER_SCENE := preload("res://scenes/world/components/nearby_sector_cluster.tscn")

var _assertions := 0
var _failures: Array[String] = []


class RejectOnceLoader extends RefCounted:
	var requests: Array[Dictionary] = []

	func request_scene(
		definition: WorldLocationDefinition,
		generation: int,
		completion: Callable
	) -> bool:
		requests.append({
			"location_id": definition.location_id,
			"navigation_anchor_position": definition.get_anchor_position(),
			"scene_origin_position": definition.get_scene_origin_position(),
			"generation": generation,
		})
		if requests.size() == 1:
			return false
		completion.call(definition.location_id, generation, CLUSTER_SCENE, &"")
		return true


class RecordingLoader extends RefCounted:
	var requests: Array[Dictionary] = []

	func request_scene(
		definition: WorldLocationDefinition,
		generation: int,
		completion: Callable
	) -> bool:
		requests.append({
			"location_id": definition.location_id,
			"generation": generation,
		})
		completion.call(definition.location_id, generation, CLUSTER_SCENE, &"")
		return true


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	await _test_checked_contract_explicit_updates_and_detached_audit()
	await _test_station_outbound_cluster_return_journey()
	await _test_exact_thresholds()
	await _test_failure_retry_uses_new_generation()
	await _test_detached_and_queued_public_currentness()
	await _test_staged_prepare_builds_the_same_cluster_across_slices()
	_finish()


func _test_checked_contract_explicit_updates_and_detached_audit() -> void:
	var bootstrap := _bootstrap()
	var report := bootstrap.audit()
	var snapshot := report.get("snapshot", {}) as Dictionary
	_check(
		bool(report.get("valid", false))
			and snapshot.get("location_id") == &"cinder_reach"
			and snapshot.get("location_resource_path")
				== "res://assets/world/locations/cinder_reach.tres"
			and snapshot.get("scene_resource_path")
				== "res://scenes/world/components/nearby_sector_cluster.tscn"
			and is_equal_approx(float(snapshot.get("load_radius_meters", -1.0)), 500.0)
			and is_equal_approx(float(snapshot.get("unload_radius_meters", -1.0)), 650.0),
		"the bootstrap freezes the checked Cinder resources and 500/650 metre profile"
	)
	_check(
		snapshot.get("navigation_anchor_position") == Vector3(60.0, -70.0, -700.0)
			and snapshot.get("scene_origin_position") == Vector3.ZERO
			and bootstrap.get_child_count() == 2
			and bootstrap.get_node_or_null(^"WorldStreamingCoordinator") != null
			and bootstrap.get_node_or_null(^"WorldStreamingDistancePolicy") != null,
		"one coordinator and one distance policy retain separate navigation and scene origins"
	)
	_check(
		report.get("update_authority") == &"explicit_only"
			and not bootstrap.is_processing()
			and not bootstrap.is_physics_processing()
			and not bool(report.get("automatic_engine_processing", true))
			and not bool(report.get("gameplay_authority", true))
			and not bool(report.get("mission_authority", true))
			and not bool(report.get("activity_authority", true))
			and not bool(report.get("grants_rewards", true))
			and not bool(report.get("save_authority", true))
			and not bool(report.get("network_authority", true)),
		"the bootstrap has explicit-update authority only and no gameplay, mission, reward, save, or network authority"
	)
	await process_frame
	await process_frame
	var after_idle := bootstrap.get_snapshot()
	var idle_coordinator := after_idle.get("coordinator", {}) as Dictionary
	_check(
		bootstrap.get_loaded_instance() == null
			and (idle_coordinator.get("loading_ids", PackedStringArray()) as PackedStringArray).is_empty()
			and int(idle_coordinator.get("load_request_count", -1)) == 0,
		"tree entry and idle frames never run a hidden streaming update"
	)
	var station_update := bootstrap.update_position(Vector3.ZERO)
	_check(
		bool(station_update.get("accepted", false))
			and int(station_update.get("attempted_count", -1)) == 0
			and bootstrap.set_tracked_position(Vector3.ZERO)
			and bool(bootstrap.physics_tick(0.25).get("accepted", false)),
		"position updates and caller-supplied physics time are explicit public operations"
	)
	var mutable_report := bootstrap.audit()
	var mutable_snapshot := mutable_report.get("snapshot", {}) as Dictionary
	mutable_snapshot["load_radius_meters"] = 1.0
	var mutable_coordinator := mutable_snapshot.get("coordinator", {}) as Dictionary
	(mutable_coordinator.get("registered_ids") as PackedStringArray).append("forged")
	var fresh_report := bootstrap.audit()
	var fresh_snapshot := fresh_report.get("snapshot", {}) as Dictionary
	_check(
		is_equal_approx(float(fresh_snapshot.get("load_radius_meters", -1.0)), 500.0)
			and (fresh_snapshot.get("coordinator", {}) as Dictionary).get("registered_ids")
				== PackedStringArray(["cinder_reach"]),
		"nested audit and snapshot data are detached from bootstrap state"
	)
	await _free_bootstrap(bootstrap)


func _test_station_outbound_cluster_return_journey() -> void:
	var bootstrap := _bootstrap()
	var anchor := LOCATION.get_anchor_position()
	var toward_station := (Vector3.ZERO - anchor).normalized()
	var first_beacon := ROUTE.get_checkpoint_position(0)
	var pre_beacon_load_position := anchor + toward_station * 499.9
	var station := bootstrap.update_position(Vector3.ZERO)
	_check(
		int(station.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() == null,
		"Cinder remains unloaded at the station"
	)
	var outbound := bootstrap.update_position(pre_beacon_load_position)
	var outbound_transition := _first_transition(outbound)
	var outbound_snapshot := bootstrap.get_snapshot()
	var outbound_coordinator := outbound_snapshot.get("coordinator", {}) as Dictionary
	_check(
		pre_beacon_load_position.length() < first_beacon.length()
			and int(outbound.get("attempted_count", -1)) == 1
			and outbound_transition.get("action") == &"load"
			and is_equal_approx(float(outbound_transition.get("distance", -1.0)), 499.9)
			and outbound_transition.get("reason") == &"load_requested"
			and (outbound_coordinator.get("loading_ids") as PackedStringArray)
				== PackedStringArray(["cinder_reach"])
			and bootstrap.get_loaded_instance() == null,
		"outbound travel requests the deferred cluster load before reaching the first route beacon"
	)
	await process_frame
	var cluster := bootstrap.get_loaded_instance()
	var loaded_snapshot := bootstrap.get_snapshot()
	var loaded_coordinator := loaded_snapshot.get("coordinator", {}) as Dictionary
	_check(
		cluster is NearbySectorCluster
			and cluster.transform == Transform3D.IDENTITY
			and int(cluster.get_meta(&"world_location_generation", -1))
				== int(outbound_transition.get("generation", -2))
			and int(loaded_coordinator.get("owned_instance_count", -1)) == 1
			and int(loaded_coordinator.get("load_request_count", -1)) == 1,
		"the built-in deferred load commits one generation and keeps the authored cluster at zero origin"
	)
	var at_cluster := bootstrap.update_position(anchor)
	_check(
		int(at_cluster.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() == cluster,
		"arrival at the navigation anchor retains the single loaded cluster"
	)
	_check(
		bootstrap.clear_tracked_position()
			and bootstrap.physics_tick(0.1).get("reason") == &"tracking_unavailable"
			and bootstrap.get_loaded_instance() == cluster
			and bootstrap.set_tracked_position(anchor),
		"temporary tracking loss preserves the loaded Cinder generation"
	)

	var requests_before_detach := int(loaded_coordinator.get("load_request_count", -1))
	root.remove_child(bootstrap)
	await process_frame
	await process_frame
	_check(
		bootstrap.get_loaded_instance() == cluster
			and int((bootstrap.get_snapshot().get("coordinator", {}) as Dictionary).get(
				"load_request_count", -1
			)) == requests_before_detach,
		"whole-bootstrap detach preserves the same instance without replaying a request"
	)
	root.add_child(bootstrap)
	await process_frame
	await process_frame
	var after_reentry := bootstrap.update_now()
	_check(
		int(after_reentry.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() == cluster,
		"whole-bootstrap re-entry keeps one instance until another explicit update"
	)

	var return_band := bootstrap.update_position(anchor + toward_station * 600.0)
	_check(
		int(return_band.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() == cluster,
		"return travel through the hysteresis band retains the loaded cluster"
	)
	var return_unload_position := anchor + toward_station * 650.1
	var returning := bootstrap.update_position(return_unload_position)
	var return_transition := _first_transition(returning)
	_check(
		return_unload_position.length() > 0.0
			and return_unload_position.length() < first_beacon.length()
			and return_transition.get("action") == &"unload"
			and return_transition.get("reason") == &"unloaded"
			and bootstrap.get_loaded_instance() == null
			and cluster.get_parent() == null
			and cluster.is_queued_for_deletion(),
		"return travel unloads outside 650 metres before station arrival"
	)
	var unloaded_band := bootstrap.update_position(anchor + toward_station * 600.0)
	var station_return := bootstrap.update_position(Vector3.ZERO)
	_check(
		int(unloaded_band.get("attempted_count", -1)) == 0
			and int(station_return.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() == null,
		"an unloaded cluster does not thrash back on in the hysteresis band or at the station"
	)
	await _free_bootstrap(bootstrap)


func _test_exact_thresholds() -> void:
	var bootstrap := _bootstrap()
	var anchor := LOCATION.get_anchor_position()
	bootstrap.update_position(Vector3.ZERO)
	var exact_load_position := anchor + Vector3(500.0, 0.0, 0.0)
	var exact_load := bootstrap.update_position(exact_load_position)
	_check(
		is_equal_approx(exact_load_position.distance_to(anchor), 500.0)
			and _first_transition(exact_load).get("action") == &"load",
		"the 500 metre load threshold is inclusive"
	)
	await process_frame
	var exact_unload_position := anchor + Vector3(650.0, 0.0, 0.0)
	var exact_unload := bootstrap.update_position(exact_unload_position)
	_check(
		is_equal_approx(exact_unload_position.distance_to(anchor), 650.0)
			and int(exact_unload.get("attempted_count", -1)) == 0
			and bootstrap.get_loaded_instance() != null,
		"the exact 650 metre unload threshold is retained"
	)
	var outside_unload := bootstrap.update_position(anchor + Vector3(650.01, 0.0, 0.0))
	_check(
		_first_transition(outside_unload).get("action") == &"unload"
			and bootstrap.get_loaded_instance() == null,
		"only travel outside 650 metres unloads"
	)
	await _free_bootstrap(bootstrap)


func _test_failure_retry_uses_new_generation() -> void:
	var bootstrap := _bootstrap()
	var loader := RejectOnceLoader.new()
	_check(bootstrap.set_scene_loader(Callable(loader, "request_scene")), "an explicit loader installs before work begins")
	var failed := bootstrap.update_position(LOCATION.get_anchor_position())
	var failed_transition := _first_transition(failed)
	var failed_coordinator := bootstrap.get_snapshot().get("coordinator", {}) as Dictionary
	_check(
		loader.requests.size() == 1
			and not bool(failed_transition.get("accepted", true))
			and failed_transition.get("reason") == &"loader_rejected"
			and int(failed_coordinator.get("load_failure_count", -1)) == 1
			and bootstrap.get_loaded_instance() == null,
		"a rejected coordinator request leaves no false loaded state"
	)
	var recovered := bootstrap.update_now()
	var recovered_transition := _first_transition(recovered)
	var instance := bootstrap.get_loaded_instance()
	var recovered_coordinator := bootstrap.get_snapshot().get("coordinator", {}) as Dictionary
	_check(
		loader.requests.size() == 2
			and bool(recovered_transition.get("accepted", false))
			and recovered_transition.get("reason") == &"loaded"
			and int(recovered_transition.get("generation", -1))
				> int(failed_transition.get("generation", -1))
			and instance is NearbySectorCluster
			and instance.transform == Transform3D.IDENTITY
			and int(recovered_coordinator.get("owned_instance_count", -1)) == 1,
		"retry commits the checked scene once through a newer generation without double offset"
	)
	_check(
		(loader.requests[1] as Dictionary).get("navigation_anchor_position")
				== LOCATION.get_anchor_position()
			and (loader.requests[1] as Dictionary).get("scene_origin_position") == Vector3.ZERO,
		"the loader receives distinct navigation-anchor and zero-origin definition fields"
	)
	await _free_bootstrap(bootstrap)


func _test_detached_and_queued_public_currentness() -> void:
	var anchor := LOCATION.get_anchor_position()
	var detached := _bootstrap()
	var retained_detached_loader := RecordingLoader.new()
	var replacement_detached_loader := RecordingLoader.new()
	_check(
		detached.set_scene_loader(Callable(retained_detached_loader, "request_scene"))
		and detached.set_tracked_position(Vector3.ZERO),
		"a live bootstrap accepts its retained loader and tracking sample"
	)
	var detached_before := detached.get_snapshot()
	root.remove_child(detached)
	var detached_update := detached.update_position(anchor)
	var detached_tick := detached.physics_tick(0.25)
	var detached_now := detached.update_now()
	_check(
		not detached.is_inside_tree()
		and not detached.set_scene_loader(Callable(replacement_detached_loader, "request_scene"))
		and not detached.set_tracked_position(anchor)
		and not detached.clear_tracked_position()
		and not bool(detached_update.get("accepted", true))
		and detached_update.get("reason") == &"bootstrap_detached"
		and not bool(detached_tick.get("accepted", true))
		and detached_tick.get("reason") == &"bootstrap_detached"
		and not bool(detached_now.get("accepted", true))
		and detached_now.get("reason") == &"bootstrap_detached"
		and detached.get_snapshot() == detached_before
		and retained_detached_loader.requests.is_empty()
		and replacement_detached_loader.requests.is_empty(),
		"a detached bootstrap rejects every public streaming mutation atomically"
	)
	root.add_child(detached)
	var reentry := detached.update_position(anchor)
	await process_frame
	_check(
		bool(reentry.get("accepted", false))
		and _first_transition(reentry).get("action") == &"load"
		and retained_detached_loader.requests.size() == 1
		and replacement_detached_loader.requests.is_empty()
		and detached.get_loaded_instance() is NearbySectorCluster,
		"reentry accepts one fresh current update through the retained live loader, not its detached replacement"
	)
	await _free_bootstrap(detached)

	var queued := _bootstrap()
	var retained_queued_loader := RecordingLoader.new()
	var replacement_queued_loader := RecordingLoader.new()
	_check(
		queued.set_scene_loader(Callable(retained_queued_loader, "request_scene")),
		"a live bootstrap accepts a loader before its queued deletion window"
	)
	var queued_before := queued.get_snapshot()
	queued.queue_free()
	var queued_update := queued.update_position(anchor)
	var queued_tick := queued.physics_tick(0.25)
	var queued_now := queued.update_now()
	_check(
		queued.is_inside_tree() and queued.is_queued_for_deletion()
		and not queued.set_scene_loader(Callable(replacement_queued_loader, "request_scene"))
		and not queued.set_tracked_position(anchor)
		and not queued.clear_tracked_position()
		and not bool(queued_update.get("accepted", true))
		and queued_update.get("reason") == &"bootstrap_detached"
		and not bool(queued_tick.get("accepted", true))
		and queued_tick.get("reason") == &"bootstrap_detached"
		and not bool(queued_now.get("accepted", true))
		and queued_now.get("reason") == &"bootstrap_detached"
		and queued.get_snapshot() == queued_before
		and retained_queued_loader.requests.is_empty()
		and replacement_queued_loader.requests.is_empty(),
		"a queued bootstrap rejects every public streaming mutation atomically"
	)
	await process_frame


## The staged pre-build must be the synchronous build cut into slices: same
## nodes, same transforms, same meshes, same audit, and never observable as a
## loaded cluster before the 500 m load commits it.
func _test_staged_prepare_builds_the_same_cluster_across_slices() -> void:
	var anchor := LOCATION.get_anchor_position()
	var toward_station := (Vector3.ZERO - anchor).normalized()
	var load_position := anchor + toward_station * 499.9
	var reference_bootstrap := _bootstrap()
	reference_bootstrap.update_position(load_position)
	await process_frame
	var reference := reference_bootstrap.get_loaded_instance() as NearbySectorCluster
	var reference_signature := _cluster_signature(reference)
	var reference_audit := reference.get_cluster_audit_report()
	var reference_transition := reference.get_streaming_transition_snapshot()
	var reference_visible := reference.visible
	await _free_bootstrap(reference_bootstrap)
	await process_frame

	var bootstrap := _bootstrap()
	bootstrap.update_position(anchor + toward_station * 680.0)
	var started := bootstrap.request_prepare()
	var prepared := bootstrap.get_prepared_instance() as NearbySectorCluster
	_check(
		bool(started.get("accepted", false))
			and prepared != null
			and not prepared.visible
			and not prepared.is_processing()
			and prepared.get_node(^"RouteBeacons").get_child_count() == 0
			and prepared.get_node(^"ExtractionPlatform").get_child_count() == 0
			and prepared.get_node(^"AsteroidField").get_child_count() == 0
			and bootstrap.get_prepare_state() == &"preparing"
			and bootstrap.get_loaded_instance() == null
			and bootstrap.get_loaded_instance_id() == 0
			and not bootstrap.is_load_pending()
			and bool(bootstrap.audit().get("valid", false)),
		"a prepared Cinder cluster starts hidden and unbuilt and is not a loaded or loading instance"
	)
	var slices := 0
	var hidden_throughout := true
	var never_loaded := true
	while slices < 5000:
		slices += 1
		var slice := bootstrap.advance_prepare(0)
		hidden_throughout = hidden_throughout and not prepared.visible
		never_loaded = never_loaded and bootstrap.get_loaded_instance() == null
		if bool(slice.get("complete", false)):
			break
	var staged_snapshot := prepared.get_staged_stream_build_snapshot()
	print("CINDER_STAGED_PREPARE_SLICES: ", slices)
	_check(
		slices >= 60
			and bootstrap.get_prepare_state() == &"prepared"
			and bool(staged_snapshot.get("complete", false))
			and not bool(staged_snapshot.get("committed", true))
			and int(staged_snapshot.get("slice_count", -1)) == slices
			and hidden_throughout
			and never_loaded,
		"a zero budget advances the build one indivisible step per slice, at least sixty of them, hidden throughout"
	)
	var outbound := bootstrap.update_position(load_position)
	await process_frame
	var cluster := bootstrap.get_loaded_instance() as NearbySectorCluster
	var coordinator_report := bootstrap.get_snapshot().get("coordinator", {}) as Dictionary
	_check(
		_first_transition(outbound).get("reason") == &"load_requested"
			and cluster == prepared
			and int(cluster.get_meta(&"world_location_generation", -1)) == 1
			and bootstrap.get_prepare_state() == &"none"
			and int(coordinator_report.get("prepared_commit_count", -1)) == 1
			and int(coordinator_report.get("owned_instance_count", -1)) == 1
			and bootstrap.find_children("*", "NearbySectorCluster", true, false).size() == 1
			and bool(cluster.get_staged_stream_build_snapshot().get("committed", false)),
		"the 500 metre load adopts the prepared cluster as its one committed generation"
	)
	var signature := _cluster_signature(cluster)
	var difference := ""
	if signature.size() != reference_signature.size():
		difference = "node count %d != %d" % [signature.size(), reference_signature.size()]
	else:
		for index in signature.size():
			if signature[index] != reference_signature[index]:
				difference = "%s != %s" % [signature[index], reference_signature[index]]
				break
	_check(
		difference.is_empty() and signature.size() > 500,
		"the staged cluster has the synchronous build's exact node paths, types, transforms, visibility and mesh bounds%s"
			% ("" if difference.is_empty() else " (" + difference + ")")
	)
	var report_difference := _first_difference(
		cluster.get_cluster_audit_report(), reference_audit, "audit"
	)
	if report_difference.is_empty():
		report_difference = _first_difference(
			cluster.get_streaming_transition_snapshot(), reference_transition, "transition"
		)
	_check(
		report_difference.is_empty()
			and bool(reference_audit.get("valid", false))
			and cluster.visible == reference_visible
			and cluster.is_processing()
			and bool(cluster.get_streaming_transition_audit().get("valid", false)),
		"the staged cluster publishes the synchronous build's audit and arms the same streamed transition%s"
			% ("" if report_difference.is_empty() else " (" + report_difference + ")")
	)
	await _free_bootstrap(bootstrap)


func _cluster_signature(cluster: Node3D) -> PackedStringArray:
	var signature := PackedStringArray()
	# Duplicate sibling names take an engine-wide `@Type@<counter>` suffix; the
	# counter is allocation order across the process, not authored content.
	var generated_suffix := RegEx.create_from_string("@(\\w+)@\\d+")
	for candidate in cluster.find_children("*", "", true, false):
		var node := candidate as Node
		var path := generated_suffix.sub(str(cluster.get_path_to(node)), "@$1@", true)
		var entry := "%s|%s" % [path, node.get_class()]
		# Tumbling lobes, the moonlet and the hazard head turn with accumulated
		# frame time, so their basis is an animation sample rather than content.
		var animated := (
			node.has_meta(&"spin_axis")
			or node.name == &"ReachMoonlet"
			or node.name == &"HazardBeaconHead"
		)
		if node is Node3D:
			entry += "|%s|%s" % [
				(node as Node3D).position if animated else (node as Node3D).transform,
				(node as Node3D).visible,
			]
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			entry += "|%s" % (node as MeshInstance3D).mesh.get_aabb()
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			entry += "|%d" % (node as MultiMeshInstance3D).multimesh.instance_count
		if node is OmniLight3D:
			# Energy is the streamed fade and the lamp pulse; range and colour are
			# the authored fixture.
			entry += "|%s|%s" % [(node as OmniLight3D).omni_range, (node as Light3D).light_color]
		signature.append(entry)
	return signature


func _first_difference(left: Variant, right: Variant, path: String) -> String:
	if left is Dictionary and right is Dictionary:
		var left_dictionary := left as Dictionary
		var right_dictionary := right as Dictionary
		for key: Variant in left_dictionary:
			# Object identities name this particular generation, not its content.
			if str(key).ends_with("instance_id"):
				continue
			if not right_dictionary.has(key):
				return "%s.%s missing from the reference" % [path, key]
			var nested := _first_difference(
				left_dictionary[key], right_dictionary[key], "%s.%s" % [path, key]
			)
			if not nested.is_empty():
				return nested
		for key: Variant in right_dictionary:
			if not left_dictionary.has(key):
				return "%s.%s missing from the staged build" % [path, key]
		return ""
	if left is Array and right is Array:
		var left_array := left as Array
		var right_array := right as Array
		if left_array.size() != right_array.size():
			return "%s size %d != %d" % [path, left_array.size(), right_array.size()]
		for index in left_array.size():
			var nested := _first_difference(
				left_array[index], right_array[index], "%s[%d]" % [path, index]
			)
			if not nested.is_empty():
				return nested
		return ""
	if typeof(left) != typeof(right) or left != right:
		return "%s: %s != %s" % [path, left, right]
	return ""


func _bootstrap() -> CinderStreamingBootstrap:
	var bootstrap := BOOTSTRAP_SCENE.instantiate() as CinderStreamingBootstrap
	root.add_child(bootstrap)
	return bootstrap


func _free_bootstrap(bootstrap: CinderStreamingBootstrap) -> void:
	if is_instance_valid(bootstrap):
		bootstrap.queue_free()
	await process_frame


func _first_transition(result: Dictionary) -> Dictionary:
	var transitions := result.get("transitions", []) as Array
	return transitions[0] as Dictionary if not transitions.is_empty() else {}


func _check(condition: bool, description: String) -> bool:
	_assertions += 1
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)
	return condition


func _finish() -> void:
	print("CINDER_STREAMING_BOOTSTRAP_TEST_ASSERTIONS: ", _assertions)
	if _failures.is_empty():
		print("CINDER_STREAMING_BOOTSTRAP_TEST_OK")
		quit(0)
	else:
		print("CINDER_STREAMING_BOOTSTRAP_TEST_FAILED: ", ", ".join(_failures))
		quit(1)
