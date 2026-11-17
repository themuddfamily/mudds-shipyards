extends SceneTree

## Focused regression for the production PlayerController's locomotion step-up
## assist, added to close MAP-001…MAP-003.
##
## The defect class was: `CharacterBody3D` has no step solver, so `move_and_slide()`
## treated every authored lip at or above 0.15 m as a wall. The fix adds a bounded
## up-forward-down capsule probe. This suite pins both halves of that contract —
## the lips it must now mount, and the things it must still refuse to climb —
## against the real `scenes/player/player.tscn` capsule with real input actions.
##
## Step cases drive `move_forward` through the InputMap without jumping. The
## Ember contact regression also checks a real jump and unsupported edge.
## Nothing is teleported during a walk.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const AFT_SCENE := preload("res://scenes/world/modules/aft_junction_stack.tscn")
const MovingFrame := preload("res://scripts/physics/moving_interior_frame.gd")
const WORLD_LAYER := PhysicsLayers.WORLD

const WALK_FRAMES := 150

class AscendingCompletedPlayerTick extends Node:
	signal completed

	func _physics_process(_delta: float) -> void:
		completed.emit()

var _failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	await _test_analog_locomotion_and_neutral_braking()
	await _test_assist_contract()
	await _test_step_height_boundary()
	await _test_completed_step_event_expiry()
	await _test_refuses_to_step_into_a_void()
	await _test_refuses_a_lip_without_headroom()
	await _test_refuses_an_unwalkable_landing()
	await _test_does_not_displace_on_open_ground()
	await _test_steps_along_ship_local_up()
	await _test_ember_pad_floor_contact()
	await _test_ember_pad_snap_penetration()
	await _test_floor_snap_descends_walkable_slope()
	await _test_grounded_ascending_floor_capsule_clearance()
	await _test_aft_stair_base_lateral_floor_contact()
	await _test_floor_snap_recovery_requires_headroom()
	await _test_remote_cabin_interaction_support()
	await _test_rejected_remote_snap_stays_rejected()
	await _test_bulwark_captured_tangent_contact()
	_test_rime_pad_guard_correction_fence()
	_finish()


## The pad callback can synchronously retire its owner. An unsupported result
## must still pass a fresh owner fence before it changes position or velocity.
func _test_rime_pad_guard_correction_fence() -> void:
	var player := PLAYER_SCENE.instantiate() as PlayerController
	root.add_child(player)
	player.set_physics_process(false)
	player.set_process(false)
	var current := [true]
	var owner_checks := [0]
	var owner := func() -> bool:
		owner_checks[0] += 1
		return current[0]
	var target := Vector3(-2.0, 0.0, 0.0)
	var blocked_step := func(_previous: Vector3, _proposed: Vector3) -> Dictionary:
		current[0] = false
		return {"blocked": true, "position": target, "outward_normals": [Vector3.RIGHT]}
	player.set_rime_pad_step_guard(&"retiring", owner, blocked_step)
	player.velocity = Vector3.RIGHT
	player._constrain_rime_pad_step(Vector3.ZERO, &"retiring")
	_check(player.position == Vector3.ZERO and player.velocity == Vector3.RIGHT
		and int(player.get("_rime_pad_blocked_steps")) == 0 and owner_checks[0] == 2,
		"a Rime correction cannot move the body after its callback retires the owner")
	current[0] = true
	owner_checks[0] = 0
	var admitted_step := func(_previous: Vector3, _proposed: Vector3) -> Dictionary:
		return {}
	player.set_rime_pad_step_guard(&"admitted", owner, admitted_step)
	player._constrain_rime_pad_step(Vector3.ZERO, &"admitted")
	_check(player.position == Vector3.ZERO and player.velocity == Vector3.RIGHT
		and int(player.get("_rime_pad_blocked_steps")) == 0 and owner_checks[0] == 1,
		"an admitted Rime step validates its owner once and applies no correction")
	owner_checks[0] = 0
	var supported_correction := func(_previous: Vector3, _proposed: Vector3) -> Dictionary:
		return {"blocked": true, "position": target, "outward_normals": [Vector3.RIGHT]}
	player.set_rime_pad_step_guard(&"blocked", owner, supported_correction)
	player.velocity = Vector3(1.0, 0.0, -2.0)
	player._constrain_rime_pad_step(Vector3.ZERO, &"blocked")
	_check(player.position == target and player.velocity == Vector3(0.0, 0.0, -2.0)
		and int(player.get("_rime_pad_blocked_steps")) == 1 and owner_checks[0] == 2,
		"a current Rime correction retains both owner fences and removes only outward motion")
	player.position = Vector3.ZERO
	player.velocity = Vector3.RIGHT
	owner_checks[0] = 0
	var replacing_step := func(_previous: Vector3, _proposed: Vector3) -> Dictionary:
		player.set_rime_pad_step_guard(&"replacement", owner, admitted_step)
		return {"blocked": true, "position": target, "outward_normals": [Vector3.RIGHT]}
	player.set_rime_pad_step_guard(&"superseded", owner, replacing_step)
	player._constrain_rime_pad_step(Vector3.ZERO, &"superseded")
	_check(player.position == Vector3.ZERO and player.velocity == Vector3.RIGHT
		and StringName(player.get("_rime_pad_guard_token")) == &"replacement"
		and int(player.get("_rime_pad_blocked_steps")) == 0 and owner_checks[0] == 1,
		"a Rime callback replacing its guard cannot apply the superseded correction")
	player.free()


## Both prediction and the authoritative remote body share PlayerController.
## Partial input must stay partial through camera rotation and acceleration;
## normalization used to turn every nonzero demand into full walking speed.
func _test_analog_locomotion_and_neutral_braking() -> void:
	for remote in [false, true]:
		var rig := Node3D.new()
		root.add_child(rig)
		rig.add_child(_slab(Vector3(96.0, 1.0, 96.0), Vector3(0.0, -0.5, 0.0)))
		var player := PLAYER_SCENE.instantiate() as PlayerController
		player.position = Vector3(0.0, 0.05, 0.0)
		rig.add_child(player)
		player.set_camera_active(false)
		player.set_physics_process(false)
		player.set_remote_drive_enabled(remote)
		if not remote:
			player.set_control_enabled(true)
		var camera_yaw := player.get_node_or_null(^"CameraRig/CameraYaw") as Node3D
		if camera_yaw == null:
			_check(false, "analog fixture requires the authored CameraRig/CameraYaw pivot")
			for action in [&"move_forward", &"move_back", &"move_left", &"move_right", &"sprint_boost", &"jump"]:
				Input.action_release(action)
			player.clear_remote_intent()
			# Remove the floor and disabled body before later cases can query them.
			rig.free()
			await process_frame
			return
		camera_yaw.rotation.y = 0.7
		var tick := 1.0 / float(Engine.physics_ticks_per_second)
		for _settle in 20:
			await physics_frame
			player._physics_process(tick)
		_check(player.is_on_floor(), "analog %s player starts on real floor" % ("remote" if remote else "local"))
		for demand: Vector2 in [Vector2(0.0, -0.6), Vector2(0.0, -1.0), Vector2(0.6, -0.8)]:
			var sample := demand
			if remote:
				player.apply_remote_intent(sample, 0.7, false, false)
			else:
				Input.action_press(&"move_forward", -demand.y)
				Input.action_press(&"move_right", demand.x)
				sample = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			var before := player.global_position
			for _move in 30:
				await physics_frame
				player._physics_process(tick)
			var expected_speed := player.walk_speed * sample.length()
			var planar_velocity := player.velocity.slide(Vector3.UP)
			var actual_speed := planar_velocity.length()
			var intended := Vector3(sample.x, 0.0, sample.y).rotated(Vector3.UP, 0.7)
			_check(absf(actual_speed - expected_speed) < 0.01 and player.is_on_floor()
				and planar_velocity.normalized().dot(intended.normalized()) > 0.99
				and player.global_position.distance_to(before) > 0.1,
				"%s real-floor demand %s preserves analog magnitude and full/diagonal speed" % ["remote" if remote else "local", demand])
			if remote:
				player.clear_remote_intent()
			else:
				Input.action_release(&"move_forward")
				Input.action_release(&"move_right")
			for _neutral in 8:
				await physics_frame
				player._physics_process(tick)
			if demand.length() < 1.0:
				_check(player.velocity.slide(Vector3.UP).length() < 0.1 and player.is_on_floor(),
					"%s partial demand settles after eight actual neutral physics steps" % ("remote" if remote else "local"))
			for _neutral in 4:
				await physics_frame
				player._physics_process(tick)
			_check(player.velocity.slide(Vector3.UP).is_zero_approx(),
				"%s full/partial demand retains neutral deceleration" % ("remote" if remote else "local"))
		rig.queue_free()
		await process_frame


## The contract is reported from the live capsule, so a future collision-shape
## change cannot leave the documented bounds stale.
func _test_assist_contract() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	var audit := player.get_step_up_assist_audit()
	print("STEP_UP_ASSIST_AUDIT: ", audit)
	_check(
		is_equal_approx(float(audit["max_step_height"]), 0.30),
		"the step-up assist limit is the station's authored 0.30 m stair riser"
	)
	_check(
		bool(audit["within_capsule_radius"])
		and float(audit["max_step_height"]) <= float(audit["capsule_radius"]),
		"the step-up limit stays inside the capsule radius, so the body is only placed where the capsule could have rolled"
	)
	_check(
		is_equal_approx(
			float(audit["probe_reach"]),
			float(audit["capsule_radius"]) + float(audit["min_clearance"])
		),
		"the step probe reaches exactly one capsule radius plus clearance, derived from the live shape"
	)
	_check(
		bool(audit["requires_floor_contact"])
		and bool(audit["requires_wall_contact"])
		and bool(audit["requires_walkable_landing"])
		and not bool(audit["steps_into_void"]),
		"the assist declares its floor, wall, walkable-landing and no-void bounds"
	)
	rig.queue_free()
	await process_frame


## Boundary case, both directions. 0.15 m is the exact height the pre-fix
## controller failed at; 0.31 m is one millimetre past the declared limit and
## must stay a wall, so a widened limit cannot pass this suite unnoticed.
func _test_step_height_boundary() -> void:
	var mounted := PackedStringArray()
	var refused := PackedStringArray()
	for height in [0.14, 0.15, 0.25, 0.30, 0.31, 0.35, 0.45]:
		if await _walks_up_lip(float(height)):
			mounted.append("%.2f" % height)
		else:
			refused.append("%.2f" % height)
	print("STEP_UP_MOUNTED: ", mounted, " REFUSED: ", refused)
	_check(
		mounted == PackedStringArray(["0.14", "0.15", "0.25", "0.30"]),
		"continuous move_forward mounts every lip up to and including the 0.30 m limit, with no jump"
	)
	_check(
		refused == PackedStringArray(["0.31", "0.35", "0.45"]),
		"a lip one millimetre past the limit, and anything taller, remains a wall"
	)


## The assist may only mount a lip it is standing against. It must not bridge an
## open gap in the deck, and it must not climb the far face once the body is in
## the pit — even though the far platform's top is only 0.30 m above the deck the
## body started on.
func _test_refuses_to_step_into_a_void() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	# Near deck, top y = 0, ending at z = -4.
	rig.add_child(_slab(Vector3(8.0, 1.0, 8.0), Vector3(0.0, -0.5, 0.0)))
	# Pit floor 3 m down, spanning the gap and beyond.
	rig.add_child(_slab(Vector3(8.0, 1.0, 10.0), Vector3(0.0, -3.5, -9.0)))
	# Far platform, top y = 0.30 — one exact step above the near deck, but 1.0 m
	# of open air away from it and 3.30 m above the pit floor.
	rig.add_child(_slab(Vector3(8.0, 3.3, 7.0), Vector3(0.0, -1.35, -8.5)))
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	var result := await _walk(player, Vector3(0.0, 0.05, 2.0), WALK_FRAMES)
	print("GAP_AND_FACE_WALK: ", result)
	var final_position := result["final"] as Vector3
	_check(
		final_position.y < -2.5,
		"the assist does not bridge an open gap: the body falls into the pit instead of stepping across"
	)
	_check(
		final_position.z > -5.4,
		"the assist does not climb the 3.30 m pit face to reach a platform only one step above where it started"
	)
	rig.queue_free()
	await process_frame


## Headroom bound: the same climbable lip becomes a wall when the capsule cannot
## be lifted over it.
func _test_refuses_a_lip_without_headroom() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	rig.add_child(_slab(Vector3(8.0, 1.0, 8.0), Vector3(0.0, -0.5, 0.0)))
	rig.add_child(_slab(Vector3(8.0, 1.25, 8.0), Vector3(0.0, -0.375, -8.0)))
	# Ceiling 2.10 m over the near deck: the 1.94 m standing capsule fits and
	# walks normally, but it cannot be lifted the 0.32 m the probe needs.
	rig.add_child(_slab(Vector3(8.0, 0.4, 14.0), Vector3(0.0, 2.30, -5.0)))
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	var result := await _walk(player, Vector3(0.0, 0.05, 2.0), WALK_FRAMES)
	print("NO_HEADROOM_WALK: ", result)
	var final_position := result["final"] as Vector3
	_check(
		final_position.y < 0.20 and final_position.z > -4.2,
		"a 0.25 m lip under a low ceiling is not mounted, because the capsule cannot be lifted clear"
	)
	rig.queue_free()
	await process_frame


## The mutation that matters most: without the walkable-landing bound the assist
## would step 0.30 m up an unwalkable slope every physics tick and turn it into a
## staircase. A 65 degree face — well past the body's 50 degree floor_max_angle —
## must stay a wall no matter how long the player leans on it.
func _test_refuses_an_unwalkable_landing() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	# A deck the body cannot walk off, so nothing below can be mistaken for a pass.
	rig.add_child(_slab(Vector3(16.0, 1.0, 20.0), Vector3(0.0, -0.5, -6.0)))
	# A 65 degree face whose foot meets the deck plane exactly at z = -4.
	var face := _slab(Vector3(12.0, 2.0, 12.0), Vector3(0.0, 5.015, -7.442))
	face.rotation_degrees = Vector3(65.0, 0.0, 0.0)
	rig.add_child(face)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	var result := await _walk(player, Vector3(0.0, 0.05, 2.0), WALK_FRAMES)
	print("UNWALKABLE_LANDING_WALK: ", result)
	var final_position := result["final"] as Vector3
	_check(
		final_position.y < 0.05,
		"a face steeper than floor_max_angle is never mounted, however many ticks the body pushes into it"
	)
	_check(
		final_position.z > -4.6,
		"the body stays at the foot of the steep face instead of stepping up it"
	)
	rig.queue_free()
	await process_frame


## The assist must never fire on open ground: no per-frame displacement may
## exceed what ordinary locomotion could produce.
func _test_does_not_displace_on_open_ground() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	rig.add_child(_slab(Vector3(40.0, 1.0, 40.0), Vector3(0.0, -0.5, 0.0)))
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	player.teleport_to(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 10.0)))
	for _settle in 10:
		await physics_frame
	var tick := 1.0 / float(Engine.physics_ticks_per_second)
	var budget := player.sprint_speed * tick * 1.5
	var previous := player.global_position
	var largest := 0.0
	var largest_rise := 0.0
	Input.action_press(&"move_forward")
	for _frame in 90:
		await physics_frame
		var moved := player.global_position - previous
		largest = maxf(largest, moved.length())
		largest_rise = maxf(largest_rise, moved.y)
		previous = player.global_position
	Input.action_release(&"move_forward")
	await physics_frame
	print("OPEN_GROUND_MAX_STEP: ", largest, " budget=", budget, " max_rise=", largest_rise)
	_check(
		largest <= budget,
		"walking across open ground never produces a step-sized displacement"
	)
	_check(
		largest_rise <= 0.01,
		"walking across open ground never lifts the body"
	)
	rig.queue_free()
	await process_frame


## The assist resolves in the body's current up direction, not world up, so it
## works aboard a rotated moving interior exactly as it does on the station.
func _test_steps_along_ship_local_up() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var frame := Node3D.new()
	frame.name = "TiltedInterior"
	frame.rotation_degrees = Vector3(0.0, 0.0, 22.0)
	rig.add_child(frame)
	frame.add_child(_slab(Vector3(8.0, 1.0, 8.0), Vector3(0.0, -0.5, 0.0)))
	frame.add_child(_slab(Vector3(8.0, 1.25, 8.0), Vector3(0.0, -0.375, -8.0)))
	var coordinator := MovingFrame.new()
	coordinator.name = "InteriorFrame"
	coordinator.authority_mode = MovingFrame.AuthorityMode.UNRESTRICTED
	frame.add_child(coordinator)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	await physics_frame

	var frame_basis := frame.global_basis.orthonormalized()
	var frame_up := frame_basis.y
	player.teleport_to(Transform3D(frame_basis, frame.global_transform * Vector3(0.0, 0.05, 2.0)))
	var registration := coordinator.register_occupant(player)
	_check(
		bool(registration["registered"]),
		"the production capsule registers with a rotated MovingInteriorFrame"
	)
	for _settle in 20:
		await physics_frame
	var start := player.global_position
	Input.action_press(&"move_forward")
	var climbed := false
	for _frame in WALK_FRAMES:
		await physics_frame
		var offset := player.global_position - start
		if offset.dot(frame_basis.z) < -4.5 and offset.dot(frame_up) >= 0.22:
			climbed = true
			break
	Input.action_release(&"move_forward")
	await physics_frame
	var offset_final := player.global_position - start
	print(
		"SHIP_LOCAL_STEP: local_up_rise=", offset_final.dot(frame_up),
		" world_y_rise=", offset_final.y,
		" local_forward=", -offset_final.dot(frame_basis.z)
	)
	_check(
		climbed,
		"the assist mounts a 0.25 m ship-local lip aboard a 22 degree rolled moving interior"
	)
	_check(
		offset_final.dot(frame_up) > absf(offset_final.y) - 0.01,
		"the rise is resolved along ship-local up rather than world up"
	)
	coordinator.unregister_occupant(player, false, &"test_teardown")
	rig.queue_free()
	await process_frame


## A naturally reached Ember pad pose exposed native capsule contact loss at the
## default 1 mm recovery margin. Stage that recorded pose, then use continuous
## collision motion; no position correction occurs during the walk.
func _test_ember_pad_floor_contact() -> void:
	var original_time_scale := Engine.time_scale
	Engine.time_scale = 5.0
	var rig := Node3D.new()
	root.add_child(rig)
	rig.add_child(_slab(Vector3(96.0, 0.5, 96.0), Vector3(0.0, -60.21875, -290.2366)))
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.position = Vector3(30.0, -59.96, -290.4699)
	rig.add_child(player)
	player.set_physics_process(false)
	await physics_frame
	for _settle in 11:
		await physics_frame
		player._apply_gravity(1.0 / 12.0)
		player._move_in_interior_collision_frame(1.0 / 12.0)
	player.position = Vector3(41.986328125, -59.967742919921875, -290.46990966796875)
	var lost_floor := 0
	var penetrated_floor := false
	var direction := 1.0
	for _frame in 80:
		await physics_frame
		player.velocity.x = player.walk_speed * direction
		player._apply_gravity(1.0 / 12.0)
		player._move_in_interior_collision_frame(1.0 / 12.0)
		if not player.is_on_floor():
			lost_floor += 1
		penetrated_floor = penetrated_floor or player.position.y < -60.06875
		if player.position.x > 46.0:
			direction = -1.0
		elif player.position.x < 30.0:
			direction = 1.0
	_check(lost_floor == 0 and not penetrated_floor,
		"the recorded Ember pad contact stays grounded above the floor through repeated physical crossings")

	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	var jump_start := player.position
	Input.action_press(&"jump")
	await physics_frame
	await physics_frame
	Input.action_release(&"jump")
	_check(not player.is_on_floor() and player.position.y > jump_start.y + 0.1,
		"the contact recovery margin preserves a real input-driven jump off the pad")
	for _land in 90:
		await physics_frame
		if player.is_on_floor():
			break
	_check(player.is_on_floor(), "the jumping capsule lands on the same physical pad")
	player.set_physics_process(false)
	for _edge in 80:
		await physics_frame
		player.velocity.x = player.walk_speed
		player._apply_gravity(1.0 / 12.0)
		player._move_in_interior_collision_frame(1.0 / 12.0)
		if player.position.x > 50.0 and player.position.y < -60.5:
			break
	_check(not player.is_on_floor() and player.position.x > 48.0
		and player.position.y < -60.5,
		"walking beyond the real pad edge loses support and falls instead of retaining false floor contact")
	rig.queue_free()
	await process_frame
	Engine.time_scale = original_time_scale


## This pose and velocity were captured after a real terrain-to-pad return.
## Native floor snapping moved the capsule down exactly 0.175 m through the
## pad, with is_on_floor() true and no slide collisions. Stage the recorded
## start after physical settling, then let the real motor perform the step.
func _test_ember_pad_snap_penetration() -> void:
	var original_time_scale := Engine.time_scale
	Engine.time_scale = 5.0
	var rig := Node3D.new()
	root.add_child(rig)
	rig.position.x = 12000.0
	var pad := _slab(Vector3(96.0, 0.5, 96.0), Vector3(-12000.0, -60.21875, -297.4707))
	rig.add_child(pad)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.transform = Transform3D(
		Basis(Vector3.UP, -PI / 2.0), Vector3(-11954.8798828125, -59.96, -297.704040527)
	)
	rig.add_child(player)
	player.set_physics_process(false)
	await physics_frame
	for _settle in 11:
		await physics_frame
		player._apply_gravity(1.0 / 12.0)
		player._move_in_interior_collision_frame(1.0 / 12.0)
	player.global_position = Vector3(45.1201171875, -59.9664421081543, -297.704040527)
	var contact := KinematicCollision3D.new()
	_check(player.is_on_floor() and player.test_move(
		player.global_transform, Vector3.DOWN * 0.01, contact, player.safe_margin, true
	) and contact.get_collider() == pad and contact.get_normal().dot(Vector3.UP) > 0.99,
		"recorded snap fixture starts with real capsule contact on the exact pad")
	var minimum_feet_y := player.global_position.y
	for _frame in 5:
		await physics_frame
		player.velocity = Vector3(-player.walk_speed, 0.0, 0.0)
		player._apply_gravity(1.0 / 12.0)
		player._move_in_interior_collision_frame(1.0 / 12.0)
		minimum_feet_y = minf(minimum_feet_y, player.global_position.y)
	_check(player.is_on_floor() and player.global_position.x < 43.0
		and minimum_feet_y >= -59.96875 - player.safe_margin
		and is_equal_approx(player.floor_snap_length, 0.35),
		"real pad return keeps the capsule above the solid plane without shortening floor snap")
	rig.queue_free()
	await process_frame
	Engine.time_scale = original_time_scale


func _test_floor_snap_descends_walkable_slope() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var slope_angle := atan(0.05)
	var ramp := _slab(Vector3(20.0, 0.5, 20.0), Vector3(0.0, -0.25 / cos(slope_angle), 0.0))
	ramp.rotation.x = -slope_angle
	rig.add_child(ramp)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	player.teleport_to(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.15, 2.0)))
	for _settle in 15:
		await physics_frame
	var kept_floor := player.is_on_floor()
	var initial_height := player.position.y
	Input.action_press(&"move_forward")
	for _frame in 90:
		await physics_frame
		kept_floor = kept_floor and player.is_on_floor()
	Input.action_release(&"move_forward")
	_check(kept_floor and player.position.z < -4.0 and initial_height - player.position.y > 0.30,
		"floor snap keeps real contact while descending a walkable slope")
	rig.queue_free()
	await process_frame
	for fixture: Transform3D in [Transform3D.IDENTITY,
		Transform3D(Basis(Vector3.UP, deg_to_rad(35)), Vector3(30, 0.38, -20))]:
		await _test_convex_floor_snap_capsule_clearance(fixture)


## A real 1:4 convex floor exposes the sub-safe-margin recovery that used to
## return success while the unchanged full capsule still intersected its plane.
func _test_convex_floor_snap_capsule_clearance(fixture: Transform3D) -> void:
	var rig := Node3D.new()
	rig.transform = fixture
	root.add_child(rig)
	var ramp := StaticBody3D.new()
	ramp.collision_layer = WORLD_LAYER
	var collision := CollisionShape3D.new()
	var convex := ConvexPolygonShape3D.new()
	convex.points = PackedVector3Array([
		Vector3(-1.2, 2, 0), Vector3(1.2, 2, 0),
		Vector3(1.2, 0, 8), Vector3(-1.2, 0, 8),
		Vector3(-1.2, 1.92, 0), Vector3(1.2, 1.92, 0),
		Vector3(1.2, -0.08, 8), Vector3(-1.2, -0.08, 8)])
	collision.shape = convex
	ramp.add_child(collision)
	rig.add_child(ramp)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.position = Vector3(0, 1.78, 1)
	rig.add_child(player)
	player.set_camera_active(false)
	for _settle in 20:
		await physics_frame
		await process_frame
	var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule.shape
	query.collision_mask = player.collision_mask
	query.exclude = [player.get_rid()]
	query.margin = 0.0
	var start := player.position
	var previous := player.global_position
	var kept_clear := player.is_on_floor()
	var complete_ticks := true
	Input.action_press(&"move_back")
	for index in 50:
		await physics_frame
		await process_frame
		var motion: Dictionary = player.get_step_up_assist_audit().completed_motion
		complete_ticks = complete_ticks and int(motion.frame) == Engine.get_physics_frames() \
			and motion.end == player.global_position and previous.distance_to(player.global_position) < 0.2
		query.transform = capsule.global_transform
		var hits := player.get_world_3d().direct_space_state.intersect_shape(query)
		if kept_clear and (not player.is_on_floor() or not hits.is_empty()):
			print("CONVEX_FLOOR_SNAP_OPERANDS: ", {"fixture": fixture, "tick": index,
				"completed_motion": motion, "position": player.global_position,
				"on_floor": player.is_on_floor(), "query_transform": query.transform,
				"hits": hits, "rest_info": player.get_world_3d().direct_space_state.get_rest_info(query)})
		kept_clear = kept_clear and player.is_on_floor() and hits.is_empty()
		previous = player.global_position
	Input.action_release(&"move_back")
	_check(kept_clear and complete_ticks and player.position.z - start.z > 4.0
		and start.y - player.position.y > 1.0,
		"real 1:4 convex descent keeps full capsule clear on every completed tick " + str(fixture))
	rig.queue_free()
	await process_frame


## Real 1:3 floor contact can retain sub-margin overlap while walking uphill.
## Exercise both convex and rotated-box collision at the completed scene pose.
func _test_grounded_ascending_floor_capsule_clearance() -> void:
	for fixture: Transform3D in [Transform3D.IDENTITY,
		Transform3D(Basis(Vector3.UP, deg_to_rad(35)), Vector3(30, 0.38, -20))]:
		for convex_floor in [true, false]:
			var rig := Node3D.new()
			rig.transform = fixture
			root.add_child(rig)
			var ramp := StaticBody3D.new()
			ramp.collision_layer = WORLD_LAYER
			var collision := CollisionShape3D.new()
			if convex_floor:
				var convex := ConvexPolygonShape3D.new()
				convex.points = PackedVector3Array([
					Vector3(-1.2, 0, 0), Vector3(1.2, 0, 0),
					Vector3(1.2, 8.0 / 3.0, 8), Vector3(-1.2, 8.0 / 3.0, 8),
					Vector3(-1.2, -0.08, 0), Vector3(1.2, -0.08, 0),
					Vector3(1.2, 8.0 / 3.0 - 0.08, 8), Vector3(-1.2, 8.0 / 3.0 - 0.08, 8)])
				collision.shape = convex
			else:
				var angle: float = atan(1.0 / 3.0)
				var box := BoxShape3D.new()
				box.size = Vector3(2.4, 0.08, 8.0 / cos(angle))
				collision.shape = box
				ramp.position = Vector3(0, 4.0 / 3.0 - 0.04 / cos(angle), 4)
				ramp.rotation.x = -angle
			ramp.add_child(collision)
			rig.add_child(ramp)
			var player := PLAYER_SCENE.instantiate() as PlayerController
			player.position = Vector3(0, 1.0 / 3.0 + 0.05, 1)
			rig.add_child(player)
			player.set_camera_active(false)
			var observer := AscendingCompletedPlayerTick.new()
			observer.process_physics_priority = player.process_physics_priority + 1
			rig.add_child(observer)
			for _settle in 20:
				await observer.completed
			var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = capsule.shape
			query.collision_mask = player.collision_mask
			query.exclude = [player.get_rid()]
			query.margin = 0.0
			var start: Vector3 = player.position
			var previous: Vector3 = player.global_position
			var previous_frame: int = Engine.get_physics_frames()
			var kept_clear: bool = player.is_on_floor()
			var initial_floor: bool = kept_clear
			var initial_world: Vector3 = player.global_position
			var initial_frame: int = previous_frame
			var completed_ticks: int = 0
			Input.action_press(&"move_back")
			for index in 60:
				await observer.completed
				completed_ticks += 1
				var motion: Dictionary = player.get_step_up_assist_audit().completed_motion
				query.transform = capsule.global_transform
				var hits: Array[Dictionary] = player.get_world_3d().direct_space_state.intersect_shape(query)
				var tick_clear: bool = player.is_on_floor() and hits.is_empty() \
					and int(motion.frame) == Engine.get_physics_frames() \
					and Engine.get_physics_frames() == previous_frame + 1 \
					and motion.start == previous and motion.end == player.global_position \
					and previous.distance_to(player.global_position) < 0.2
				if not tick_clear:
					print("ASCENDING_FLOOR_FIRST_FAILURE: ", {"fixture": fixture,
						"convex": convex_floor, "index": index, "motion": motion,
						"position": player.global_position, "velocity": player.velocity,
						"floor": player.is_on_floor(), "normal": player.get_floor_normal(),
						"query_transform": query.transform, "hits": hits,
						"rest_info": player.get_world_3d().direct_space_state.get_rest_info(query)})
					kept_clear = false
					break
				previous = player.global_position
				previous_frame = Engine.get_physics_frames()
				if completed_ticks >= 50 and player.position.z - start.z > 4.0 \
						and player.position.y - start.y > 1.3:
					break
			var camera_yaw := player.get_node(^"CameraRig/CameraYaw") as Node3D
			print("ASCENDING_FLOOR_RESULT: ", JSON.stringify({"fixture": fixture,
				"convex": convex_floor, "initial_floor": initial_floor, "kept_clear": kept_clear,
				"start_local": start, "end_local": player.position,
				"start_world": initial_world, "end_world": player.global_position,
				"local_displacement": player.position - start,
				"world_displacement": player.global_position - initial_world,
				"camera_yaw_local_basis": camera_yaw.basis,
				"camera_yaw_world_basis": camera_yaw.global_basis,
				"player_world_basis": player.global_basis, "walk_speed": player.walk_speed,
				"velocity": player.velocity, "on_floor": player.is_on_floor(),
				"input_vector": Input.get_vector("move_left", "move_right", "move_forward", "move_back"),
				"input_strengths": {"left": Input.get_action_strength(&"move_left"),
					"right": Input.get_action_strength(&"move_right"),
					"forward": Input.get_action_strength(&"move_forward"),
					"back": Input.get_action_strength(&"move_back")},
				"initial_frame": initial_frame, "final_frame": Engine.get_physics_frames(),
				"completed_ticks": completed_ticks, "body_gravity": player.get_gravity(),
				"effective_gravity": player._get_effective_gravity()}))
			Input.action_release(&"move_back")
			_check(kept_clear and player.position.z - start.z > 4.0 \
				and player.position.y - start.y > 1.3,
				"real 1:3 %s ascent keeps unchanged full capsule clear each completed tick %s" \
				% ["convex" if convex_floor else "rotated-box", fixture])
			rig.queue_free()
			await process_frame
			if not kept_clear:
				return


## The native handback lost floor contact walking east off the ramp's side,
## above the real landing. Keep the authored module and its world coordinates:
## a flat-floor proxy does not contain this curved capsule/box-edge transition.
func _test_aft_stair_base_lateral_floor_contact() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var aft := AFT_SCENE.instantiate() as Node3D
	aft.position = Vector3(0.0, 0.0, 48.0)
	rig.add_child(aft)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.position = Vector3(-5.69329977035522, 0.270108997821808, 51.2723426818848)
	player.velocity = Vector3.ZERO
	rig.add_child(player)
	player.set_physics_process(false)
	_check(not player.is_physics_processing(), "Aft fixture disables automatic physics after the Player enters the tree")
	player.set_camera_active(false)
	for action in [&"move_forward", &"move_back", &"move_left", &"move_right", &"sprint_boost", &"jump"]:
		Input.action_release(action)
	var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
	var source_ids := [aft.get_instance_id(), player.get_instance_id(),
		capsule.get_instance_id(), capsule.shape.get_instance_id()]
	var tick := 1.0 / 60.0
	var previous_end := player.global_position
	var previous_engine_frame := Engine.get_physics_frames()
	var audit := player.get_step_up_assist_audit()
	var authored := Engine.physics_ticks_per_second == 60 and is_equal_approx(Engine.time_scale, 1.0) \
		and is_equal_approx(player.walk_speed, 5.8) and is_equal_approx(player.sprint_speed, 9.2) \
		and is_equal_approx(float(ProjectSettings.get_setting("physics/3d/default_gravity")), 18.0) \
		and is_equal_approx(player.gravity_multiplier, 1.0) and is_equal_approx(player.floor_snap_length, 0.35) \
		and is_equal_approx(float(audit.capsule_radius), 0.38) and is_equal_approx(float(audit.capsule_height), 1.94)
	_check(authored, "Aft crossing retains authored physics rate, gait, gravity, floor snap and capsule")
	var ready := false
	for settle in 20:
		await physics_frame
		var before := player.global_position
		player._physics_process(tick)
		var sample := _aft_stair_base_sample(player, aft, "settle", settle, before, source_ids, previous_end, previous_engine_frame)
		previous_end = player.global_position
		previous_engine_frame = Engine.get_physics_frames()
		print("AFT_STAIR_BASE_TICK: ", JSON.stringify(sample))
		if not bool(sample.consecutive_motion):
			_check(false, "NOT_REPRODUCED: unobserved movement or automatic physics between Aft settle samples")
			rig.queue_free()
			await process_frame
			return
		ready = bool(sample.grounded) and bool(sample.supported) \
			and String(sample.support_collider).ends_with("/Circulation/ContinuousStairRamp") \
			and bool(sample.capsule_contact) and bool(sample.motion_current) and bool(sample.sources_current)
		if ready:
			break
	_check(ready, "NOT_REPRODUCED: captured Aft resting pose establishes real current ramp floor contact within twenty neutral ticks")
	if not authored or not ready:
		rig.queue_free()
		await process_frame
		return
	var camera_yaw := player.get_node(^"CameraRig/CameraYaw") as Node3D
	camera_yaw.rotation.y = atan2(-0.99879664, 0.04879136)
	var guard := player.sprint_speed / 60.0 * 1.25 + 0.02
	var first_failure: Dictionary = {}
	var visited: Dictionary = {}
	var reached := false
	Input.action_press(&"move_forward")
	for frame in 70:
		await physics_frame
		var before := player.global_position
		player._physics_process(tick)
		var sample := _aft_stair_base_sample(player, aft, "walk", frame, before, source_ids, previous_end, previous_engine_frame)
		previous_end = player.global_position
		previous_engine_frame = Engine.get_physics_frames()
		print("AFT_STAIR_BASE_TICK: ", JSON.stringify(sample))
		visited[sample.support_collider] = true
		if not bool(sample.grounded) or not bool(sample.supported) \
				or float(sample.distance) > guard or not bool(sample.motion_current) \
				or not bool(sample.sources_current) or not bool(sample.step_up_empty) or not bool(sample.consecutive_motion):
			first_failure = sample
			break
		if player.global_position.x >= -0.3:
			reached = true
			break
	Input.action_release(&"move_forward")
	for frame in 12:
		await physics_frame
		var before := player.global_position
		player._physics_process(tick)
		var sample := _aft_stair_base_sample(player, aft, "neutral", frame, before, source_ids, previous_end, previous_engine_frame)
		previous_end = player.global_position
		previous_engine_frame = Engine.get_physics_frames()
		print("AFT_STAIR_BASE_TICK: ", JSON.stringify(sample))
		if not bool(sample.consecutive_motion):
			first_failure = sample
		if first_failure.is_empty() and (not bool(sample.grounded) or not bool(sample.supported) \
				or float(sample.distance) > guard or not bool(sample.motion_current) \
				or not bool(sample.sources_current) or not bool(sample.step_up_empty)):
			first_failure = sample
	if not first_failure.is_empty():
		print("AFT_STAIR_BASE_FIRST_FAILURE: ", JSON.stringify(first_failure))
		var captured_loss := bool(first_failure.consecutive_motion) \
			and bool(first_failure.motion_current) and bool(first_failure.sources_current) \
			and bool(first_failure.step_up_empty) and float(first_failure.distance) <= guard \
			and not bool(first_failure.grounded) and bool(first_failure.supported) \
			and String(first_failure.support_collider).ends_with("/LowerOpenDeck/StairBaseLanding") \
			and float(first_failure.position[0]) > -4.5 and float(first_failure.position[0]) < -3.5 \
			and float(first_failure.position[1]) > 0.1 and float(first_failure.position[1]) < 0.3 \
			and float(first_failure.position[2]) > 51.0 and float(first_failure.position[2]) < 51.5
		_check(false, "AFT_STAIR_BASE_GROUND_CONTACT_LOSS" if captured_loss \
			else "NOT_REPRODUCED: Aft crossing failed outside the captured supported landing transition")
	else:
		var route_current := visited.has(String(aft.get_path()) + "/Structure/Circulation/ContinuousStairRamp") \
			and visited.has(String(aft.get_path()) + "/Structure/LowerOpenDeck/StairBaseLanding") \
			and visited.has(String(aft.get_path()) + "/Structure/LowerOpenDeck/ConnectionDeck")
		_check(reached and route_current and player.velocity.is_zero_approx(),
			"AFT_STAIR_BASE_CONTACT_OK: real ramp-to-landing-to-deck walk and twelve neutral ticks retain floor, support, motion bounds and identities")
	rig.queue_free()
	await process_frame


## Sample the current query/collider and current completed tick, never a saved
## support flag. The short capsule contact probe is diagnostic; the independent
## downward support ray also records the landing below the failed native pose.
func _aft_stair_base_sample(player: PlayerController, aft: Node3D, phase: String,
		index: int, before: Vector3, source_ids: Array, previous_end: Vector3, previous_frame: int) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(player.global_position + Vector3.UP * 0.2,
		player.global_position + Vector3.DOWN * 0.3, player.collision_mask)
	query.exclude = [player.get_rid()]
	query.collide_with_areas = false
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	var collider := hit.get("collider") as Node3D
	var supported := is_instance_valid(collider) and aft.is_ancestor_of(collider) \
		and not collider.is_queued_for_deletion() \
		and (hit.get("normal", Vector3.ZERO) as Vector3).dot(player.up_direction) >= cos(player.floor_max_angle)
	var contact := KinematicCollision3D.new()
	var capsule_contact := player.test_move(player.global_transform, Vector3.DOWN * 0.01,
		contact, player.safe_margin, true)
	var contact_collider: Node = contact.get_collider() as Node if capsule_contact else null
	var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
	var motion: Dictionary = player.get_step_up_assist_audit().completed_motion
	var current_ids := [aft.get_instance_id(), player.get_instance_id(),
		capsule.get_instance_id(), capsule.shape.get_instance_id()]
	var delta := player.global_position - before
	var slides: Array = []
	for slide_index in player.get_slide_collision_count():
		var slide := player.get_slide_collision(slide_index)
		var slide_collider := slide.get_collider() as Node
		slides.append({"collider": String(slide_collider.get_path()) if is_instance_valid(slide_collider) else "",
			"normal": slide.get_normal(), "travel": slide.get_travel()})
	return {"phase": phase, "index": index, "frame": Engine.get_physics_frames(),
		"previous_frame": previous_frame,
		"previous_end": [previous_end.x, previous_end.y, previous_end.z],
		"before": [before.x, before.y, before.z],
		"consecutive_motion": before == previous_end and not player.is_physics_processing() \
			and Engine.get_physics_frames() == previous_frame + 1,
		"position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"velocity": [player.velocity.x, player.velocity.y, player.velocity.z],
		"delta": [delta.x, delta.y, delta.z], "distance": delta.length(),
		"grounded": player.is_on_floor(), "floor_normal": player.get_floor_normal(),
		"supported": supported, "support_collider": String(collider.get_path()) if is_instance_valid(collider) else "",
		"support_collider_id": collider.get_instance_id() if is_instance_valid(collider) else 0,
		"support_position": hit.get("position", Vector3.INF), "support_normal": hit.get("normal", Vector3.ZERO),
		"capsule_contact": capsule_contact, "capsule_contact_normal": contact.get_normal() if capsule_contact else Vector3.ZERO,
		"capsule_contact_collider": String(contact_collider.get_path()) if is_instance_valid(contact_collider) else "",
		"slides": slides, "completed_motion": motion, "source_ids": current_ids,
		"sources_current": source_ids == current_ids and aft.is_inside_tree() and player.is_inside_tree() and not capsule.disabled,
		"motion_current": int(motion.get("frame", -1)) == Engine.get_physics_frames() \
			and motion.get("start", Vector3.INF) == before and motion.get("end", Vector3.INF) == player.global_position,
		"step_up_empty": (motion.get("step_up", {}) as Dictionary).is_empty()}


func _test_floor_snap_recovery_requires_headroom() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var pad := _slab(Vector3(96.0, 0.5, 96.0), Vector3(0.0, -60.21875, -297.4707))
	rig.add_child(pad)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.transform = Transform3D(
		Basis(Vector3.UP, -PI / 2.0), Vector3(44.63671875, -59.9664421081543, -297.704040527)
	)
	rig.add_child(player)
	player.set_physics_process(false)
	await physics_frame
	var before_snap := player.global_transform
	player.apply_floor_snap()
	var snapped := player.global_transform
	_check(player.is_on_floor(), "blocked recovery fixture obtains real capsule floor contact")
	if before_snap.origin.y - snapped.origin.y <= 0.1:
		# An official engine repair may make this workaround unnecessary.
		_check(snapped.origin.y >= -59.96875 - player.safe_margin,
			"native floor snap already keeps the recorded capsule above the pad")
		rig.queue_free()
		await process_frame
		return
	# The current capsule fits below this ceiling, but a full upward recovery
	# would pinch it. The speculative overlap solver must reject that position.
	var ceiling := _slab(Vector3(4.0, 0.2, 4.0),
		snapped.origin + Vector3(0.0, 1.94 + 0.02 + 0.1, 0.0))
	rig.add_child(ceiling)
	await physics_frame
	player._recover_floor_snap_penetration(before_snap, Vector3.LEFT * player.walk_speed, true)
	_check(player.global_transform == snapped,
		"floor-snap recovery rejects a capsule pinched between floor and ceiling")
	rig.queue_free()
	await process_frame


func _walks_up_lip(height: float) -> bool:
	var rig := Node3D.new()
	root.add_child(rig)
	rig.add_child(_slab(Vector3(8.0, 1.0, 8.0), Vector3(0.0, -0.5, 0.0)))
	rig.add_child(_slab(Vector3(8.0, 1.0 + height, 8.0), Vector3(0.0, -0.5 + height * 0.5, -8.0)))
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	await process_frame
	player.teleport_to(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 2.0)))
	for _settle in 10:
		await physics_frame
	Input.action_press(&"move_forward")
	var climbed := false
	var successful_events := 0
	for _frame in WALK_FRAMES:
		await physics_frame
		var motion: Dictionary = player.get_step_up_assist_audit().get("completed_motion", {})
		if not (motion.get("step_up", {}) as Dictionary).is_empty():
			successful_events += 1
		if player.global_position.z < -4.5 and player.global_position.y >= height - 0.02:
			climbed = true
			break
	Input.action_release(&"move_forward")
	await physics_frame
	if height > 0.30:
		_check(successful_events == 0, "a refused %.2f m lip never creates a successful step event" % height)
	elif height >= 0.25:
		_check(successful_events > 0, "a genuinely mounted %.2f m lip retains an actual successful step event" % height)
	rig.queue_free()
	await process_frame
	return climbed


## Real InputMap movement reaches the solver, then a normal tick or the seated
## early-return path expires that actual event. No fabricated proof is seeded.
func _test_completed_step_event_expiry() -> void:
	for seated_next in [false, true]:
		var rig := Node3D.new()
		root.add_child(rig)
		rig.add_child(_slab(Vector3(8.0, 1.0, 8.0), Vector3(0.0, -0.5, 0.0)))
		rig.add_child(_slab(Vector3(8.0, 1.25, 8.0), Vector3(0.0, -0.375, -8.0)))
		var player := PLAYER_SCENE.instantiate() as PlayerController
		rig.add_child(player)
		await process_frame
		player.set_physics_process(false)
		player.teleport_to(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 2.0)))
		var tick := 1.0 / float(Engine.physics_ticks_per_second)
		for _settle in 10:
			await physics_frame
			player._physics_process(tick)
		var captured: Dictionary = {}
		Input.action_press(&"move_forward")
		for _walk_frame in WALK_FRAMES:
			await physics_frame
			var before := player.global_position
			player._physics_process(tick)
			var motion: Dictionary = player.get_step_up_assist_audit().completed_motion
			var event: Dictionary = motion.step_up
			if event.is_empty():
				continue
			captured = motion
			var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
			_check(motion.frame == Engine.get_physics_frames() and event.frame == motion.frame
				and event.player_id == player.get_instance_id()
				and event.capsule_id == capsule.get_instance_id()
				and event.shape_id == capsule.shape.get_instance_id(),
				"real successful lip event retains its actual physics frame and current actor/capsule/shape")
			_check(motion.start == before and event.start == before and event.tick_start == before
				and motion.end == player.global_position and event.landing == motion.end
				and event.tick_end == motion.end and event.up == Vector3.UP
				and event.collision_transform == Transform3D.IDENTITY,
				"successful lip event is finalized with exact actual tick endpoints and committed landing")
			var offset: Vector3 = event.landing - event.start
			_check(offset.y > 0.001 and offset.y <= 0.301
				and offset.slide(Vector3.UP).length() <= event.bounds.probe_reach + event.bounds.min_advance
				and offset.dot(event.intended) > 0.0
				and event.bounds.capsule_radius == (capsule.shape as CapsuleShape3D).radius,
				"successful lip event reports actual positive tangent motion and live capsule-derived bounds")
			var original := motion.duplicate(true)
			event.bounds["max_step_height"] = 99.0
			event["landing"] = Vector3.ONE * 999.0
			motion["start"] = Vector3.ONE * 888.0
			_check(player.get_step_up_assist_audit().completed_motion == original,
				"mutating the audit's nested event and bounds leaves the retained actor proof detached")
			break
		Input.action_release(&"move_forward")
		_check(not captured.is_empty(), "real move_forward obtains a successful event before expiry testing")
		if seated_next:
			var anchor := Node3D.new()
			rig.add_child(anchor)
			anchor.global_transform = player.global_transform
			_check(player.begin_boarding(player.global_transform, anchor, 0.0) and player.is_seated(),
				"expiry fixture enters the real seated early-return path")
		await physics_frame
		player._physics_process(tick)
		var next: Dictionary = player.get_step_up_assist_audit().completed_motion
		_check((next.step_up as Dictionary).is_empty() and next.frame == Engine.get_physics_frames(),
			"the next %s tick expires the prior successful event" % ("seated" if seated_next else "ordinary non-step"))
		rig.queue_free()
		await process_frame


func _walk(player: PlayerController, start: Vector3, frames: int) -> Dictionary:
	player.teleport_to(Transform3D(Basis.IDENTITY, start))
	for _settle in 10:
		await physics_frame
	var initial := player.global_position
	Input.action_press(&"move_forward")
	for _frame in frames:
		await physics_frame
	Input.action_release(&"move_forward")
	await physics_frame
	return {
		"initial": initial,
		"final": player.global_position,
		"travelled": initial.distance_to(player.global_position),
	}


## This is the one frozen raw 3365 -> 3366 Bulwark step, not a search for a
## pose that fails. Establish contact through the real motor before restoring
## the captured pose; no test writes the engine's floor flag.
func _test_bulwark_captured_tangent_contact() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var craft := BulwarkHeavyGunship.new()
	rig.add_child(craft)
	craft.set_physics_process(false)
	var captured_basis := Basis(Vector3(1.0, 0.0, 0.0),
		Vector3(0.0, 0.956117153167725, 0.2929847240448),
		Vector3(0.0, -0.2929847240448, 0.956117153167725))
	craft.global_transform = Transform3D(captured_basis,
		Vector3(52.0, 41.1015090942383, -130.257369995117))
	var cabin := craft.get_in_flight_cabin_report()
	var frame := craft.get_moving_interior_component()
	frame.set_physics_process(false)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	rig.add_child(player)
	player.set_physics_process(false)
	player.set_control_enabled(false)
	player.set_camera_active(false)
	player.global_transform = Transform3D(captured_basis,
		Vector3(51.3810729980469, 41.8537483215332, -128.268630981445))
	var registered := frame.register_occupant(player, {"require_inside_bounds": true})
	var bound := player.set_cabin_containment(craft, cabin.local_bounds, cabin.stand_transform)
	for _settle in 12:
		await physics_frame
		player._apply_gravity(1.0 / 60.0)
		player._move_in_interior_collision_frame(1.0 / 60.0)
	var ready := bool(registered.get("registered", false)) and bound and player.is_on_floor()
	_check(ready, "NOT_REPRODUCED: captured Bulwark fixture first establishes actual prior floor contact")
	if not ready:
		rig.queue_free()
		await process_frame
		return
	player.global_transform = Transform3D(captured_basis,
		Vector3(51.3810729980469, 41.8537483215332, -128.268630981445))
	frame.reset_frame_tracking(true)
	var published: Transform3D = PhysicsServer3D.body_get_state(craft.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM)
	craft.global_position = Vector3(52.0, 41.1379165649414, -130.376174926758)
	frame.step_frame(1.0 / 60.0, Engine.get_physics_frames() + 1)
	player.velocity = Vector3(-0.00425872439518571, -1.28913176059723, 4.20691347122192)
	var up_residue := player.velocity.dot(player.up_direction)
	var collision_transform := frame.get_occupant_collision_transform(player)
	ready = player.is_on_floor() and up_residue > 0.0 and is_zero_approx(up_residue) \
		and not collision_transform.is_equal_approx(Transform3D.IDENTITY) \
		and (collision_transform * craft.global_transform).is_equal_approx(published) \
		and player.global_position.is_equal_approx(Vector3(51.3810729980469, 41.8901557922363, -128.387435913086)) \
		and _bulwark_capsule_floor_contact(player, craft, frame)
	_check(ready, "NOT_REPRODUCED: exact captured carry, positive tangent residue and full-capsule floor contact precede the sole move")
	if not ready:
		rig.queue_free()
		await process_frame
		return
	player._move_in_interior_collision_frame(1.0 / 60.0)
	var retained_floor := player.is_on_floor()
	var physical_contact := _bulwark_capsule_floor_contact(player, craft, frame)
	var containment := player.get_cabin_containment_report()
	ready = physical_contact and containment.contained and containment.recall_count == 0 \
		and is_equal_approx(player.floor_snap_length, 0.35) and is_equal_approx(player.safe_margin, 0.002) \
		and is_equal_approx(player.floor_max_angle, 0.872665)
	_check(ready, "NOT_REPRODUCED: captured result retains actual walkable full-capsule contact, clearance and original collision bounds")
	if not ready:
		rig.queue_free()
		await process_frame
		return
	print("BULWARK_CAPTURED_TANGENT_CONTACT: floor=", retained_floor, " local=", craft.to_local(player.global_position),
		" up_residue=", up_residue, " collision_transform=", collision_transform)
	_check(retained_floor,
		"BULWARK_TANGENT_CONTACT_REGRESSION: the captured supported carried capsule retains real floor contact through its positive near-zero tangent step")
	# Existing Ember input-jump/edge cases and remote-cabin pending-jump and
	# unsupported-residue cases remain; these exercise this local cabin too.
	player.velocity = -player.up_direction * player.jump_velocity
	player._move_in_interior_collision_frame(1.0 / 60.0)
	player.velocity = player.up_direction * player.jump_velocity
	player._move_in_interior_collision_frame(1.0 / 60.0)
	_check(not player.is_on_floor() and not _bulwark_capsule_floor_contact(player, craft, frame),
		"a genuine local-cabin jump remains airborne without a physical floor contact query")
	player.global_position = craft.to_global(Vector3(-0.62,
		BulwarkHeavyGunship.CABIN_FLOOR_Y + player.floor_snap_length + player.safe_margin, 1.0))
	player.velocity = Vector3.ZERO
	player._move_in_interior_collision_frame(1.0 / 60.0)
	player.velocity = Vector3(-0.00425872439518571, -1.28913176059723, 4.20691347122192)
	player._move_in_interior_collision_frame(1.0 / 60.0)
	_check(not player.is_on_floor() and not _bulwark_capsule_floor_contact(player, craft, frame),
		"an already-airborne local capsule cannot acquire floor from the same tangent residue")
	player.global_transform = Transform3D(captured_basis,
		craft.to_global(Vector3(-0.62, 1.33, 1.0)))
	player.velocity = -player.up_direction * player.jump_velocity
	player._move_in_interior_collision_frame(1.0 / 60.0)
	var had_floor := player.is_on_floor()
	craft.collision_layer = PhysicsLayers.NONE
	for child in craft.find_children("*", "CollisionObject3D", true, false):
		(child as CollisionObject3D).collision_layer = PhysicsLayers.NONE
	await physics_frame
	player.velocity = Vector3(-0.00425872439518571, -1.28913176059723, 4.20691347122192)
	player._move_in_interior_collision_frame(1.0 / 60.0)
	_check(had_floor and not player.is_on_floor() and not _bulwark_capsule_floor_contact(player, craft, frame),
		"removing the actual Bulwark collision floor cannot retain a prior local floor flag")
	frame.unregister_occupant(player, false, &"test_teardown")
	rig.queue_free()
	await process_frame


## Query the actual body and complete authored capsule in the published hull
## collision frame. The only contact reach/margin is Player.safe_margin.
func _bulwark_capsule_floor_contact(player: PlayerController, craft: BulwarkHeavyGunship, frame: MovingInteriorFrame) -> bool:
	var to_collision := frame.get_occupant_collision_transform(player)
	var up := (to_collision.basis * player.up_direction).normalized()
	var parameters := PhysicsTestMotionParameters3D.new()
	parameters.from = to_collision * player.global_transform
	parameters.motion = -up * player.safe_margin
	parameters.margin = player.safe_margin
	parameters.recovery_as_collision = true
	parameters.max_collisions = 4
	var result := PhysicsTestMotionResult3D.new()
	PhysicsServer3D.body_test_motion(player.get_rid(), parameters, result)
	var floor_contact := false
	for index in result.get_collision_count():
		if result.get_collider(index) == craft and result.get_collision_normal(index).dot(up) >= cos(player.floor_max_angle):
			floor_contact = true
	var capsule := player.get_node(^"PlayerCollision") as CollisionShape3D
	var shape_query := PhysicsShapeQueryParameters3D.new()
	shape_query.shape = capsule.shape
	shape_query.transform = to_collision * capsule.global_transform
	shape_query.collision_mask = player.collision_mask
	shape_query.exclude = [player.get_rid()]
	shape_query.margin = 0.0
	var no_penetration := player.get_world_3d().direct_space_state.intersect_shape(shape_query).is_empty()
	var foot_gap := craft.to_local(player.global_position).y - BulwarkHeavyGunship.CABIN_FLOOR_Y
	return floor_contact and no_penetration and foot_gap >= 0.0 and foot_gap <= player.safe_margin


## Stage the observed unsupported descending capsule, then resolve contact
## through the production moving-frame collision seam without waiting/retrying.
func _test_remote_cabin_interaction_support() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var deck := CharacterBody3D.new()
	deck.collision_layer = WORLD_LAYER
	deck.collision_mask = 0
	rig.add_child(deck)
	deck.basis = Basis(Vector3.FORWARD, deg_to_rad(22.0))
	# Same broad, thin box geometry that exposed the native snap penetration.
	var slab := _slab(Vector3(96.0, 0.5, 96.0), Vector3(0.0, -0.25, 0.0))
	var shape := slab.get_child(0) as CollisionShape3D
	slab.remove_child(shape)
	deck.add_child(shape)
	shape.position = slab.position
	slab.free()
	var frame := MovingFrame.new()
	deck.add_child(frame)
	frame.configure(deck)
	frame.set_physics_process(false)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.set_remote_drive_enabled(true)
	rig.add_child(player)
	player.set_physics_process(false)
	frame.register_occupant(player, {"require_inside_bounds": false})
	player.set_cabin_containment(deck, AABB(Vector3(-4, -1, -4), Vector3(8, 5, 8)), Transform3D.IDENTITY)
	await physics_frame
	await process_frame
	var original_snap := player.floor_snap_length
	player.global_transform = deck.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.08, 0))
	player.velocity = Vector3.ZERO
	player.move_and_slide()
	_check(not player.is_on_floor(), "the real capsule starts above the deck without a floor flag")
	player.velocity = -frame.get_frame_up_direction() * 0.3
	deck.global_position += Vector3(120, 0, 0)
	frame.step_frame(1.0 / 60.0, int(Engine.get_physics_frames()) + 1)
	_check(not player._get_interior_collision_transform().is_equal_approx(Transform3D.IDENTITY),
		"the carried body resolves against a distinct published hull collision pose")
	var tangent_before := deck.to_local(player.global_position)
	_check(player.refresh_remote_cabin_floor_support(frame) and player.is_on_floor(),
		"one physical support refresh re-seats the descending remote capsule on its carried, rolled deck")
	var supported := deck.to_local(player.global_position)
	_check(absf(supported.x - tangent_before.x) < 0.003 and absf(supported.z - tangent_before.z) < 0.003
		and supported.y >= -0.003 and supported.y < 0.03
		and player.floor_snap_length == original_snap,
		"support refresh preserves deck tangent position, solid floor and authored snap length")
	# Project along the real rolled deck. Vector3's float tangent projection
	# leaves a positive dot-product residue here, without inventing a floor flag.
	var frame_up := frame.get_frame_up_direction()
	var tangent_velocity := Vector3.DOWN.slide(frame_up)
	player.velocity = tangent_velocity
	player._move_in_interior_collision_frame(1.0 / 60.0)
	_check(player.is_on_floor(), "the real rolled-deck slide retains physical capsule support")
	player.velocity = tangent_velocity
	var up_residue := player.velocity.dot(frame_up)
	var residue_pose := player.global_transform
	_check(up_residue > 0.0 and is_zero_approx(up_residue)
		and player.refresh_remote_cabin_floor_support(frame)
		and player.global_transform.is_equal_approx(residue_pose),
		"a supported rolled-deck tangent's positive float residue permits the ordinary seat support check without moving")
	player.velocity = frame_up * 0.001
	_check(not player.refresh_remote_cabin_floor_support(frame)
		and player.global_transform.is_equal_approx(residue_pose),
		"real upward speed of 0.001 m/s remains refused even with an existing floor flag")
	player.velocity = tangent_velocity
	player.apply_remote_intent(Vector2.ZERO, 0.0, false, true)
	_check(not player.refresh_remote_cabin_floor_support(frame),
		"a supported capsule with a pending jump is refused before the float-residue exception")
	player.clear_remote_intent()
	# Clear support through actual collision movement outside snap reach, then
	# stage the same tangent just above the deck, where a blanket epsilon rule
	# would incorrectly snap it into contact. The exception needs support first.
	player.global_position = deck.to_global(Vector3(0, 1, 0))
	player.velocity = Vector3.ZERO
	player._move_in_interior_collision_frame(1.0 / 60.0)
	player.global_position = deck.to_global(Vector3(0, 0.08, 0))
	player.velocity = tangent_velocity
	var unsupported_pose := player.global_transform
	_check(not player.is_on_floor() and player.velocity.dot(frame_up) > 0.0
		and is_zero_approx(player.velocity.dot(frame_up))
		and not player.refresh_remote_cabin_floor_support(frame)
		and player.global_transform.is_equal_approx(unsupported_pose),
		"an unsupported capsule with the same positive near-zero residue cannot use the grounded exception")
	for case in ["unsupported", "upward", "jump"]:
		player.global_position = deck.to_global(Vector3(0, 1.0 if case == "unsupported" else 0.08, 0))
		player.velocity = Vector3.ZERO
		player._move_in_interior_collision_frame(1.0 / 60.0)
		player.apply_remote_intent(Vector2.ZERO, 0.0, false, case == "jump")
		player.velocity = frame.get_frame_up_direction() * (1.0 if case == "upward" else -0.3)
		var before := player.global_position
		_check(not player.refresh_remote_cabin_floor_support(frame) and not player.is_on_floor()
			and before.is_equal_approx(player.global_position),
			"%s capsule is refused immediately without snapping or storing a future claim" % case)
		player.clear_remote_intent()
	var wrong_frame := MovingFrame.new()
	rig.add_child(wrong_frame)
	wrong_frame.configure(deck)
	_check(not player.refresh_remote_cabin_floor_support(wrong_frame),
		"a frame that does not own the remote capsule cannot refresh its support")
	frame.unregister_occupant(player, false, &"test_teardown")
	_check(not player.refresh_remote_cabin_floor_support(frame),
		"lost moving-frame registration refuses support refresh")
	rig.queue_free()
	await process_frame


## Use the existing recorded thin-pad snap and headroom fixture, including
## its actual engine floor flag, to exercise a rejected explicit query twice.
func _test_rejected_remote_snap_stays_rejected() -> void:
	var rig := Node3D.new()
	root.add_child(rig)
	var pad := _slab(Vector3(96.0, 0.5, 96.0), Vector3(0.0, -60.21875, -297.4707))
	rig.add_child(pad)
	var frame := MovingFrame.new()
	pad.add_child(frame)
	frame.configure(pad)
	frame.set_physics_process(false)
	var player := PLAYER_SCENE.instantiate() as PlayerController
	player.set_remote_drive_enabled(true)
	rig.add_child(player)
	player.set_physics_process(false)
	frame.register_occupant(player, {"require_inside_bounds": false})
	player.set_cabin_containment(pad,
		AABB(Vector3(-48, 0, -48), Vector3(96, 5, 96)), Transform3D.IDENTITY)
	await physics_frame
	await process_frame
	var before_snap := Transform3D(Basis(Vector3.UP, -PI / 2.0),
		Vector3(44.63671875, -59.9664421081543, -297.704040527))
	player.global_transform = before_snap
	player.apply_floor_snap()
	var snapped := player.global_transform
	if before_snap.origin.y - snapped.origin.y <= 0.1:
		_check(snapped.origin.y >= -59.96875 - player.safe_margin,
			"native thin-pad snap already stays outside the floor")
	else:
		var ceiling := _slab(Vector3(4.0, 0.2, 4.0),
			snapped.origin + Vector3(0.0, 1.94 + 0.02 + 0.1, 0.0))
		rig.add_child(ceiling)
		await physics_frame
		await process_frame
		# A real unsupported slide clears the prior native snap's cached flag.
		player.global_transform = before_snap
		player.global_position += Vector3.UP * 3.0
		player.velocity = Vector3.ZERO
		player._move_in_interior_collision_frame(1.0 / 60.0)
		player.global_transform = before_snap
		_check(not player.is_on_floor(), "blocked explicit snap starts with a real unsupported slide")
		_check(not player.refresh_remote_cabin_floor_support(frame)
			and player.is_on_floor() and player.global_transform.is_equal_approx(before_snap),
			"unsafe thin-pad snap is rejected despite the engine's cached floor flag and restores its pose")
		_check(not player.refresh_remote_cabin_floor_support(frame)
			and player.global_transform.is_equal_approx(before_snap),
			"a second query in the same physics step cannot trust the rejected cached floor flag")
		await physics_frame
		_check(not player.refresh_remote_cabin_floor_support(frame),
			"an engine frame without capsule movement cannot clear the rejected contact")
		ceiling.queue_free()
		await physics_frame
		await process_frame
		player.global_position = before_snap.origin + Vector3.UP
		player.velocity = Vector3.ZERO
		player._move_in_interior_collision_frame(1.0 / 60.0)
		player.global_transform = before_snap
		_check(player.refresh_remote_cabin_floor_support(frame),
			"actual collision movement permits a fresh safe support query after the obstruction clears")
	frame.unregister_occupant(player, false, &"test_teardown")
	rig.queue_free()
	await process_frame


func _slab(size: Vector3, slab_position: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = WORLD_LAYER
	body.collision_mask = 0
	body.position = slab_position
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	body.add_child(collision)
	return body


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	for action in [&"move_forward", &"move_back", &"move_left", &"move_right", &"sprint_boost", &"jump"]:
		Input.action_release(action)
	if _failures.is_empty():
		print("PLAYER_STEP_UP_ASSIST_TEST_OK")
		quit(0)
	else:
		print("PLAYER_STEP_UP_ASSIST_TEST_FAILED: ", "; ".join(_failures))
		quit(1)
