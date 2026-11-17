extends SceneTree

## Production-world round trip: unposed Main Player, once-staged standalone
## Vortex and an initially empty own berth. No Main craft registration occurs.
const MAIN := preload("res://scenes/main.tscn")
const VORTEX := preload("res://scenes/ships/vortex_troop_transport.tscn")
const DEFINITION := preload("res://assets/ships/vortex_provisional.tres")
const WRONG := preload("res://assets/ships/torrent_provisional.tres")
const DOCK := Transform3D(Basis.IDENTITY,Vector3(180,0.38,-30))
const OLD_TRANSFORMS := {
	&"utopia_home_berth": Transform3D(Basis.IDENTITY,Vector3(144,0.38,-30)),
	&"katana_home_berth": Transform3D(Basis.IDENTITY,Vector3(72,-0.02,-30)),
	&"bulwark_fleet_dock_berth": Transform3D(Basis.IDENTITY, Vector3(52.0, 7.68, 53.05)),
	&"dock_04_cargo": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(7.0, 5.81, 84.7)),
	&"dock_05_bomber": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0, 5.535, 34.3)),
	&"dock_06_interceptor": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(64.0, 5.26, 85.3)),
	&"central_berth": Transform3D(Basis.IDENTITY, Vector3(0.0, 1.15, -10.0)),
	&"arrow_recon_berth": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-43.0, 1.15, 15.5)),
	&"jovian_freight_berth": Transform3D(Basis(Vector3.UP, PI), Vector3(-53.0, 1.63, 57.3)),
	&"zenith_fleet_dock_berth": Transform3D(Basis.IDENTITY, Vector3(22.0, 5.28, 53.3)),
	&"halyard_fleet_dock_berth": Transform3D(Basis.IDENTITY, Vector3(37.0, 5.28, 53.3)),
	&"titan_home_berth": Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(154, 0.38, 38)),
	&"predator_home_berth": Transform3D(Basis.IDENTITY, Vector3(39, -0.02, -30)),
	&"paradox_home_berth": Transform3D(Basis(Vector3.UP,-PI*0.5),Vector3(154,0.38,90)),
	&"dynamic_home_berth": Transform3D(Basis.IDENTITY,Vector3(108,-0.02,-30)),
}
# Preserve the complete accepted Utopia station prefix, then follow the new
# supported portal/dogleg to the actual starboard stern control.
const ROUTE := [
	Vector3(8,0,11),Vector3(8,0,13.5),Vector3(35,0,13.5),
	Vector3(35,0,15.5),Vector3(43,0,15.5),Vector3(43,0,24.8),
	Vector3(48.1,0,24.8),Vector3(48.1,0,28),Vector3(68.5,0,28),
	Vector3(68.5,0,38),Vector3(83,0,38),Vector3(93.3,0,38),
	Vector3(116.5,0,38),Vector3(116.5,0,46),Vector3(124.5,0,46),
	Vector3(129.65,0,41.55),Vector3(130.5,0.38,38),Vector3(135,0.38,38),
	Vector3(135,0.38,-10),Vector3(180,0.38,-10),
	Vector3(180,0.38,-16.8),Vector3(181.75,0.38,-17.95),
]
var _failed := false
var _checks := 0
var _game: GameFlow
var _player: PlayerController
var _ship: HeroShip
var _hatch: ShipCabinHatch
var _frame: MovingInteriorFrame
var _observer: CompletedPlayerTick
var _active := false
var _samples := 0
var _last_frame := -1
var _last_point := Vector3.INF
var _body_layer := 0
var _body_mask := 0
var _gravity := 0.0
var _capsule_size := Vector2.ZERO
var _capsule_pose := Transform3D.IDENTITY
var _player_id := 0

class CompletedPlayerTick:
	extends Node
	signal completed_tick
	var observe: Callable
	func _physics_process(_delta: float) -> void:
		if observe.is_valid(): observe.call()
		completed_tick.emit()

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var watchdog := create_timer(180.0)
	watchdog.timeout.connect(func(): _check(false,"complete fixture exceeds frozen180s cap"))
	_game = MAIN.instantiate() as GameFlow
	root.add_child(_game)
	await _frames(3)
	_game.start_shift()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var world := _game.get_node("ShipyardWorld") as ShipyardWorld
	_player = _game.get_node("Player") as PlayerController
	_player.set_camera_active(false)
	await _frames(10)
	var spawn := _player.global_position
	if not _check(spawn.distance_to(world.get_player_spawn().origin) < 0.25 and _player.is_on_floor(),"same actual Main Player starts at normal supported spawn without any pose write"): return
	var module := world.get_node("VortexTroopTransportBerth") as VortexTroopTransportBerth
	var berth := world.get_berth_node(&"vortex_home_berth")
	if not _check(module != null and berth != null and berth == module.get_node("ShipBerth") and module.get_validation_errors().is_empty(),"world discovers valid signed own Vortex module and physical berth"): return
	var matching := 0
	for candidate in get_nodes_in_group(ShipBerth.GROUP):
		if candidate.get_berth_id() == &"vortex_home_berth": matching += 1
	if not _check(matching == 1 and world.get_berth_ids().size() == 16 and _game.get_flyable_ships().size() == 15 and _game.get_node_or_null("VortexTroopTransport") == null and berth.get_occupant() == null and berth.get_reservation_owner() == null,"sixteen physical berths, unchanged fifteen Main craft and initially empty unique Vortex home"): return
	if not _check(berth.get_dock_transform().is_equal_approx(DOCK) and berth.dock_transform == Transform3D.IDENTITY and berth.compatibility_tags == PackedStringArray(["vortex_transport"]) and berth.landing_volume_center == Vector3(0,2.5,1) and berth.landing_half_extents == Vector3(6,4,13) and berth.assist_capture_center == Vector3(0,8,-24) and berth.assist_capture_half_extents == Vector3(20,14,36) and berth.assist_capture_maximum_speed == 28 and berth.assist_maximum_tilt_degrees == 70 and berth.departure_lift_height == 4 and DEFINITION.landing_maximum_speed == 10,"exact frozen root, offset strict-fit, broad capture and departure contract"): return
	var marker := berth.get_node("LandingVolumeCenter") as Marker3D
	if not _check(marker.position == Vector3(0,2.5,1) and marker.global_transform.is_equal_approx(berth.get_landing_volume_transform()) and berth.get_assist_capture_transform().origin.is_equal_approx(DOCK*Vector3(0,8,-24)) and berth.get_departure_lift_for(DOCK.origin).height == 4,"tight marker composes offset while capture and departure remain root based"): return
	var registry := world.get_station_route_registry_report()
	var graph := world.get_station_navigation_graph_report()
	var edge: Dictionary = graph.get("edges",{}).get(&"hub-vortex-troop-transport-berth",{})
	if not _check(registry.valid and registry.modules.size() == 14 and registry.route_marker_count == 72 and registry.slots.size() == 14 and registry.hub_endpoints.size() == 14 and graph.valid and is_equal_approx(float(edge.get("length",-1)),1.5) and edge.get("hub_node_id") == &"station-hub:hub-vortex-troop-transport-berth" and edge.get("module_node_id") == &"vortex-troop-transport-berth:approach","actual supported1.5m new edge joins complete14-module/72-marker station registry"): return
	if not _check(world.get_ship_berth_feedback_audit_report().valid,"all six existing berth feedback owners remain valid"): return
	var saved_berths := {}
	var saved_craft := {}
	for id: StringName in OLD_TRANSFORMS:
		var old := world.get_berth_node(id)
		var center := Vector3.ZERO
		if id == &"predator_home_berth": center = Vector3(0,2.5,1.5)
		if id == &"paradox_home_berth": center = Vector3(0,3,2)
		if not _check(old != null and old.get_dock_transform().is_equal_approx(OLD_TRANSFORMS[id]) and old.landing_volume_center == center,"old exact pose and strict center retained: "+str(id)): return
		var owner := old.get_reservation_owner()
		saved_berths[id] = {"owner":owner,"occupant":old.get_occupant(),"token":old.get_reservation_token(owner),"ship_id":old.get_reserved_ship_id(),"audit":old.audit(),"center":center}
	for craft: HeroShip in _game.get_flyable_ships(): saved_craft[craft] = craft.global_transform
	if not _check(saved_berths.size() == 15 and saved_craft.size() == 15,"all fifteen prior berth states and actual Main craft retained before probes"): return
	_ship = VORTEX.instantiate() as HeroShip
	_ship.transform = DOCK
	root.add_child(_ship)
	await _frames(3)
	_hatch = _ship.get_node("VortexOriginalShell/CabinHatchInteraction") as ShipCabinHatch
	_frame = _ship.call("get_interior_frame") as MovingInteriorFrame
	if not _check(_ship.home_berth_id == &"" and not _game.get_flyable_ships().has(_ship) and _ship.global_transform.is_equal_approx(DOCK) and berth.dock_transform == Transform3D.IDENTITY and berth.get_landing_volume_transform().is_equal_approx(_ship.global_transform*Transform3D(Basis.IDENTITY,berth.landing_volume_center)),"once-staged standalone candidate keeps unchanged Main roster and exact root/strict-volume dock composition"): return
	if not _test_module_geometry(module,world) or not _test_leases(berth) or not _test_fit(berth,false) or not _test_clearance(module,false): return
	var empty_before := berth.audit()
	var collision := _player.get_node("PlayerCollision") as CollisionShape3D
	var capsule := collision.shape as CapsuleShape3D
	_player_id = _player.get_instance_id()
	_body_layer = _player.collision_layer
	_body_mask = _player.collision_mask
	_gravity = _player.gravity_multiplier
	_capsule_size = Vector2(capsule.radius,capsule.height)
	_capsule_pose = collision.transform
	_observer = CompletedPlayerTick.new()
	_observer.process_physics_priority = _player.process_physics_priority + 1
	_observer.observe = _observe_completed_tick
	root.add_child(_observer)
	_active = true
	print("VORTEX_BERTH_FROZEN_ROUTE: ",ROUTE)
	for index in ROUTE.size():
		if not await _walk_to(ROUTE[index],index): return
	if not _check(_player.get_nearby_interactables().has(_hatch) and _hatch.is_available() and _player.get_interaction_origin().distance_to(_hatch.global_position) < ShipCabinHatch.MAX_REACH and _ship.to_local(_player.global_position).x-capsule.radius > 1.2,"ordinary route reaches discovered side control with full capsule outside moving ramp"): return
	if not await _walk_to(DOCK*Vector3(0,0,12.05),30): return
	Input.action_press(&"move_forward")
	for tick in 90:
		await _observer.completed_tick
		if _failed: return
	_release_inputs()
	if not _check(_ship.to_local(_player.global_position).z > 8 and not _frame.is_occupant_registered(_player) and not _ship.is_canopy_open(),"actual closed assembly physically refuses ordinary walking crossing"): return
	if not await _walk_to(DOCK*Vector3(0,0,12.05),31) or not await _walk_to(ROUTE[-1],32): return
	if not await _interact_access(true,berth): return
	if not _test_fit(berth,true) or not _test_clearance(module,true): return
	if not await _walk_to(DOCK*Vector3(0,0,12.05),33): return
	if not await _walk_to(DOCK*Vector3(0,1,6.5),34): return
	if not _check(_frame.is_occupant_registered(_player) and _frame.get_occupant_count() == 1,"same walking body admitted by real bounded cabin after ramp/vestibule"): return
	if not await _walk_to(DOCK*Vector3(0,1,-5),35): return
	if not _check(_frame.is_occupant_registered(_player) and not _player.is_seated() and _ship.to_local(_player.global_position).distance_to(Vector3(0,1,-5)) < 0.08,"same body walks full centre aisle to actual helm approach without claiming seat"): return
	if not await _walk_to(DOCK*Vector3(0,1,6.5),36) or not await _walk_to(DOCK*Vector3(0,0,12.05),37): return
	if not _check(not _frame.is_occupant_registered(_player) and _frame.get_occupant_count() == 0,"complete physical reverse through vestibule/ramp retires cabin membership"): return
	if not await _walk_to(ROUTE[-1],38) or not await _interact_access(false,berth): return
	if not _test_fit(berth,false): return
	for index in range(ROUTE.size()-2,-1,-1):
		if not await _walk_to(ROUTE[index],100+index): return
	if not await _walk_to(spawn,199): return
	_active = false
	if not _check(_samples > 1000 and _player.global_position.distance_to(spawn) < 0.08,"complete unposed Main roundtrip observes every completed actual Player tick"): return
	for id: StringName in OLD_TRANSFORMS:
		var old := world.get_berth_node(id)
		var saved: Dictionary = saved_berths[id]
		if not _check(old.get_dock_transform().is_equal_approx(OLD_TRANSFORMS[id]) and old.landing_volume_center == saved.center and old.get_reservation_owner() == saved.owner and old.get_occupant() == saved.occupant and old.get_reservation_token(saved.owner) == saved.token and old.get_reserved_ship_id() == saved.ship_id and old.audit() == saved.audit,"old complete berth state preserved: "+str(id)): return
	for craft: HeroShip in saved_craft:
		if not _check(craft.global_transform.is_equal_approx(saved_craft[craft]),"all fifteen Main craft poses preserved: "+str(craft.name)): return
	if not _check(berth.audit() == empty_before and _ship.global_transform.is_equal_approx(DOCK) and _ship.velocity.length() < 0.001 and _game.get_flyable_ships().size() == 15,"candidate and real empty berth remain exact after complete route"): return
	_release_inputs()
	_observer.queue_free()
	_ship.queue_free()
	_game.queue_free()
	await _frames(3)
	print("VORTEX_TROOP_TRANSPORT_BERTH_TEST_PASS: checks=",_checks," walking_ticks=",_samples)
	quit(0)

func _test_module_geometry(module: VortexTroopTransportBerth, world: ShipyardWorld) -> bool:
	var floor := module.get_node("BerthDeck") as StaticBody3D
	var collision := floor.get_node("CollisionShape3D") as CollisionShape3D
	var mesh := floor.get_node("Mesh") as MeshInstance3D
	if not _check((collision.shape as BoxShape3D).size == Vector3(14,0.4,28) and (mesh.mesh as BoxMesh).size == Vector3(14,0.4,28) and floor.global_position.is_equal_approx(Vector3(180,0.18,-30)) and mesh.transform == collision.transform,"matching14x28 deck supports actual ramp and exact2m stern apron"): return false
	var performance := module.get_performance_contract()
	if not _check(performance.within_budget and performance.static_bodies == 12 and performance.collision_shapes == 14 and performance.mesh_instances == 111 and performance.labels == 1 and performance.lights == 0 and performance.process_loops == 0 and performance.physics_process_loops == 0,"exact frozen12body/14shape/111mesh/1label static module budget"): return false
	for name in ["BerthDeck","SpurLink","SpurSouth"]:
		var body := module.get_node(name) as StaticBody3D
		var shape := body.get_node("CollisionShape3D") as CollisionShape3D
		var visual := body.get_node("Mesh") as MeshInstance3D
		if not _check(shape.transform == visual.transform and (shape.shape as BoxShape3D).size == (visual.mesh as BoxMesh).size,"every new supported slab matches its visible deck: "+name): return false
	var sign := module.get_node("SafetyEdge06/VortexBerthSign") as Label3D
	if not _check(sign != null and "VORTEX" in sign.text and "STERN ACCESS" in sign.text and sign.billboard == BaseMaterial3D.BILLBOARD_DISABLED,"one fixed physical rail-mounted Vortex sign marks stern access"): return false
	for name in ["SignPost","SignBacking"]:
		var solid := sign.get_parent().get_node(name+"Collision") as CollisionShape3D
		var visual := sign.get_parent().get_node(name) as MeshInstance3D
		if not _check(solid.transform == visual.transform and (solid.shape as BoxShape3D).size == (visual.mesh as BoxMesh).size,"sign support visible and physical geometry agree: "+name): return false
	var utopia := world.get_node("UtopiaDropshipBerth") as UtopiaDropshipBerth
	if not _check(utopia.vortex_spur_open and utopia.get_node_or_null("SafetyEdge06North") != null and utopia.get_validation_errors().is_empty(),"production opens only supported Utopia east-spine portal"): return false
	var standalone := load("res://scenes/world/modules/utopia_dropship_berth.tscn").instantiate() as UtopiaDropshipBerth
	root.add_child(standalone)
	var default_closed: bool = not standalone.vortex_spur_open and standalone.get_node_or_null("SafetyEdge06North") == null and standalone.get_performance_contract().within_budget and standalone.get_performance_contract().static_bodies == 10
	standalone.free()
	if not _check(default_closed,"default standalone Utopia retains original closed guard and component budget"): return false
	for index in range(17,ROUTE.size()-2):
		var first: Vector3 = ROUTE[index]
		var last: Vector3 = ROUTE[index+1]
		var direction := (last-first).slide(Vector3.UP)
		var pose := Transform3D(Basis.looking_at(direction.normalized(),Vector3.UP),(first+last)*0.5+Vector3.UP*1.151)
		var clear := BoxShape3D.new()
		clear.size = Vector3(2.4,2.3,direction.length())
		if not _query_clear(clear,pose,Vector3.ZERO,[_player.get_rid()],0,"full2.4m new-route standing clearance leg="+str(index)): return false
	module.set_module_enabled(false)
	var disabled := module.get_collision_contract()
	module.set_module_enabled(true)
	return _check(disabled.all_layers_match_lifecycle and disabled.active_body_count == 0 and module.get_lifecycle_contract().visible_matches_enabled and module.get_lifecycle_contract().collision_matches_enabled and module.get_validation_errors().is_empty(),"real module disable/re-enable restores exact collision lifecycle")

func _test_fit(berth: ShipBerth, deployed: bool) -> bool:
	var bounds: AABB = _ship.get_landing_collision_report().local_bounds
	if not _check(_ship.is_canopy_open() == deployed and berth.contains_oriented_bounds(DOCK,bounds) and _ship.call("has_supported_exterior_access"),"actual whole closed/deployed bounds fit tight offset volume: "+str(bounds)): return false
	var outside := DOCK
	outside.origin.x += 1.01
	if not _check(berth.contains(outside.origin) and berth.contains_assist_capture(outside.origin) and not berth.contains_oriented_bounds(outside,bounds),"root inside broad and tight volumes still refuses actual outside hull corner"): return false
	var staging := berth.get_assist_staging_transform()
	return _check(berth.evaluate_assist_capture_candidate(staging,bounds,Vector3.RIGHT*28,10).valid and not berth.evaluate_assist_capture_candidate(staging,bounds,Vector3.RIGHT*28.1,10).valid and berth.evaluate_landing_candidate(DOCK,bounds,Vector3.RIGHT*10,10).valid and not berth.evaluate_landing_candidate(DOCK,bounds,Vector3.RIGHT*10.1,10).valid,"independent exact28m/s capture and10m/s strict landing speed gates")

func _interact_access(open: bool, berth: ShipBerth) -> bool:
	var capsule := (_player.get_node("PlayerCollision") as CollisionShape3D).shape as CapsuleShape3D
	if not _check(_player.get_nearby_interactables().has(_hatch) and _hatch.is_available() and _ship.to_local(_player.global_position).x-capsule.radius > 1.2,"actual Player discovers control while standing clear of all moving leaves"): return false
	Input.action_press(&"interact")
	await _observer.completed_tick
	Input.action_release(&"interact")
	var intermediate := false
	for tick in 26:
		await _observer.completed_tick
		if _failed: return false
		var fraction := float(_ship.get("_access_fraction"))
		intermediate = intermediate or (fraction > 0 and fraction < 1)
		if not _test_rendered_physics(berth): return false
	return _check(intermediate and _ship.is_canopy_open() == open and is_equal_approx(float(_ship.get("_access_fraction")),1.0 if open else 0.0),"actual Main Player Interact drives full real access clock through intermediate poses")

func _test_rendered_physics(berth: ShipBerth) -> bool:
	for collision: CollisionShape3D in _ship.find_children("*Collision","CollisionShape3D",false,false):
		var name := str(collision.name).trim_suffix("Collision")
		var matches := _ship.get_node("VortexOriginalShell").find_children(name,"MeshInstance3D",true,false)
		if not _check(matches.size() == 1,"one actual mesh for physical Vortex section "+name,false): return false
		var mesh := matches[0] as MeshInstance3D
		var server_pose := Transform3D.IDENTITY
		var found := false
		for owner in _ship.get_shape_owners():
			if _ship.shape_owner_get_owner(owner) != collision: continue
			var index := _ship.shape_owner_get_shape_index(owner,0)
			server_pose = (PhysicsServer3D.body_get_state(_ship.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM) as Transform3D)*PhysicsServer3D.body_get_shape_transform(_ship.get_rid(),index)
			found = true
		if not _check(found and collision.global_transform.is_equal_approx(mesh.global_transform) and server_pose.is_equal_approx(mesh.global_transform),"visible/collider/server section pose agreement "+name,false): return false
		for point: Vector3 in (collision.shape as ConvexPolygonShape3D).points:
			var local := collision.transform*point
			if not _check(local.x >= -5.0001 and local.x <= 5.0001 and local.y >= -0.0001 and local.y <= 5.0001 and local.z >= -10.0001 and local.z <= 12.0001,"all actual access motion remains within approved hull/ramp envelope "+name,false): return false
	return _check(berth.contains_oriented_bounds(_ship.global_transform,_ship.get_landing_collision_report().local_bounds),"every access pose fits unchanged strict volume",false)

func _test_leases(berth: ShipBerth) -> bool:
	var before := berth.audit()
	if not _check(not berth.can_accept(WRONG,_player) and berth.try_reserve(_player,WRONG).is_empty() and berth.audit() == before,"wrong-tag refusal preserves real empty berth atomically"): return false
	var token := berth.try_reserve(_ship,DEFINITION)
	if not _check(not token.is_empty() and berth.try_reserve(_ship,DEFINITION) == token and berth.occupy(_ship,token) and berth.occupy(_ship,token) and berth.get_occupant() == _ship,"real compatible lease reserves/occupies exclusively and idempotently"): return false
	before = berth.audit()
	if not _check(not berth.can_accept(DEFINITION,_player) and berth.try_reserve(_player,DEFINITION).is_empty() and not berth.occupy(_player,token) and not berth.release(_player,token) and not berth.release(_ship,&"stale") and berth.audit() == before and berth.has_valid_lease(_ship,token,DEFINITION.ship_id),"occupied/foreign/stale real berth refusals preserve rightful lease atomically"): return false
	if not _check(berth.release(_ship,token) and not berth.release(_ship,token) and berth.get_occupant() == null and berth.get_reservation_owner() == null,"correct release clears real berth exactly once"): return false
	var fresh := berth.try_reserve(_ship,DEFINITION)
	before = berth.audit()
	if not _check(not fresh.is_empty() and fresh != token and not berth.occupy(_ship,token) and not berth.release(_ship,token) and not berth.has_valid_lease(_ship,token,DEFINITION.ship_id) and berth.audit() == before and berth.has_valid_lease(_ship,fresh,DEFINITION.ship_id),"old token cannot touch fresh reused real berth lease"): return false
	return _check(berth.occupy(_ship,fresh) and berth.release(_ship,fresh),"fresh lease occupies and releases normally")


func _test_clearance(module: VortexTroopTransportBerth, deployed: bool) -> bool:
	var support := module.get_node("BerthDeck") as StaticBody3D
	var exclude: Array[RID] = [_ship.get_rid(),support.get_rid()]
	# Departure is full4m lift,20m forward and4m staging rise. Reverse
	# casts prove return/approach/descent; the high staging-to-home alignment
	# and complete8m vertical approach also remain clear in both directions.
	var legs := [
		[Vector3.ZERO,Vector3(0,4,0)],
		[Vector3(0,4,0),Vector3(0,4,-24)],
		[Vector3(0,4,-24),Vector3(0,8,-24)],
		[Vector3(0,8,-24),Vector3(0,8,0)],
		[Vector3(0,8,0),Vector3.ZERO],
	]
	for child in _ship.get_children():
		if not child is CollisionShape3D: continue
		var collision := child as CollisionShape3D
		if collision.disabled: continue
		for leg in legs:
			var first: Vector3 = leg[0]
			var last: Vector3 = leg[1]
			var start := collision.global_transform
			start.origin += _ship.global_basis * first
			var motion := _ship.global_basis * (last-first)
			var label := "actual hull/access continuous sweep deployed=%s shape=%s from=%s to=%s" % [deployed,collision.name,first,last]
			if not _query_clear(collision.shape,start,motion,exclude,0,label): return false
			start.origin += motion
			if not _query_clear(collision.shape,start,-motion,exclude,0,label+" reverse"): return false
	return _test_camera_clearance(legs,deployed)


func _test_camera_clearance(legs: Array, deployed: bool) -> bool:
	var arm := _ship.get_node("CameraRig/CameraCollisionArm") as SpringArm3D
	var camera := _ship.get_camera()
	var exclude: Array[RID] = [_ship.get_rid()]
	for point in [Vector3.ZERO,Vector3(0,4,0),Vector3(0,4,-24),Vector3(0,8,-24),Vector3(0,8,0)]:
		var pose := arm.global_transform
		pose.origin += _ship.global_basis * point
		if not _query_clear(arm.shape,pose,arm.global_basis.z*arm.spring_length,exclude,arm.margin,"actual full chase spring arm deployed=%s at=%s" % [deployed,point]): return false
	for leg in legs:
		var first: Vector3 = leg[0]
		var last: Vector3 = leg[1]
		var pose := camera.global_transform
		pose.origin += _ship.global_basis * first
		var motion := _ship.global_basis * (last-first)
		if not _query_clear(arm.shape,pose,motion,exclude,arm.margin,"actual chase-camera sphere complete departure/approach sweep deployed=%s from=%s to=%s" % [deployed,first,last]): return false
		pose.origin += motion
		if not _query_clear(arm.shape,pose,-motion,exclude,arm.margin,"actual chase-camera sphere reverse sweep deployed=%s from=%s to=%s" % [deployed,last,first]): return false
	return _check(_ship.get_chase_camera_self_hull_boundary_report().valid,"actual default chase camera near plane clears its own closed/deployed hull")


func _query_clear(shape: Shape3D, pose: Transform3D, motion: Vector3, exclude: Array[RID], margin: float, label: String) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = pose
	query.motion = Vector3.ZERO
	query.margin = margin
	query.exclude = exclude
	query.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.SHIP
	var state := _player.get_world_3d().direct_space_state
	var initial := state.intersect_shape(query,64)
	query.motion = motion
	var cast := state.cast_motion(query)
	query.transform.origin += motion
	query.motion = Vector3.ZERO
	var ending := state.intersect_shape(query,64)
	return _check(initial.is_empty() and ending.is_empty() and cast[0] == 1.0 and cast[1] == 1.0,label+" initial="+str(initial)+" cast="+str(cast)+" ending="+str(ending))


func _walk_to(target: Vector3, leg: int) -> bool:
	var reached := false
	for tick in 900:
		if _failed: return false
		var offset := target-_player.global_position
		offset.y = 0
		if absf(offset.x) < 0.02: offset.x = 0
		if absf(offset.z) < 0.02: offset.z = 0
		if offset.length() <= 0.035:
			reached = true
			break
		var direction := (_player.get_node("%CameraYaw") as Node3D).global_basis.inverse()*offset.normalized()
		_release_inputs()
		var strength := lerpf(InputMap.action_get_deadzone(&"move_forward"),1.0,0.2) if offset.length() < 0.8 else 1.0
		Input.action_press(&"move_right" if direction.x > 0 else &"move_left",absf(direction.x)*strength)
		Input.action_press(&"move_back" if direction.z > 0 else &"move_forward",absf(direction.z)*strength)
		await _observer.completed_tick
	_release_inputs()
	for tick in 12:
		await _observer.completed_tick
		if _failed: return false
	print("VORTEX_BERTH_ROUTE_LEG: ",{"leg":leg,"target":target,"actual":_player.global_position,"reached":reached})
	if not reached:
		print("VORTEX_BERTH_ROUTE_FAILURE: ",{"position":_player.global_position,"velocity":_player.velocity,"floor":_player.is_on_floor(),"audit":_player.get_step_up_assist_audit()})
	return _check(reached,"ordinary complete route reaches frozen endpoint "+str(leg))


func _observe_completed_tick() -> void:
	if not _active or _failed: return
	var current := Engine.get_physics_frames()
	var completed: Dictionary = _player.get_step_up_assist_audit().get("completed_motion",{})
	var point := _player.global_position
	var collision := _player.get_node("PlayerCollision") as CollisionShape3D
	var original := collision.shape as CapsuleShape3D
	if not _check(int(completed.get("frame",-1)) == current and _observer.process_physics_priority > _player.process_physics_priority and (_last_frame < 0 or current == _last_frame+1) and (not _last_point.is_finite() or point.distance_to(_last_point) < 0.2),"adjacent completed actual Player physical tick and <.2m continuity",false): return
	if not _check(_player.collision_layer == _body_layer and _player.collision_mask == _body_mask and is_equal_approx(_player.gravity_multiplier,_gravity) and Vector2(original.radius,original.height) == _capsule_size and collision.transform == _capsule_pose and not collision.disabled,"walking body retains exact actual capsule/pose/masks/gravity",false): return
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = original
	query.transform = collision.global_transform
	query.margin = 0
	query.collision_mask = _body_mask
	query.exclude = [_player.get_rid()]
	var state := _player.get_world_3d().direct_space_state
	var hits := state.intersect_shape(query,32)
	var head := SphereShape3D.new()
	head.radius = 0.16
	query.shape = head
	query.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*1.76)
	var head_hits := state.intersect_shape(query,32)
	var support := PhysicsRayQueryParameters3D.create(point+Vector3.UP*0.12,point-Vector3.UP*0.4,_body_mask)
	support.exclude = [_player.get_rid()]
	var floor_hit := state.intersect_ray(support)
	if not hits.is_empty():
		_capture_capsule_failure(collision,hits,head_hits,floor_hit,completed)
	if not _check(_player.get_instance_id() == _player_id and not _player.is_seated() and _player.is_on_floor() and hits.is_empty() and head_hits.is_empty() and not floor_hit.is_empty() and (floor_hit.normal as Vector3).dot(Vector3.UP) >= cos(_player.floor_max_angle),"every completed actual Player tick has capsule/head clearance and physical floor support at="+str(point)+" overlaps="+str(hits)+" head="+str(head_hits)+" support="+str(floor_hit),false): return
	_last_frame = current
	_last_point = point
	_samples += 1


func _capture_capsule_failure(collision: CollisionShape3D, hits: Array[Dictionary], head_hits: Array[Dictionary], floor_hit: Dictionary, completed: Dictionary) -> void:
	# Read-only failure operands: keep the exact production shape and query;
	# do not change the walking oracle or repeat motion with altered inputs.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = collision.shape
	query.transform = collision.global_transform
	query.margin = 0
	query.collision_mask = _body_mask
	query.exclude = [_player.get_rid()]
	var state := _player.get_world_3d().direct_space_state
	var records: Array[Dictionary] = []
	for hit in hits:
		var record := {"rid":hit.get("rid"),"collider_id":hit.get("collider_id"),"shape_index":hit.get("shape")}
		var body := hit.get("collider") as CollisionObject3D
		if is_instance_valid(body):
			var index := int(hit.get("shape",-1))
			record["body_path"] = body.get_path()
			record["body_scene_transform"] = body.global_transform
			record["body_server_transform"] = PhysicsServer3D.body_get_state(body.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM)
			record["shape_server_transform"] = PhysicsServer3D.body_get_shape_transform(body.get_rid(),index)
			record["shape_server_data"] = PhysicsServer3D.shape_get_data(PhysicsServer3D.body_get_shape(body.get_rid(),index))
			var owner := body.shape_find_owner(index)
			record["shape_owner_transform"] = body.shape_owner_get_transform(owner)
			var child := body.shape_owner_get_owner(owner) as CollisionShape3D
			if is_instance_valid(child):
				record["shape_child_path"] = child.get_path()
				record["shape_child_local_transform"] = child.transform
				record["shape_child_global_transform"] = child.global_transform
				if child.shape is BoxShape3D: record["box_size"] = (child.shape as BoxShape3D).size
				if child.shape is ConvexPolygonShape3D: record["convex_local_points"] = (child.shape as ConvexPolygonShape3D).points
		records.append(record)
	var pairs := state.collide_shape(query,8)
	var pair_records: Array[Dictionary] = []
	for index in range(0,pairs.size(),2):
		if index+1 >= pairs.size(): break
		var delta: Vector3 = pairs[index+1]-pairs[index]
		pair_records.append({"query_point":pairs[index],"other_point":pairs[index+1],"depth":delta.length(),"normal":delta.normalized()})
	var capsule := collision.shape as CapsuleShape3D
	print("VORTEX_BERTH_CAPSULE_DIAGNOSTIC: ",{
		"player_position":_player.global_position,"player_scene_transform":_player.global_transform,
		"player_server_transform":PhysicsServer3D.body_get_state(_player.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM),
		"capsule_radius":capsule.radius,"capsule_height":capsule.height,"capsule_child_transform":collision.transform,
		"capsule_global_transform":collision.global_transform,"query_transform":query.transform,
		"query_margin":query.margin,"query_mask":query.collision_mask,"query_exclude":query.exclude,
		"hits":records,"rest_info":state.get_rest_info(query),"contact_pairs":pair_records,
		"head_hits":head_hits,"support":floor_hit,"completed_motion":completed,
		"step_up_audit":_player.get_step_up_assist_audit(),"velocity":_player.velocity,
		"real_velocity":_player.get_real_velocity(),"last_motion":_player.get_last_motion(),
		"floor_normal":_player.get_floor_normal(),"on_floor":_player.is_on_floor(),
		"safe_margin":_player.safe_margin,"floor_snap_length":_player.floor_snap_length})


func _release_inputs() -> void:
	for action in [&"move_forward",&"move_back",&"move_left",&"move_right",&"sprint_boost",&"jump",&"interact"]:
		Input.action_release(action)

func _frames(count: int) -> void:
	for index in count:
		await physics_frame
		await process_frame

func _check(condition: bool, message: String, verbose: bool = true) -> bool:
	_checks += 1
	if not condition:
		_failed = true
		_release_inputs()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		print("VORTEX_TROOP_TRANSPORT_BERTH_TEST_FAIL: ",message)
		quit(1)
	elif verbose:
		print("PASS: ",message)
	return condition
