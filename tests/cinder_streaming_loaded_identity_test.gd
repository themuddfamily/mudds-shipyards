extends SceneTree

## `CinderStreamingBootstrap.get_loaded_instance_id()` and
## `get_loaded_generation()` exist so a per-tick caller can stop building the
## full detached snapshot for two fields. They are only safe to adopt if they
## are those two fields, in every lifecycle state the snapshot reports.

const BOOTSTRAP_SCENE := preload("res://scenes/world/components/cinder_streaming_bootstrap.tscn")
const LOCATION := preload("res://assets/world/locations/cinder_reach.tres")

var _assertions := 0
var _failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var bootstrap := BOOTSTRAP_SCENE.instantiate() as CinderStreamingBootstrap
	root.add_child(bootstrap)
	await process_frame
	_check(
		_matches_snapshot(bootstrap)
			and bootstrap.get_loaded_instance_id() == 0
			and bootstrap.get_loaded_generation() == -1,
		"accessors report the snapshot's unloaded identity"
	)

	var anchor := LOCATION.get_anchor_position()
	bootstrap.update_position(anchor)
	_check(_matches_snapshot(bootstrap), "accessors match the snapshot while the load is pending")
	await process_frame
	var cluster := bootstrap.get_loaded_instance()
	_check(
		cluster != null
			and _matches_snapshot(bootstrap)
			and bootstrap.get_loaded_instance_id() == cluster.get_instance_id()
			and bootstrap.get_loaded_generation() >= 1,
		"accessors report the snapshot's loaded root and generation"
	)

	# A root retired behind the coordinator's back is the case the snapshot's
	# audit reconciles before reading; the accessors must reconcile it too.
	if cluster != null:
		cluster.queue_free()
	_check(
		_matches_snapshot(bootstrap) and bootstrap.get_loaded_instance_id() == 0,
		"accessors reconcile a retired root exactly as the snapshot does"
	)
	await process_frame

	bootstrap.update_position(Vector3.ZERO)
	await process_frame
	_check(_matches_snapshot(bootstrap), "accessors match the snapshot after returning to the station")

	bootstrap.queue_free()
	await process_frame
	print("CINDER_STREAMING_LOADED_IDENTITY_TEST_ASSERTIONS: ", _assertions)
	if _failures.is_empty():
		print("CINDER_STREAMING_LOADED_IDENTITY_TEST_OK")
		quit(0)
	else:
		print("CINDER_STREAMING_LOADED_IDENTITY_TEST_FAILED: ", ", ".join(_failures))
		quit(1)


## Accessors first, on purpose: a fresh read must not depend on a snapshot
## having already reconciled the coordinator in the same frame.
func _matches_snapshot(bootstrap: CinderStreamingBootstrap) -> bool:
	var instance_id := bootstrap.get_loaded_instance_id()
	var generation := bootstrap.get_loaded_generation()
	var snapshot := bootstrap.get_snapshot()
	return instance_id == int(snapshot.get("loaded_instance_id", -2)) \
		and generation == int(snapshot.get("loaded_generation", -2))


func _check(condition: bool, description: String) -> bool:
	_assertions += 1
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)
	return condition
