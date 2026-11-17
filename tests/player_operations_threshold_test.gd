extends SceneTree

## Ordinary Main walk from its normal spawn into Operations Pod and back.
## The observer runs immediately after the real, automatically processed Player.
## Every query uses the completed scene pose and the unchanged authored capsule.
const MAIN_SCENE := preload("res://scenes/main.tscn")
const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_forward", &"move_back"]

class CompletedPlayerTick extends Node:
	signal completed

	func _physics_process(_delta: float) -> void:
		completed.emit()

var _game: GameFlow
var _player: PlayerController
var _capsule: CollisionShape3D
var _observer: CompletedPlayerTick
var _shape: CapsuleShape3D
var _local_capsule: Transform3D
var _gravity: Vector3
var _previous: Vector3
var _previous_frame := 0
var _tick_count := 0
var _failure := ""
var _support_paths: Dictionary = {}


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	_game = MAIN_SCENE.instantiate() as GameFlow
	root.add_child(_game)
	_player = _game.player
	_capsule = _player.get_node(^"PlayerCollision") as CollisionShape3D
	_shape = _capsule.shape as CapsuleShape3D
	_local_capsule = _capsule.transform
	# The new body's gravity cache is populated by its first physics tick.
	# Compare completed ticks with the unchanged authored world gravity instead
	# of capturing the body's pre-registration cache immediately after add_child.
	var gravity_direction: Vector3 = ProjectSettings.get_setting(
		"physics/3d/default_gravity_vector", Vector3.DOWN)
	_gravity = gravity_direction * float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	_previous = _player.global_position
	_previous_frame = Engine.get_physics_frames()
	_observer = CompletedPlayerTick.new()
	_observer.process_physics_priority = _player.process_physics_priority + 1
	root.add_child(_observer)
	var spawn: Vector3 = _game.world.get_player_spawn().origin
	if _player.global_position != spawn or not is_equal_approx(_shape.radius, 0.38) \
			or not is_equal_approx(_shape.height, 1.94) \
			or _local_capsule.origin != Vector3(0, 0.97, 0):
		_failure = "normal Main spawn and unchanged authored capsule are required"
	for _settle in 30:
		if not _failure.is_empty() or not await _tick(false, "startup", -1):
			await _finish()
			return
	if not _player.is_on_floor():
		_failure = "normal Main Player must settle onto its real spawn floor"
		await _finish()
		return
	var begin := _game.hud.find_child("IntroBeginShiftButton", true, false) as Button
	if begin == null or not begin.is_visible_in_tree() or begin.disabled:
		_failure = "ordinary Begin Shift must be available"
		await _finish()
		return
	begin.pressed.emit()
	for _wait in 180:
		if not await _tick(true, "begin_shift", -1):
			await _finish()
			return
		if _game.phase == GameFlow.Phase.APPROACH_SHIP and _player.is_control_enabled():
			break
	if _game.phase != GameFlow.Phase.APPROACH_SHIP or not _player.is_control_enabled():
		_failure = "ordinary Begin Shift must hand control to the existing on-foot Player"
		await _finish()
		return
	var route: Array[Vector3] = [Vector3(8, 0, 11), Vector3(8, 0, 13.5),
		Vector3(35, 0, 13.5), Vector3(35, 0, 15.5),
		Vector3(43, 0, 15.5), Vector3(43, 0, 24.8)]
	for index in route.size():
		if not await _walk_to(route[index], "forward", index):
			await _finish()
			return
	for index in range(route.size() - 2, -1, -1):
		if not await _walk_to(route[index], "reverse", index):
			await _finish()
			return
	if not await _walk_to(spawn, "reverse", -1):
		await _finish()
		return
	_release_movement()
	for _neutral in 12:
		if not await _tick(true, "returned_neutral", -1):
			await _finish()
			return
	if (_player.global_position - spawn).slide(Vector3.UP).length() > 0.15 \
			or not _player.velocity.is_zero_approx():
		_failure = "the complete reverse route must return to the original spawn and stop"
	var threshold_seen := false
	var pod_seen := false
	for path: String in _support_paths:
		threshold_seen = threshold_seen or path.ends_with("/OperationsPodThreshold")
		pod_seen = pod_seen or path.ends_with("/OperationsPodFloor")
	if not threshold_seen or not pod_seen:
		_failure = "the ordinary route must cross the real threshold and enter Operations Pod"
	print("OPERATIONS_THRESHOLD_ROUTE: ", {"ticks": _tick_count,
		"spawn": spawn, "returned": _player.global_position, "support_paths": _support_paths.keys()})
	await _finish()


func _walk_to(target: Vector3, phase: String, waypoint: int) -> bool:
	for _walk_tick in 600:
		var offset := (target - _player.global_position).slide(Vector3.UP)
		if offset.length() <= 0.06 and _player.velocity.slide(Vector3.UP).length() <= 0.3:
			_release_movement()
			print("OPERATIONS_THRESHOLD_WAYPOINT: ", {"phase": phase,
				"waypoint": waypoint, "target": target, "position": _player.global_position})
			return true
		_steer(offset)
		if not await _tick(true, phase, waypoint):
			return false
	_failure = "real walking did not reach %s waypoint %d at %s" % [phase, waypoint, target]
	return false


## Preserve the real camera/input owners. Use their current camera axes and
## existing analog actions, with natural arrival braking near each fixed point.
func _steer(offset: Vector3) -> void:
	_release_movement()
	var camera_yaw := _player.get_node(^"CameraRig/CameraYaw") as Node3D
	var forward := (-camera_yaw.global_basis.z).slide(Vector3.UP).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	var direction := offset.normalized()
	var demand := Vector2(direction.dot(right), -direction.dot(forward))
	var arrival_strength := minf(1.0, offset.length() * 4.0 / _player.walk_speed)
	var deadzone := 0.0
	for action: StringName in MOVE_ACTIONS:
		deadzone += InputMap.action_get_deadzone(action) / float(MOVE_ACTIONS.size())
	# Input.get_vector removes this existing radial deadzone. Supplying its
	# corresponding real action strength gives the intended ordinary analog input.
	demand *= deadzone + (1.0 - deadzone) * arrival_strength
	if demand.x < 0:
		Input.action_press(&"move_left", -demand.x)
	elif demand.x > 0:
		Input.action_press(&"move_right", demand.x)
	if demand.y < 0:
		Input.action_press(&"move_forward", -demand.y)
	elif demand.y > 0:
		Input.action_press(&"move_back", demand.y)


func _tick(require_floor: bool, phase: String, waypoint: int) -> bool:
	await _observer.completed
	_tick_count += 1
	var motion: Dictionary = _player.get_step_up_assist_audit().completed_motion
	var excluded: Array[RID] = [_player.get_rid()]
	for body: PhysicsBody3D in _player.get_collision_exceptions():
		excluded.append(body.get_rid())
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _capsule.shape
	query.transform = _capsule.global_transform
	query.collision_mask = _player.collision_mask
	query.margin = 0.0
	query.exclude = excluded
	var space := _player.get_world_3d().direct_space_state
	var hits := space.intersect_shape(query)
	var head := SphereShape3D.new()
	head.radius = _shape.radius
	var head_query := PhysicsShapeQueryParameters3D.new()
	head_query.shape = head
	head_query.transform = _capsule.global_transform.translated_local(
		Vector3.UP * (_shape.height * 0.5 - _shape.radius))
	head_query.collision_mask = _player.collision_mask
	head_query.margin = 0.0
	head_query.exclude = excluded
	var head_hits := space.intersect_shape(head_query)
	var support_query := PhysicsRayQueryParameters3D.create(
		_player.global_position + Vector3.UP * 0.2,
		_player.global_position + Vector3.DOWN * 0.4, _player.collision_mask)
	support_query.exclude = excluded
	var support := space.intersect_ray(support_query)
	var support_body := support.get("collider") as Node
	var support_normal: Vector3 = support.get("normal", Vector3.ZERO)
	var supported: bool = is_instance_valid(support_body) and _game.world.is_ancestor_of(support_body) \
		and support_normal.dot(_player.up_direction) >= cos(_player.floor_max_angle)
	if supported:
		_support_paths[String(support_body.get_path())] = true
	var distance := _previous.distance_to(_player.global_position)
	var current: bool = int(motion.frame) == Engine.get_physics_frames() \
		and Engine.get_physics_frames() == _previous_frame + 1 \
		and motion.start == _previous and motion.end == _player.global_position and distance < 0.2
	var unchanged: bool = _player == _game.player and _player.is_physics_processing() \
		and _player.get_node(^"PlayerCollision") == _capsule and _capsule.shape == _shape \
		and not _capsule.disabled and _capsule.transform == _local_capsule \
		and is_equal_approx(_shape.radius, 0.38) and is_equal_approx(_shape.height, 1.94) \
		and _player.collision_layer == 2 and _player.collision_mask == 7 \
		and _player.up_direction == Vector3.UP and _player.get_gravity() == _gravity \
		and _player._get_effective_gravity() == _gravity and _player.gravity_multiplier == 1.0 \
		and is_equal_approx(_player.walk_speed, 5.8) and is_equal_approx(_player.safe_margin, 0.002) \
		and is_equal_approx(_player.floor_snap_length, 0.35)
	var floor_valid: bool = not require_floor or (_player.is_on_floor() and supported \
		and _player.get_floor_normal().dot(_player.up_direction) >= cos(_player.floor_max_angle))
	if not current or not unchanged or not floor_valid or not hits.is_empty() or not head_hits.is_empty():
		var contact := KinematicCollision3D.new()
		var overlaps := _player.test_move(_player.global_transform, Vector3.ZERO,
			contact, _player.safe_margin, true, 4)
		var contacts: Array = []
		if overlaps:
			for index in contact.get_collision_count():
				var collider := contact.get_collider(index) as Node
				contacts.append({"collider": String(collider.get_path()) if is_instance_valid(collider) else "",
					"normal": contact.get_normal(index), "depth": contact.get_depth()})
		print("OPERATIONS_THRESHOLD_FIRST_FAILURE: ", JSON.stringify({"tick": _tick_count,
			"frame": Engine.get_physics_frames(), "phase": phase, "waypoint": waypoint,
			"previous": _previous, "position": _player.global_position, "velocity": _player.velocity,
			"distance": distance, "motion": motion, "current": current, "unchanged": unchanged,
			"grounded": _player.is_on_floor(), "floor_normal": _player.get_floor_normal(),
			"supported": supported, "support": support, "capsule_transform": query.transform,
			"capsule_local": _capsule.transform, "radius": _shape.radius, "height": _shape.height,
			"margin": query.margin, "mask": query.collision_mask, "exclude": excluded,
			"hits": hits, "head_hits": head_hits, "rest_info": space.get_rest_info(query),
			"zero_motion_travel": contact.get_travel() if overlaps else Vector3.ZERO,
			"contacts": contacts, "gravity": _player._get_effective_gravity(),
			"expected_gravity": _gravity, "body_gravity": _player.get_gravity()}))
		_failure = "completed Main tick must retain actual full-capsule/head clearance, floor/support and unchanged motion contract"
		return false
	_previous = _player.global_position
	_previous_frame = Engine.get_physics_frames()
	return true


func _release_movement() -> void:
	for action: StringName in MOVE_ACTIONS:
		Input.action_release(action)


func _finish() -> void:
	_release_movement()
	for action in [&"sprint_boost", &"jump"]:
		Input.action_release(action)
	if is_instance_valid(_observer):
		_observer.queue_free()
	if is_instance_valid(_game):
		_game.queue_free()
	await process_frame
	await process_frame
	if _failure.is_empty():
		print("PLAYER_OPERATIONS_THRESHOLD_TEST_OK")
		quit(0)
	else:
		push_error("PLAYER_OPERATIONS_THRESHOLD_TEST_FAILED: " + _failure)
		quit(1)
