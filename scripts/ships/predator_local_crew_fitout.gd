extends "res://scripts/ships/predator_detention_transport.gd"

## Card 6: two docked local fittings. The open passage has no cell door/lock.
const LOCAL_SEAT_IDS := [&"guard_station", &"detainee_station"]
const LOCAL_FRAME_ID := &"predator_docked_local_chairs"
var _local_frame: MovingInteriorFrame
var _local_anchors: Array[Marker3D] = []
var _local_authority: CrewSeatRoleAuthority
var _local_generation := 1
var _volunteer_intent: Dictionary = {}
var _consent: Dictionary = {}


func _build_ship() -> void:
	if _built:
		return
	super._build_ship()
	_local_frame = MovingInteriorFrame.new()
	_local_frame.name = "MovingInteriorFrame"
	_local_frame.auto_register_from_volume = false
	add_child(_local_frame)
	_local_frame.configure(self, CABIN_VOID)
	for index in 2:
		var anchor := Marker3D.new()
		anchor.name = LOCAL_SEAT_IDS[index]
		anchor.position = Vector3(2.3 if index == 0 else -1.8, 1.45, 0)
		anchor.rotation.y = PI * 0.5 if index == 0 else -PI * 0.5
		anchor.set_meta("station_id", LOCAL_SEAT_IDS[index])
		add_child(anchor)
		_local_anchors.append(anchor)
		var label := "Guard" if index == 0 else "Detainee"
		_local_chair_box(label+"Seat", Vector3(0.8,0.4,0.8), Vector3(anchor.position.x,1.25,0))
		_local_chair_box(label+"Back", Vector3(0.18,1.1,0.8), Vector3(2.79 if index == 0 else -2.29,1.95,0))


func _local_chair_box(label: String, size: Vector3, point: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.name = label+"Collision"
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = point
	add_child(collision)
	var visual := MeshInstance3D.new()
	visual.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.position = point
	visual.material_override = _finish(Color("24333b"),0.85)
	add_child(visual)


## Carve only the approved opening; reusable shell and exterior stay unchanged.
func _rect(label: String, left: float, right: float, front: float, rear: float, bottom: float, top: float, material: Material) -> MeshInstance3D:
	match label:
		"SecureLowerWall":
			super._rect("SecureLowerAft",left,right,2.4,3.8,1,2.5,material)
			return super._rect("SecureLowerForward",left,right,-1,1,1,2.5,material)
		"SecureUpperWall":
			super._rect("SecureForwardBand",left,right,-1,1,3.1,3.4,material)
			super._rect("SecureAftBand",left,right,2.4,3.8,3.1,3.4,material)
			return super._rect(label,left,right,-1,3.8,3.4,4.6,material)
		"SecureAftPier":
			return super._rect(label,left,right,2.4,3.8,bottom,top,material)
		"SecureObservationWindow":
			return super._rect(label,left,right,0.3,1,bottom,top,material)
	return super._rect(label,left,right,front,rear,bottom,top,material)


func local_chairs_are_supported() -> bool:
	if not is_inside_tree() or is_queued_for_deletion() or _destroyed or not _landed \
			or _landing_active or _piloted or _engine_state != ENGINE_OFFLINE \
			or velocity.length() > 0.01 or not is_instance_valid(_local_frame):
		return false
	for node in get_tree().get_nodes_in_group(ShipBerth.GROUP):
		var berth := node as ShipBerth
		if berth != null and berth.get_berth_id() == &"predator_home_berth" \
				and berth.get_occupant() == self and berth.get_reservation_owner() == self \
				and global_transform.is_equal_approx(berth.get_dock_transform()):
			return true
	return false


func get_in_flight_cabin_report() -> Dictionary:
	return {"supported": local_chairs_are_supported(), "status": &"docked_local_chairs_only",
		"frame": _local_frame, "stand_transform": get_boarding_entry_transform(), "local_bounds": CABIN_VOID}


func supports_in_flight_cabin_access() -> bool:
	return false


func get_cabin_containment_coordinator() -> MovingInteriorFrame:
	return _local_frame


func get_crew_seat_role_contract(anchor: Marker3D) -> Dictionary:
	var index := _local_anchors.find(anchor)
	if _destroyed or index < 0 or not is_instance_valid(anchor) or anchor.name != LOCAL_SEAT_IDS[index]:
		return {}
	var pose := global_transform * Transform3D(anchor.basis, Vector3(1,1,0) if index == 0 else Vector3(-1.6,1,1.8))
	return {"role": &"passenger", "vessel_id": get_ship_id(), "seat_id": LOCAL_SEAT_IDS[index],
		"seat": anchor, "entry_transform": pose, "exit_transform": pose, "frame": _local_frame,
		"seat_type": &"physical", "role_label": "GUARD" if index == 0 else "DETAINEE"}


func _install_solo_crew_seat() -> void:
	for anchor in _local_anchors:
		if anchor.get_node_or_null("SoloPassengerSeatInteraction") == null:
			ShipCrewSeat.install(anchor,self)


func _local_seat_records() -> Array[Dictionary]:
	return [{"seat_id": &"pilot_station", "role": &"pilot", "anchor_id": &"pilot_station"},
		{"seat_id": &"guard_station", "role": &"passenger", "anchor_id": &"guard_station"},
		{"seat_id": &"detainee_station", "role": &"passenger", "anchor_id": &"detainee_station"}]


func register_crew_seat_roster(authority: CrewSeatRoleAuthority) -> Dictionary:
	if not local_chairs_are_supported() or authority == null:
		return {"accepted": false}
	for record in _local_seat_records():
		var result := authority.register_seat(record.seat_id,get_ship_id(),record.role,LOCAL_FRAME_ID,_local_generation,record.anchor_id)
		if not bool(result.get("accepted",false)):
			return result
	return authority.seal_roster([&"pilot",&"passenger"])


func attach_crew_role_authority(authority: CrewSeatRoleAuthority) -> Dictionary:
	if not local_chairs_are_supported() or authority == null or (_local_authority != null and _local_authority != authority):
		return {"accepted": false}
	var snapshot := authority.get_snapshot()
	var seats: Array = snapshot.get("seats",[])
	if not bool(snapshot.get("roster_sealed",false)) or seats.size() != 3:
		return {"accepted": false}
	for expected in _local_seat_records():
		var matched := false
		for record: Dictionary in seats:
			if record.get("seat_id") == expected.seat_id and record.get("role") == expected.role \
					and record.get("anchor_id") == expected.anchor_id and record.get("vessel_id") == get_ship_id() \
					and record.get("frame_id") == LOCAL_FRAME_ID and int(record.get("seat_generation",0)) == _local_generation:
				matched = true
		if not matched:
			return {"accepted": false}
	_local_authority = authority
	return {"accepted": true}


func detach_crew_role_authority(authority: CrewSeatRoleAuthority) -> bool:
	if authority == null or authority != _local_authority or not (authority.get_snapshot().get("assignments",[]) as Array).is_empty():
		return false
	_volunteer_intent.clear()
	_consent.clear()
	_local_authority = null
	return true


func get_crew_role_authority() -> CrewSeatRoleAuthority:
	return _local_authority


## Called only by typed ordinary Interact, before the ledger is even created.
func prepare_local_volunteer_intent(body: PlayerController, seat: ShipCrewSeat) -> bool:
	if not local_chairs_are_supported() or not is_instance_valid(body) or body.is_seated() \
			or not body.is_control_enabled() or not body.is_on_floor() or not Input.is_action_just_pressed(&"interact") \
			or not is_instance_valid(seat) or seat.get_ship() != self or seat.get_seat_id() not in LOCAL_SEAT_IDS \
			or seat.get_role_contract().is_empty() or body.get_interaction_origin().distance_to(seat.global_position) > 3.0:
		return false
	var flow := get_parent()
	if flow.get("player") != body or flow.get("station_interaction_candidate") != seat \
			or flow.get("_predator_local_interact_target") != seat:
		return false
	_volunteer_intent = {"body": body, "seat": seat, "generation": _local_generation,
		"tick": Engine.get_physics_frames()}
	return true


func local_volunteer_intent_matches(body: Node3D, seat: ShipCrewSeat) -> bool:
	return local_chairs_are_supported() and get_parent().get("player") == body \
		and get_parent().get("_predator_local_interact_target") == seat \
		and get_parent().get("station_interaction_candidate") == seat and _volunteer_intent.get("body") == body \
		and _volunteer_intent.get("seat") == seat and int(_volunteer_intent.get("generation",0)) == _local_generation \
		and int(_volunteer_intent.get("tick",-1)) == Engine.get_physics_frames()


func clear_local_volunteer_intent() -> void:
	_volunteer_intent.clear()


func attach_solo_crew_role_occupant(avatar_id: StringName, seat: ShipCrewSeat, occupant: Node3D) -> Dictionary:
	if not local_chairs_are_supported() or _reset_for_reuse_mutation_blocked() or _local_authority == null \
			or not occupant is PlayerController or not is_instance_valid(seat) or seat.get_ship() != self:
		return {"accepted": false}
	var assignment := _local_authority.get_assignment(1,avatar_id)
	var contract := seat.get_role_contract()
	if contract.is_empty() or assignment.get("vessel_id") != get_ship_id() \
			or assignment.get("seat_id") != contract.get("seat_id") or assignment.get("role") != &"passenger" \
			or assignment.get("frame_id") != LOCAL_FRAME_ID or assignment.get("anchor_id") != contract.get("seat_id") \
			or int(assignment.get("seat_generation",0)) != _local_generation \
			or not local_volunteer_intent_matches(occupant,seat):
		return {"accepted": false}
	var result := super.attach_solo_crew_role_occupant(avatar_id,seat,occupant)
	if bool(result.get("accepted",false)) and seat.get_seat_id() == &"detainee_station":
		_consent = {"body": occupant, "seat": seat, "avatar_id": avatar_id, "generation": _local_generation}
	if bool(result.get("accepted",false)):
		_volunteer_intent.clear()
	return result


func local_consent_is_ready() -> bool:
	var body := _consent.get("body") as PlayerController
	var seat := _consent.get("seat") as ShipCrewSeat
	if not local_chairs_are_supported() or _local_authority == null or not is_instance_valid(body) \
			or not is_instance_valid(seat) or not body.is_seated_at(seat.get_seat_anchor()) \
			or not _local_frame.is_occupant_registered(body):
		return false
	var assignment := _local_authority.get_assignment(1,_consent.get("avatar_id",&""))
	var tag := body.get_meta(SOLO_CREW_ROLE_OCCUPANT_META,{}) as Dictionary
	return assignment.get("seat_id") == &"detainee_station" and assignment.get("role") == &"passenger" \
		and int(assignment.get("seat_generation",0)) == int(_consent.get("generation",-1)) \
		and tag.get("craft") == self and tag.get("authority") == _local_authority \
		and tag.get("seat_id") == &"detainee_station" and tag.get("frame") == _local_frame \
		and int(tag.get("seat_generation",0)) == int(_consent.get("generation",-1))


func withdraw_local_consent(body: Node3D) -> void:
	if _consent.get("body") == body:
		_consent.clear()
	if _volunteer_intent.get("body") == body:
		_volunteer_intent.clear()


func release_solo_crew_role_occupant(avatar_id: StringName, seat_id: StringName, occupant: Node3D, sequence: int, generation: int, owner: CrewSeatRoleAuthority) -> Dictionary:
	var result := super.release_solo_crew_role_occupant(avatar_id,seat_id,occupant,sequence,generation,owner)
	if bool(result.get("accepted",false)):
		withdraw_local_consent(occupant)
	return result


func request_engine_start() -> void:
	if _local_authority != null and not (_local_authority.get_snapshot().get("assignments",[]) as Array).is_empty():
		return
	super.request_engine_start()


## Withdrawal precedes this query. A blocked stand retains the exact chair claim.
func has_clear_local_chair_stand(body: PlayerController, seat: ShipCrewSeat) -> bool:
	if not local_chairs_are_supported() or not is_instance_valid(body) or not is_instance_valid(seat) \
			or seat.get_ship() != self or not body.is_seated_at(seat.get_seat_anchor()):
		return false
	var collision := body.get_node_or_null("PlayerCollision") as CollisionShape3D
	if collision == null or not collision.shape is CapsuleShape3D:
		return false
	var capsule := collision.shape.duplicate() as CapsuleShape3D
	capsule.radius -= 0.005
	capsule.height -= 0.01
	var pose := seat.get_exit_transform()
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.transform = pose * collision.transform
	query.margin = 0
	query.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.SHIP
	query.exclude = [body.get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(query,16).is_empty():
		return false
	var up := global_basis.y.normalized()
	var support := PhysicsRayQueryParameters3D.create(pose.origin+up*0.06,pose.origin-up*0.06,
		PhysicsLayers.WORLD | PhysicsLayers.SHIP,[body.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(support)
	return hit.get("collider") == self and (hit.get("normal",Vector3.ZERO) as Vector3).dot(up)>0.99
