extends RefCounted
## Session-owned physical Ember/Aurora journeys and bounded Rime arrivals. Absolute
## focus crosses the wire; each machine retains its own local coordinate-frame generation and origin owner.
## Clients observe streaming only. Pilot, ship movement and saves stay on host.

const WORLD_ID := &"ember_moon"
const AURORA_WORLD_ID := &"aurora_temperate_world"
const RIME_WORLD_ID := &"rime_glacial_world"
const ARRIVAL_OWNERS := {
	AURORA_WORLD_ID: &"_aurora_expedition",
	RIME_WORLD_ID: &"_rime_expedition",
}
const WORLD_PAIRS := {
	WORLD_ID: [&"ember_streaming_bootstrap", &"ember_streaming_binding"],
	AURORA_WORLD_ID: [&"aurora_streaming_bootstrap", &"aurora_streaming_binding"],
	RIME_WORLD_ID: [&"rime_streaming_bootstrap", &"rime_streaming_binding"],
}
const PREPARE_TIMEOUT_MSEC := 10000
const PUBLICATION_TICKS := 6
var _flow: Node
var _epoch := 0
var _state: Dictionary = {}
var _ready_peers: Dictionary = {}
var _prepare_deadline := 0
var _ticks := 0
var _last_ack_origin := -1
var _readiness_retry_ticks := 0
var _client_rebases := 0
var _craft_instance_id := 0
var _pilot_source_ref: WeakRef
var _client_observer_admitted := false
var _home_return_context: Dictionary = {}
var _home_return_crew: Dictionary = {}
var _home_approach := false
var _restored_surface_session: Dictionary = {}
var _restored_crew_admissions: Dictionary = {}
var _live_crew_ticket: Dictionary = {}
var _live_crew_admissions: Dictionary = {}
var _client_revision := 0
var _client_session_id := 0
var _client_session_epoch := -1

func _init(flow: Node) -> void:
	_flow = flow

func begin(world_id: StringName = WORLD_ID) -> Dictionary:
	if not _state.is_empty():
		return {"accepted": false, "reason": &"shared_journey_active"}
	if not WORLD_PAIRS.has(world_id):
		return {"accepted": false, "reason": &"shared_world_unavailable"}
	var gate: StringName = _flow._planetary_cruise_gate_reason()
	if not gate.is_empty() or not _flow._shared_planetary_host_eligible():
		return {"accepted": false, "reason": gate if not gate.is_empty() else &"network_session_active"}
	if ARRIVAL_OWNERS.has(world_id) and not _arrival_owner(world_id).request(true):
		return {"accepted": false, "reason": _arrival_reason(world_id, "admission_refused")}
	_craft_instance_id = _flow.active_ship.get_instance_id()
	_pilot_source_ref = weakref(_flow.active_ship.get_command_source())
	_epoch += 1
	_ready_peers.clear()
	_prepare_deadline = Time.get_ticks_msec() + PREPARE_TIMEOUT_MSEC
	_state = {"journey_epoch": _epoch, "world_id": world_id,
		"ship_id": _flow.active_ship.get_ship_id(), "phase": &"preparing"}
	_publish(true)
	return {"accepted": true, "reason": &"shared_journey_preparing"}

func is_active() -> bool:
	return not _state.is_empty()


## Only a completed recovery in this Main may open a session on a surface.
## Old network identities are absent; the new adapter admits its own peers.
func can_adopt_restored_surface() -> bool:
	if is_active() or _flow._transition_busy or _flow._recovering:
		return false
	for world_id: StringName in ARRIVAL_OWNERS:
		if _arrival_owner(world_id).can_share_restored_surface():
			return true
	return false


func adopt_restored_surface() -> Dictionary:
	if not can_adopt_restored_surface() or not _flow._network_session_is_live() \
			or not _flow.network_session.is_server() or _flow._network_session_mode != &"server":
		return {"accepted": false, "reason": &"restored_surface_unavailable"}
	for world_id: StringName in ARRIVAL_OWNERS:
		if not _arrival_owner(world_id).adopt_restored_surface():
			continue
		_craft_instance_id = _flow.active_ship.get_instance_id()
		_pilot_source_ref = null
		_epoch += 1
		_ready_peers.clear()
		_state = {"journey_epoch": _epoch, "world_id": world_id,
			"ship_id": _flow.active_ship.get_ship_id(), "phase": &"landed"}
		_restored_surface_session = {
			"session_id": _flow.network_session.get_instance_id(), "session_epoch": _flow._network_hud_session_epoch,
			"journey_epoch": _epoch, "world_id": world_id,
			"surface": _arrival_owner(world_id).get("_restored_surface_context").duplicate(true),
		}
		_restored_crew_admissions.clear()
		_publish(true)
		return {"accepted": true, "reason": &"restored_surface_admitted"}
	return {"accepted": false, "reason": &"restored_surface_unavailable"}


func _restored_surface_session_is_current() -> bool:
	var context := _restored_surface_session
	return not context.is_empty() and is_active() and _state.get("phase") == &"landed" \
		and ARRIVAL_OWNERS.has(get_world_id()) and get_world_id() == context.world_id \
		and _epoch > 0 and _epoch == int(context.journey_epoch) \
		and int(_state.get("journey_epoch", 0)) == _epoch \
		and _flow._network_session_mode == &"server" and _flow._network_session_is_live() \
		and _flow.network_session.is_server() and _flow.network_session.get_instance_id() == int(context.session_id) \
		and _flow._network_hud_session_epoch == int(context.session_epoch) \
		and _arrival_owner(get_world_id()).get("_restored_surface_context") == context.surface \
		and _flow._network_surface_visit_passenger_host_is_current(_flow.active_ship, get_world_id())


## Only initial attachment to this newly recovered session can create a body.
## The normal ledger still validates ordering, vacancy and every generation.
func restored_cabin_admission_is_current(peer_id: int, request: Dictionary, confirmed: Dictionary = {}) -> bool:
	if not _restored_surface_session_is_current() or peer_id <= 1 \
			or not _flow.network_session.get_admitted_peer_ids().has(peer_id) \
			or int(request.get("peer_id", 0)) != peer_id \
			or request.get("avatar_id") != _flow.network_client_boarding_avatar_id(peer_id) \
			or request.get("ship_id") != get_ship_id() \
			or request.get("role") != _flow.NETWORK_CABIN_BERTH_ROLE \
			or request.get("action") not in [NetworkBoardingIntent.ACTION_BOARD, NetworkBoardingIntent.ACTION_BOARD_ANY]:
		return false
	# This is the server adapter's authenticated generation, not a wire field.
	var generation := int((_flow.network_session.get("_peer_generations") as Dictionary).get(peer_id, 0))
	var avatar := StringName(request.avatar_id)
	var simulation: NetworkRemoteBodySimulation = _flow.get_network_remote_body_simulation()
	if generation <= 0 or int(_restored_crew_admissions.get(peer_id, 0)) == generation \
			or _flow._network_ember_passenger_surfaces.has(avatar) \
			or not is_instance_valid(simulation) or simulation.get("_session") != _flow.network_session \
			or simulation.has_body(avatar):
		return false
	var craft: HeroShip = _flow.active_ship
	var cabin := craft.get_in_flight_cabin_report()
	var frame_value: Variant = cabin.get("frame")
	if not bool(cabin.get("supported", false)) or not is_instance_valid(frame_value):
		return false
	var frame := frame_value as MovingInteriorFrame
	if not is_instance_valid(frame) or not frame.is_inside_tree() or frame.is_queued_for_deletion() \
			or not craft.is_ancestor_of(frame) or frame.get_moving_frame() != craft:
		return false
	var ledger: Dictionary = _flow.network_session.get_boarding_snapshot()
	var current_confirmation := false
	for occupancy: Dictionary in ledger.get("occupancies", []):
		if int(occupancy.get("peer_id", 0)) == peer_id or occupancy.get("avatar_id") == avatar:
			if confirmed.is_empty() or occupancy != confirmed:
				return false
			current_confirmation = true
	if not confirmed.is_empty() and not current_confirmation:
		return false
	for seat: Dictionary in ledger.get("seats", []):
		if seat.get("seat_id") == request.get("seat_id") and seat.get("ship_id") == get_ship_id() \
				and seat.get("role") == _flow.NETWORK_CABIN_BERTH_ROLE \
				and _flow.is_network_cabin_berth_seat(get_ship_id(), StringName(seat.seat_id)) \
				and int(seat.ship_generation) == int(request.get("ship_generation", -1)) \
				and seat.frame_id == request.get("frame_id") \
				and int(seat.frame_generation) == int(request.get("frame_generation", -1)) \
				and int(seat.seat_generation) == int(request.get("seat_generation", -1)):
			return true
	return false


## Called only after the ordinary confirmed-board path created its real body.
## Disposing that body later cannot turn another request into a fresh arrival.
func note_restored_crew_admitted(peer_id: int, avatar: StringName) -> void:
	if not _restored_surface_session_is_current() or avatar != _flow.network_client_boarding_avatar_id(peer_id):
		return
	var simulation: NetworkRemoteBodySimulation = _flow.get_network_remote_body_simulation()
	var body: PlayerController = simulation.get_body(avatar) if is_instance_valid(simulation) else null
	var frame := _flow._resolve_network_moving_interior_frame(_flow.active_ship) as MovingInteriorFrame
	if not is_instance_valid(body) or not body.is_cabin_containment_active() \
			or not is_instance_valid(frame) or not frame.is_occupant_registered(body) \
			or simulation.get("_session") != _flow.network_session \
			or body.get_cabin_containment_report().get("frame") != _flow.active_ship \
			or int(simulation.get_body_record(avatar).get("owner_peer_id", 0)) != peer_id:
		return
	var generation := int((_flow.network_session.get("_peer_generations") as Dictionary).get(peer_id, 0))
	if generation > 0:
		_restored_crew_admissions[peer_id] = generation

## World-only admission checks need the exact current value, including a
## caller's missing-field default and an explicitly empty or null identity.
## Keep diagnostics on get_snapshot(); malformed containers stay detached too.
func get_world_id_value(default_value: Variant = null) -> Variant:
	var value: Variant = _state.get("world_id", default_value)
	return value.duplicate(true) if value is Dictionary or value is Array else value


func get_world_id() -> StringName:
	return StringName(_state.get("world_id", &""))

func get_ship_id() -> StringName:
	return StringName(_state.get("ship_id", &""))

func owns_current_return_pilot(ship: HeroShip) -> bool:
	var source: Object = _pilot_source_ref.get_ref() if _pilot_source_ref != null else null
	return is_active() and get_world_id() == WORLD_ID and not is_preparing() \
		and is_instance_valid(ship) and ship.get_instance_id() == _craft_instance_id \
		and is_instance_valid(source) and ship.get_command_source() == source


func is_preparing() -> bool:
	return _state.get("phase", &"") == &"preparing"

func get_snapshot() -> Dictionary:
	var snapshot := _state.duplicate(true)
	snapshot["ready_peers"] = _ready_peers.keys()
	snapshot["ready_origin_revisions"] = _ready_peers.duplicate(true)
	snapshot["client_rebases"] = _client_rebases
	return snapshot

func before_world_tick() -> void:
	if not is_active() or not _flow.network_session.is_server():
		return
	if is_surface_arrival():
		_before_surface_arrival_tick()
		return
	_flow._planetary_journey.finish_shared_ember_surface_handback()
	var has_surface: bool = _flow._planetary_journey.shared_ember_surface_was_admitted()
	var surface_current: bool = _flow._planetary_journey.shared_ember_surface_is_current()
	var handback_pending: bool = _flow._planetary_journey.shared_ember_surface_handback_pending()
	var abandon_handback_pending: bool = _flow._planetary_journey.shared_ember_abandon_handback_pending()
	var has_return: bool = _flow._planetary_journey.shared_ember_abandon_return_was_admitted()
	var return_current: bool = _flow._planetary_journey.shared_ember_abandon_return_is_current()
	if (has_return and not return_current) or (not has_return and (
		(has_surface and not surface_current and not handback_pending and not abandon_handback_pending)
		or (not has_surface and not _flow._shared_planetary_host_eligible()))):
		cancel(&"pilot_ownership_lost")
		return
	if not is_preparing():
		return
	if Time.get_ticks_msec() >= _prepare_deadline:
		cancel(&"shared_journey_readiness_timeout")
		return
	var frame: PlanetaryCoordinateFrame = _bootstrap().get_coordinate_frame_for_session()
	if int(_state.get("origin_revision", -1)) != frame.get_generation():
		_ready_peers.clear()
		_publish(true)
	for peer in _flow.network_session.get_admitted_peer_ids():
		if int(_ready_peers.get(peer, -1)) != int(_state.get("origin_revision", -2)):
			return
	var result: Dictionary = _flow.planetary_cruise_binding.request_engage(
		_flow.active_ship, frame.get_generation(), _flow._planetary_cruise_gate_reason(),
		_flow.planetary_cruise_binding.get_generation(), true)
	if not bool(result.get("accepted", false)):
		cancel(StringName(result.get("reason", &"shared_engage_rejected")))
		return
	var landing: Dictionary = _flow._planetary_journey.begin_shared_ember_landing()
	if not bool(landing.get("accepted", false)):
		cancel(StringName(landing.get("reason", &"shared_landing_rejected")))
		return
	_state["phase"] = &"cruising"
	_publish(true)

func after_world_tick() -> void:
	if not is_active():
		return
	if _flow.network_session.is_server():
		if is_surface_arrival():
			_after_surface_arrival_tick()
			return
		_ticks += 1
		if _ticks % PUBLICATION_TICKS == 0:
			_publish(false)
		var landing: Dictionary = _flow._planetary_journey.get_shared_ember_landing_snapshot()
		var return_current: bool = _flow._planetary_journey.shared_ember_abandon_return_is_current()
		if not is_preparing() and landing.is_empty() and not return_current:
			cancel(&"shared_landing_owner_retired")
			return
		var next_phase: StringName = StringName(_state.get("phase", &""))
		var cruise: Dictionary = _flow.planetary_cruise_binding.get_snapshot()
		if return_current:
			next_phase = &"returning"
		elif bool(_flow._planetary_journey.get("_shared_ember_surface_finished")) \
				or _flow._planetary_journey.shared_ember_surface_handback_pending():
			next_phase = &"returning"
		elif _flow._planetary_journey.shared_ember_surface_is_current():
			next_phase = &"landed" if bool(_flow.active_ship.get_telemetry().get("landed", false)) else &"returning"
		elif bool(landing.get("landed", false)):
			next_phase = &"landed"
		elif bool(landing.get("handoff_ready", false)):
			next_phase = &"approaching"
		elif next_phase == &"cruising" and not bool(cruise.get("engagement_requested", false)):
			# Controller cessation alone is not evidence of orbital arrival.
			next_phase = &"cruise_stopped"
		elif next_phase == &"cruise_stopped" and bool(cruise.get("engagement_requested", false)) \
				and _flow._shared_planetary_host_eligible() \
				and _flow._planetary_journey._ember_outbound_transit_wanted() \
				and _state.get("ship_id") == _flow.active_ship.get_ship_id() \
				and int(cruise.get("engaged_ship_instance_id", 0)) == _flow.active_ship.get_instance_id() \
				and int(cruise.get("bound_coordinate_frame_generation", -1)) \
					== int(cruise.get("current_coordinate_frame_generation", -2)):
			# The retained outbound owner may resume after a real binding pause.
			# Publish that current physical engagement under the same journey epoch.
			next_phase = &"cruising"
		if next_phase != _state.get("phase"):
			_state["phase"] = next_phase
			_publish(true)
		return
	# Reliable delivery cannot guarantee application admission: the shared
	# secure-packet budget may reject an acknowledgement. Preparation retries
	# the same fenced tuple on the existing publication cadence until the host
	# leaves preparation or its bounded deadline retires the journey.
	if not is_preparing():
		return
	_readiness_retry_ticks = maxi(0, _readiness_retry_ticks - 1)
	if _readiness_retry_ticks > 0:
		return
	if is_surface_arrival():
		var craft: HeroShip = _flow._find_flyable_ship_by_id(StringName(_state.ship_id))
		if not is_instance_valid(craft) or craft.get_instance_id() != _craft_instance_id:
			return
	var binding: Dictionary = _binding().get_snapshot()
	if not bool((binding.get("last_tick_result", {}) as Dictionary).get("accepted", false)):
		return
	if int(binding.get("bound_coordinate_frame_generation", -1)) != int(binding.get("current_coordinate_frame_generation", -2)):
		return
	var preview: Dictionary = _binding().preview_origin_rebase(int(binding.current_coordinate_frame_generation))
	if not bool(preview.get("accepted", false)) or bool(preview.get("rebase_required", false)):
		return
	var streaming := binding.get("last_streaming_result", {}) as Dictionary
	if streaming.get("action", &"") == &"load" and not is_instance_valid(_bootstrap().get_loaded_instance()):
		return
	var origin_revision := int(_state.get("origin_revision", -1))
	_readiness_retry_ticks = PUBLICATION_TICKS
	var queued: Dictionary = _flow.network_session.send_planetary_journey_ready({"journey_epoch": int(_state.journey_epoch),
		"origin_revision": origin_revision, "world_id": _state.world_id, "ship_id": _state.ship_id})
	if bool(queued.get("accepted", false)):
		_last_ack_origin = origin_revision
		_client_rebases = int(binding.get("external_rebase_commit_count", 0))

func client_actor_sample(local_sample: Dictionary) -> Dictionary:
	if not is_active() or _flow.network_session.is_server():
		return local_sample
	if _flow._network_client_ember_passenger_surface_is_current():
		# A confirmed exterior passenger remains a participant. Origin previews
		# describe the actual same local body, never a host-supplied pose.
		return {"available": true, "position": _flow.player.global_position,
			"actor_kind": &"player", "actor_instance_id": _flow.player.get_instance_id()}
	var craft: Node3D = _flow._find_flyable_ship_by_id(StringName(_state.get("ship_id", &"")))
	# Landed observers prepare the actual streamed world before an explicit
	# admission can be offered. This changes streaming focus, never the player
	# pose or authority. The common-world owner still performs every rebase.
	if not is_instance_valid(craft) or (is_surface_arrival() and craft.get_instance_id() != _craft_instance_id):
		return local_sample
	if not _flow._network_client_boarding_holds(craft) and _state.get("phase") != &"landed":
		return local_sample
	# Origin previews must describe the actual local interpolated actor. A
	# newer host-focus packet cannot stand in for this replica's real pose.
	return {"available": true, "position": craft.global_position, "actor_kind": &"ship", "actor_instance_id": craft.get_instance_id()}

func consume_state(packet: Dictionary) -> void:
	if not _flow._network_session_is_live() or _flow.network_session.is_server():
		return
	# The adapter authenticates sender, recipient and transport generations.
	# Retain that adapter's local lifetime too; a detached bridge cannot lend
	# its passive view to a replacement session whose revisions start again.
	var session_id: int = _flow.network_session.get_instance_id()
	if _client_session_id != 0 and (_client_session_id != session_id \
			or _client_session_epoch != _flow._network_hud_session_epoch):
		return
	var revision := int(packet.get("revision", 0))
	if revision <= _client_revision:
		return
	var epoch := int(packet.get("journey_epoch", 0))
	if epoch < _epoch or epoch <= 0 or not WORLD_PAIRS.has(packet.get("world_id")):
		return
	if epoch == _epoch and not _state.is_empty() and (packet.get("world_id") != _state.get("world_id") \
			or packet.get("ship_id") != _state.get("ship_id")):
		return
	if packet.get("phase") == &"retired":
		_client_revision = revision
		_client_session_id = session_id
		_client_session_epoch = _flow._network_hud_session_epoch
		if epoch == _epoch and not _state.is_empty() \
				and packet.get("ship_id") == _state.get("ship_id"):
			_flow._consume_network_ember_passenger_retirement(epoch, StringName(packet.ship_id))
		_retire_client_observer()
		_epoch = epoch
		_state.clear()
		return
	# A terminal epoch cannot be revived by delayed focus or boarding traffic.
	if epoch == _epoch and _state.is_empty():
		return
	if packet.get("phase") not in [&"preparing", &"cruising", &"cruise_stopped", &"approaching", &"landed", &"returning"]:
		return
	var bootstrap := _world_member(StringName(packet.world_id), 0) as PlanetaryStreamingBootstrap
	if not is_instance_valid(bootstrap):
		return
	var frame := bootstrap.get_coordinate_frame_for_session()
	if not bool(frame.validate_orbital_coordinate(packet.get("absolute_focus", {})).get("accepted", false)) \
			or _flow._find_flyable_ship_by_id(StringName(packet.get("ship_id", &""))) == null:
		return
	if epoch > _epoch:
		_retire_client_observer()
		_last_ack_origin = -1
		if ARRIVAL_OWNERS.has(packet.world_id):
			var craft: HeroShip = _flow._find_flyable_ship_by_id(StringName(packet.ship_id))
			var admitted: Dictionary = _flow._planetary_journey.admit_aurora_visit(craft, false, StringName(packet.world_id))
			if not bool(admitted.get("accepted", false)):
				return
			_client_observer_admitted = true
			_craft_instance_id = craft.get_instance_id()
	if packet.get("world_id") == WORLD_ID and packet.get("phase") == &"landed" and packet.has("ember_survey"):
		if not _ember_survey_packet_is_current(packet.get("ember_survey"), epoch == _epoch):
			return
	_client_revision = revision
	_client_session_id = session_id
	_client_session_epoch = _flow._network_hud_session_epoch
	_epoch = epoch
	_state = packet.duplicate(true)
	# A survey belongs only to a landed Ember envelope. Never surface a
	# previous world's progress, even if an otherwise valid packet contains it.
	if get_world_id() != WORLD_ID or _state.get("phase") != &"landed":
		_state.erase("ember_survey")

func consume_ready(peer_id: int, payload: Dictionary) -> void:
	if payload.get("kind") == &"join_landed_crew":
		_consume_live_landed_crew_request(peer_id, payload)
		return
	if not is_active() or not _flow.network_session.is_server():
		return
	if int(payload.get("journey_epoch", -1)) != int(_state.journey_epoch) \
			or int(payload.get("origin_revision", -1)) != int(_state.get("origin_revision", -2)) \
			or payload.get("world_id") != _state.world_id or payload.get("ship_id") != _state.ship_id:
		return
	if not _flow.network_session.get_admitted_peer_ids().has(peer_id):
		return
	_ready_peers[peer_id] = int(payload.origin_revision)

func peer_admitted(peer_id: int) -> void:
	_ready_peers.erase(peer_id)
	if is_active() and _flow.network_session.is_server():
		_publish(true, peer_id)

func cancel(reason: StringName) -> Dictionary:
	if is_active() and _flow.network_session.is_server():
		_flow._planetary_journey.retire_shared_ember_abandon_return(reason)
		if is_surface_arrival():
			if get_world_id() in [AURORA_WORLD_ID, RIME_WORLD_ID] and _arrival_owner(get_world_id()).state == &"landed" and reason == &"player_cancelled":
				return {"accepted": _arrival_owner(get_world_id()).request(), "reason": _arrival_reason(get_world_id(), "return_requested")}
			_arrival_owner(get_world_id()).cancel()
		elif _flow._planetary_journey.shared_ember_surface_was_admitted():
			if reason == &"player_cancelled":
				return _flow._planetary_journey.abandon_ember_surface_journey(reason)
			_flow._planetary_journey.retire_shared_ember_surface(reason)
		var landing: Dictionary = {} if is_surface_arrival() else _flow._planetary_journey.get_shared_ember_landing_snapshot()
		if not landing.is_empty():
			var cancelled: Dictionary = _flow._planetary_journey.cancel_ember_surface_journey()
			if not bool(cancelled.get("accepted", false)) and reason == &"player_cancelled":
				return cancelled
		_flow.planetary_cruise_binding.request_disengage(_flow.planetary_cruise_binding.get_generation(), true)
		_state["phase"] = &"retired"
		_state["retirement_reason"] = reason
		_publish(true)
	_retire_client_observer()
	_state.clear()
	_restored_surface_session.clear()
	_restored_crew_admissions.clear()
	_live_crew_ticket.clear()
	_live_crew_admissions.clear()
	_home_return_context.clear()
	_home_return_crew.clear()
	_home_approach = false
	_ready_peers.clear()
	_last_ack_origin = -1
	return {"accepted": true, "reason": reason}

func detach() -> void:
	_flow._planetary_journey.retire_shared_ember_abandon_return(&"network_session_retired")
	if is_surface_arrival() and _flow._network_session_mode == &"server" \
			and _arrival_owner(get_world_id()).is_active():
		_arrival_owner(get_world_id()).cancel(true)
	_retire_client_observer()
	_flow._planetary_journey.retire_shared_ember_surface(&"network_session_retired")
	# Withdraw an outbound request before its physical Host starts. A running
	# landing remains owned by that Host and retains its ordinary berth lease.
	if not _flow._planetary_journey.get_shared_ember_landing_snapshot().is_empty():
		_flow._planetary_journey.cancel_ember_surface_journey()
	# Session state cannot survive into another adapter, even when that adapter
	# begins its sequence at one again. No shared visit is saved by this bridge.
	if is_active() and is_instance_valid(_flow.planetary_cruise_binding):
		_flow.planetary_cruise_binding.request_disengage(_flow.planetary_cruise_binding.get_generation(), true)
	_state.clear()
	_restored_surface_session.clear()
	_restored_crew_admissions.clear()
	_live_crew_ticket.clear()
	_live_crew_admissions.clear()
	_home_return_context.clear()
	_home_return_crew.clear()
	_home_approach = false
	_ready_peers.clear()
	_epoch = 0
	_last_ack_origin = -1
	_client_revision = 0
	_client_session_id = 0
	_client_session_epoch = -1

func _publish(reliable: bool, recipient: int = 0) -> void:
	if _state.get("phase") == &"retired":
		_state.erase("ember_survey")
		# A removed or destroyed craft cannot suppress retirement. Its last
		# validated absolute focus is passive metadata in this tombstone.
		_flow.network_session.publish_planetary_journey_state(_state, true, recipient)
		return
	var frame: PlanetaryCoordinateFrame = _bootstrap().get_coordinate_frame_for_session()
	var craft: Node3D = _flow._find_flyable_ship_by_id(StringName(_state.ship_id))
	if not is_instance_valid(craft):
		return
	var focus := frame.world_streaming_to_orbital_position(craft.global_position, frame.get_generation())
	if not bool(focus.get("accepted", false)):
		return
	_state["absolute_focus"] = focus.coordinate
	if int(_state.get("origin_revision", -1)) != frame.get_generation():
		_ready_peers.clear()
	_state["origin_revision"] = frame.get_generation()
	_state.erase("ember_survey")
	if get_world_id() == WORLD_ID and _state.get("phase") == &"landed":
		var survey := _capture_current_ember_survey()
		if not survey.is_empty():
			_state["ember_survey"] = survey
	if get_world_id() == AURORA_WORLD_ID:
		_state["aurora_survey"] = _arrival_owner(AURORA_WORLD_ID).survey.shared_state()
	elif get_world_id() == RIME_WORLD_ID:
		_state["rime_survey"] = _arrival_owner(RIME_WORLD_ID).survey.shared_state()
	_flow.network_session.publish_planetary_journey_state(_state, reliable, recipient)


## A narrow presentation readback of the actual retained production visit.
## No Director start/restore, remote checkpoint or reward callback is exposed.
func _capture_current_ember_survey() -> Dictionary:
	if not _flow._planetary_journey.shared_ember_surface_is_current() \
			or not is_instance_valid(_flow.ember_surface_loop_host) \
			or not is_instance_valid(_flow.ember_surface_loop_production_binding) \
			or not is_instance_valid(_flow.activity_director) \
			or not is_instance_valid(_flow.active_ship) \
			or _flow.active_ship.get_instance_id() != _craft_instance_id \
			or _flow.active_ship.get_ship_id() != get_ship_id():
		return {}
	var host: Dictionary = _flow.ember_surface_loop_host.get_return_status_snapshot()
	var binding: Dictionary = _flow.ember_surface_loop_production_binding.get_caller_snapshot()
	var surface: Dictionary = _flow.ember_surface_loop_production_binding.get_planetary_surface_snapshot()
	var adapter := surface.get("adapter", {}) as Dictionary
	var runtime := adapter.get("activity_reward", {}) as Dictionary
	var route := (surface.get("relay_survey", {}) as Dictionary).get("mandatory_route", {}) as Dictionary
	var director: Dictionary = _flow.activity_director.get_activity_snapshot(&"ember_beacon_survey")
	var identities := binding.get("identities", {}) as Dictionary
	var host_id: int = _flow.ember_surface_loop_host.get_instance_id()
	if surface.get("state") != &"bound" or not bool(host.get("attached", false)) \
			or int(surface.get("composition_generation", 0)) <= 0 \
			or int(surface.get("host_generation", -1)) != int(host.get("generation", -2)) \
			or int(surface.get("attachment_generation", -1)) != int(host.get("attachment_generation", -2)) \
			or int(runtime.get("run_generation", -1)) != int(host.get("generation", -2)) \
			or int(runtime.get("attachment_generation", -1)) != int(host.get("attachment_generation", -2)) \
			or int(adapter.get("host_instance_id", 0)) != host_id \
			or int(identities.get("host_instance_id", 0)) != host_id \
			or int(identities.get("ship_instance_id", 0)) != _craft_instance_id \
			or int((host.get("identities", {}) as Dictionary).get("ship_instance_id", 0)) != _craft_instance_id:
		return {}
	var generation := int(runtime.get("activity_generation", 0))
	var index := int(route.get("next_checkpoint_index", -1))
	var state := StringName(runtime.get("state", &""))
	var paid := not (runtime.get("committed_reward", {}) as Dictionary).is_empty()
	var objective: StringName = &"ember_relay_tower" if index == 0 else (&"ember_return_beacon" if index == 1 else &"")
	if runtime.get("activity_id") != &"ember_beacon_survey" or route.get("activity_id") != &"ember_beacon_survey" \
			or director.get("activity_id") != &"ember_beacon_survey" or generation <= 0 \
			or generation != int(route.get("activity_generation", -1)) \
			or generation != int(director.get("generation", -1)) \
			or int(route.get("checkpoint_count", -1)) != 2 or int(director.get("checkpoint_count", -1)) != 2 \
			or index < 0 or index > 2 or index != int(director.get("next_checkpoint_index", -1)) \
			or route.get("next_objective_id") != objective or bool(route.get("complete", false)) != (index == 2):
		return {}
	if state == &"active":
		if int(director.get("state", -1)) != CheckpointRouteActivity.State.ACTIVE or index >= 2 or paid:
			return {}
	elif state in [&"awaiting_reward", &"completed"]:
		if int(director.get("state", -1)) != CheckpointRouteActivity.State.COMPLETED or index != 2 \
				or paid != (state == &"completed"):
			return {}
	else:
		return {}
	return {"activity_id": &"ember_beacon_survey", "state": state, "activity_generation": generation,
		"next_checkpoint_index": index, "checkpoint_count": 2, "next_objective_id": objective,
		"reward_committed": paid, "host_generation": host.generation,
		"host_attachment_generation": host.attachment_generation,
		"composition_generation": surface.composition_generation,
		"authority": {"activity": false, "save": false, "reward": false}}


func _ember_survey_packet_is_current(value: Variant, same_journey: bool) -> bool:
	if not value is Dictionary:
		return false
	var survey := value as Dictionary
	var index := int(survey.get("next_checkpoint_index", -1))
	var state := StringName(survey.get("state", &""))
	var paid := bool(survey.get("reward_committed", false))
	var objective: StringName = &"ember_relay_tower" if index == 0 else (&"ember_return_beacon" if index == 1 else &"")
	if survey.get("activity_id") != &"ember_beacon_survey" or int(survey.get("checkpoint_count", -1)) != 2 \
			or index < 0 or index > 2 or survey.get("next_objective_id") != objective \
			or state not in [&"active", &"awaiting_reward", &"completed"] \
			or (state == &"active" and (index == 2 or paid)) \
			or (state != &"active" and (index != 2 or paid != (state == &"completed"))):
		return false
	var previous := (_state.get("ember_survey", {}) as Dictionary) if same_journey else {}
	for key in ["host_generation", "host_attachment_generation", "composition_generation", "activity_generation"]:
		if int(survey.get(key, 0)) <= 0 or int(survey.get(key, 0)) < int(previous.get(key, 0)):
			return false
	if not previous.is_empty() and int(survey.activity_generation) == int(previous.activity_generation):
		if index < int(previous.next_checkpoint_index) or (bool(previous.reward_committed) and not paid):
			return false
	return true


func get_current_ember_survey() -> Dictionary:
	if not is_active() or get_world_id() != WORLD_ID or _state.get("phase") != &"landed" \
			or not _flow._network_session_is_live():
		return {}
	if _flow.network_session.is_server():
		return _capture_current_ember_survey()
	if _flow.network_session.get_instance_id() != _client_session_id \
			or _flow._network_hud_session_epoch != _client_session_epoch:
		return {}
	return (_state.get("ember_survey", {}) as Dictionary).duplicate(true)


func is_surface_arrival() -> bool:
	return ARRIVAL_OWNERS.has(get_world_id())


func _arrival_owner(world_id: StringName) -> RefCounted:
	return _flow.get(ARRIVAL_OWNERS[world_id]) as RefCounted


func _arrival_reason(world_id: StringName, suffix: String) -> StringName:
	return StringName("shared_%s_%s" % [_arrival_owner(world_id).profile.reason_prefix, suffix])


func _world_member(world_id: StringName, index: int) -> Node:
	var pair: Array = WORLD_PAIRS.get(world_id, [])
	return _flow.get(pair[index]) as Node if pair.size() == 2 else null


func _bootstrap() -> PlanetaryStreamingBootstrap:
	return _world_member(StringName(_state.get("world_id", WORLD_ID)), 0) as PlanetaryStreamingBootstrap


func _binding() -> PlanetaryStreamingProductionBinding:
	return _world_member(StringName(_state.get("world_id", WORLD_ID)), 1) as PlanetaryStreamingProductionBinding


func _retire_client_observer() -> void:
	if _client_observer_admitted:
		_flow._planetary_journey.retire_aurora_visit()
	_client_observer_admitted = false


func _surface_arrival_host_is_current() -> bool:
	var craft: HeroShip = _flow.active_ship
	if _home_approach:
		return _home_return_actors_are_current()
	return is_instance_valid(craft) and craft.is_inside_tree() and not craft.is_queued_for_deletion() \
		and not craft.is_destroyed() and craft.get_instance_id() == _craft_instance_id \
		and craft.get_ship_id() == _state.get("ship_id") \
		and _arrival_owner(get_world_id()).get_craft() == craft \
		and _flow._planetary_journey.is_aurora_visit_active() \
		and _flow._planetary_journey.get_visit_world_id() == get_world_id() \
		and ((_flow._shared_planetary_host_eligible() and _pilot_source_ref != null \
			and _pilot_source_ref.get_ref() == craft.get_command_source()) \
			or _arrival_owner(get_world_id()).shared_arrival_cabin_owner_is_current() \
			or _arrival_owner(get_world_id()).restored_surface_host_is_current())


func _before_surface_arrival_tick() -> void:
	if not _home_return_context.is_empty() and not _home_return_actors_are_current():
		cancel(_arrival_reason(get_world_id(), "return_owner_lost"))
		return
	if not _surface_arrival_host_is_current():
		cancel(&"pilot_ownership_lost")
		return
	if not is_preparing():
		return
	if Time.get_ticks_msec() >= _prepare_deadline:
		cancel(&"shared_journey_readiness_timeout")
		return
	var frame := _bootstrap().get_coordinate_frame_for_session()
	if int(_state.get("origin_revision", -1)) != frame.get_generation():
		_ready_peers.clear()
		_publish(true)
	for peer in _flow.network_session.get_admitted_peer_ids():
		if int(_ready_peers.get(peer, -1)) != int(_state.get("origin_revision", -2)):
			return
	# The world's existing coordinator rechecks its real pilot/combat/origin
	# gates; transport readiness never grants a ship movement capability.
	var engaged: Dictionary = _flow._planetary_journey.engage_aurora_cruise(_flow.active_ship, true)
	if not bool(engaged.get("accepted", false)):
		cancel(StringName(engaged.get("reason", &"shared_engage_rejected")))
		return
	_state["phase"] = &"cruising"
	_publish(true)


func _after_surface_arrival_tick() -> void:
	if not _home_return_context.is_empty() and _arrival_owner(get_world_id()).state == &"landed" \
			and not bool(_flow._planetary_journey.get_aurora_visit_snapshot().get("return_active", false)):
		# The existing departure owner can withdraw a return before takeoff.
		# The same retained pad/body authority must still hold before retrying.
		if not _home_return_actors_are_current():
			cancel(_arrival_reason(get_world_id(), "return_owner_lost"))
			return
		_home_return_context.clear()
		_home_return_crew.clear()
	if not _home_return_context.is_empty() and not _arrival_owner(get_world_id()).is_active():
		var visit: Dictionary = _flow._planetary_journey.get_aurora_visit_snapshot()
		if not bool(visit.get("return_handoff_ready", false)) or not _home_return_actors_are_current():
			cancel(_arrival_reason(get_world_id(), "return_handoff_lost"))
			return
		# The existing typed shell receipt ended the expedition. Retain the
		# journey and crew while normal flight/landing owns the last home leg.
		_home_approach = true
		if _home_dock_is_current():
			cancel(_arrival_reason(get_world_id(), "home_docked"))
			return
	if not _home_approach and not _arrival_owner(get_world_id()).is_active():
		cancel(&"shared_landing_owner_retired")
		return
	_ticks += 1
	var next_phase := StringName(_state.get("phase", &""))
	if _home_approach:
		next_phase = &"returning"
	match _arrival_owner(get_world_id()).state:
		&"corridor", &"landing":
			next_phase = &"approaching"
		&"landed", &"surface":
			next_phase = &"landed"
		&"return_cruise":
			next_phase = &"returning"
		&"outbound":
			if not is_preparing():
				next_phase = &"cruising" if bool(_flow.planetary_cruise_binding.get_snapshot().get("engagement_requested", false)) else &"cruise_stopped"
	if next_phase != _state.get("phase"):
		_state["phase"] = next_phase
		_publish(true)
	elif _ticks % PUBLICATION_TICKS == 0:
		_publish(false)


## Each supported world's pad return uses the same visit and pilot authorities.
## Exterior/unconfirmed crew must physically reboard before takeoff; no grant
## here creates a body, moves an actor, or bypasses a survey/reward contract.
func shared_aurora_return_gate_reason() -> StringName:
	return shared_surface_return_gate_reason(AURORA_WORLD_ID)


func shared_surface_return_gate_reason(world_id: StringName) -> StringName:
	if world_id not in [AURORA_WORLD_ID, RIME_WORLD_ID]:
		return &"shared_surface_return_unavailable"
	if not is_active() or get_world_id() != world_id or is_preparing() \
			or int(_state.get("journey_epoch", 0)) != _epoch or _epoch <= 0 \
			or not _home_return_context.is_empty():
		return _arrival_reason(world_id, "return_unavailable")
	if not _surface_arrival_host_is_current() or not _flow._shared_planetary_host_eligible() \
			or not _flow.player.is_seated_at(_flow.active_ship.get_pilot_seat_anchor()) \
			or _flow._transition_busy:
		return _arrival_reason(world_id, "return_requires_host_pilot")
	if not _flow._network_surface_visit_passenger_host_is_current(_flow.active_ship, world_id):
		return _arrival_reason(world_id, "return_requires_current_pad")
	if not _flow._network_ember_passenger_surfaces.is_empty():
		return _arrival_reason(world_id, "return_requires_reboarded_crew")
	var home := _flow.world.get_berth_node(_flow.active_ship.get_home_berth_id()) as ShipBerth
	if not is_instance_valid(home) or not home.is_inside_tree() or home.is_queued_for_deletion():
		return _arrival_reason(world_id, "return_requires_home_berth")
	var crew := _current_cabin_crew()
	return &"" if bool(crew.get("accepted", false)) else _arrival_reason(world_id, "return_requires_confirmed_crew")


func admit_shared_aurora_return() -> void:
	admit_shared_surface_return(AURORA_WORLD_ID)


func admit_shared_surface_return(world_id: StringName) -> bool:
	if not shared_surface_return_gate_reason(world_id).is_empty():
		return false
	var craft: HeroShip = _flow.active_ship
	_pilot_source_ref = weakref(craft.get_command_source())
	var owner := _arrival_owner(world_id)
	var berth := owner.get("_berth") as ShipBerth
	var home := _flow.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
	_home_return_context = {
		"session_id": _flow.network_session.get_instance_id(),
		"session_epoch": _flow._network_hud_session_epoch,
		"journey_epoch": _epoch, "world_id": world_id,
		"player_id": _flow.player.get_instance_id(),
		"scene_id": _bootstrap().get_loaded_instance().get_instance_id(),
		"location_generation": _bootstrap().get_location_generation(),
		"berth_id": berth.get_instance_id(), "surface_token": owner.get("_surface_token"),
		"home_id": home.get_instance_id(), "home_berth_id": home.get_berth_id(),
	}
	_home_return_crew = _current_cabin_crew().crew
	_state["phase"] = &"returning"
	_publish(true)

	return true

func _current_cabin_crew() -> Dictionary:
	var craft: HeroShip = _flow.active_ship
	var frame := craft.get_in_flight_cabin_report().get("frame") as MovingInteriorFrame
	var simulation: NetworkRemoteBodySimulation = _flow.get_network_remote_body_simulation()
	if not is_instance_valid(frame) or not is_instance_valid(simulation):
		return {"accepted": false}
	var crew: Dictionary = {}
	for held: Dictionary in _flow.network_session.get_boarding_snapshot().get("occupancies", []):
		if held.get("ship_id") != get_ship_id() or int(held.get("peer_id", 0)) <= 1:
			continue
		var avatar := StringName(held.get("avatar_id", &""))
		var body := simulation.get_body(avatar) as PlayerController
		var record := simulation.get_body_record(avatar)
		if not _flow.network_session.get_admitted_peer_ids().has(int(held.peer_id)) \
				or held.get("role") != _flow.NETWORK_CABIN_BERTH_ROLE \
				or not is_instance_valid(body) or not body.is_inside_tree() or body.is_queued_for_deletion() \
				or not frame.is_occupant_registered(body) or not body.is_cabin_containment_active() \
				or simulation.is_surface_walking(avatar) \
				or int(record.get("owner_peer_id", 0)) != int(held.peer_id) \
				or record.get("frame_id") != StringName("frame_%s" % get_ship_id()):
			return {"accepted": false}
		crew[avatar] = {"body_id": body.get_instance_id(), "peer_id": held.peer_id,
			"entity_generation": record.entity_generation, "seat_id": held.seat_id,
			"ship_generation": held.ship_generation, "frame_generation": held.frame_generation,
			"seat_generation": held.seat_generation}
	for body: Node3D in frame.get_registered_occupants():
		if NetworkRemoteBodySimulation.is_remote_body(body):
			var identity := NetworkRemoteBodySimulation.get_remote_body_identity(body)
			if not crew.has(identity.get("entity_id")):
				return {"accepted": false}
	return {"accepted": true, "crew": crew}


func _home_return_actors_are_current() -> bool:
	var context := _home_return_context
	var craft: HeroShip = _flow.active_ship
	if context.is_empty() or not _flow._shared_planetary_host_eligible() \
			or get_world_id() != context.world_id or _epoch != int(context.journey_epoch) \
			or _flow.network_session.get_instance_id() != int(context.session_id) \
			or _flow._network_hud_session_epoch != int(context.session_epoch) \
			or craft.get_instance_id() != _craft_instance_id or craft.get_ship_id() != get_ship_id() \
			or _pilot_source_ref == null or not is_instance_valid(_pilot_source_ref.get_ref()) \
			or craft.get_command_source() != _pilot_source_ref.get_ref() \
			or _flow.player.get_instance_id() != int(context.player_id) \
			or not _flow.player.is_seated_at(craft.get_pilot_seat_anchor()):
		return false
	var home := _flow.world.get_berth_node(context.home_berth_id) as ShipBerth
	if not is_instance_valid(home) or home.get_instance_id() != int(context.home_id) \
			or not home.is_inside_tree() or home.is_queued_for_deletion():
		return false
	var crew := _current_cabin_crew()
	if not bool(crew.get("accepted", false)) or crew.crew != _home_return_crew:
		return false
	if not _home_approach and bool(craft.get_telemetry().get("landed", false)):
		var owner := _arrival_owner(StringName(context.world_id))
		var berth_value: Variant = owner.get("_berth")
		if not is_instance_valid(berth_value):
			return false
		var berth := berth_value as ShipBerth
		var scene := _bootstrap().get_loaded_instance()
		return is_instance_valid(berth) and berth.get_instance_id() == int(context.berth_id) \
			and is_instance_valid(scene) and scene.get_instance_id() == int(context.scene_id) \
			and owner.get("_surface") == scene and scene.is_ancestor_of(berth) \
			and _bootstrap().get_location_generation() == int(context.location_generation) \
			and owner.get("_surface_token") == context.surface_token \
			and berth.get_reservation_token(craft) == context.surface_token and berth.get_occupant() == craft
	return true


func _home_dock_is_current() -> bool:
	var craft: HeroShip = _flow.active_ship
	var handoff: Dictionary = _flow._network_landing_handoffs.get(craft.get_ship_id(), {})
	# Physical docking alone does not prove the ordinary authoritative landing
	# published successfully. Only its accepted lifecycle reaches SHUT_DOWN.
	return _flow.phase == GameFlow.Phase.SHUT_DOWN and _flow._return_registered \
		and bool(craft.get_telemetry().get("landed", false)) and not craft.is_landing_active() \
		and craft.get_landing_contract_report().get("phase") == HeroShip.LANDING_PHASE_DOCKED \
		and _flow._ship_owns_exact_occupied_berth(craft, StringName(_home_return_context.home_berth_id)) \
		and handoff.get("state") == &"landed" and handoff.get("target_id") == _home_return_context.home_berth_id \
		and handoff.get("physical_token") == _flow._berth_tokens.get(craft.get_instance_id()) \
		and int(handoff.get("entity_generation", 0)) == int(_flow._network_landing_entities.get(craft.get_ship_id(), -1))


func _live_landed_context(peer_id: int) -> Dictionary:
	if not is_active() or _state.get("phase") != &"landed" or not _restored_surface_session.is_empty() \
			or peer_id <= 1 or not _flow._network_session_is_live() or not _flow.network_session.is_server() \
			or not _flow.network_session.get_admitted_peer_ids().has(peer_id):
		return {}
	var craft: HeroShip = _flow.active_ship
	if not craft is HalyardCrewTransport or craft.get_instance_id() != _craft_instance_id \
			or craft.get_ship_id() != get_ship_id() or not _flow._network_ember_passenger_host_is_current(craft) \
			or craft.is_landing_active() or craft.is_destroyed():
		return {}
	var bootstrap: PlanetaryStreamingBootstrap = _flow._network_passenger_surface_bootstrap(get_world_id())
	var scene: Node3D = bootstrap.get_loaded_instance()
	var frame: MovingInteriorFrame = craft.get_in_flight_cabin_report().get("frame") as MovingInteriorFrame
	if not is_instance_valid(scene) or not scene.is_inside_tree() or scene.is_queued_for_deletion() \
			or not is_instance_valid(frame) or not frame.is_inside_tree() or frame.get_moving_frame() != craft:
		return {}
	var generation := int((_flow.network_session.get("_peer_generations") as Dictionary).get(peer_id, 0))
	if generation <= 0:
		return {}
	var context := {"session_id": _flow.network_session.get_instance_id(), "session_epoch": _flow._network_hud_session_epoch,
		"migration": _flow.network_session.get_migration_snapshot(), "peer_generation": generation,
		"journey_epoch": _epoch, "world_id": get_world_id(), "ship_id": get_ship_id(),
		"craft_id": craft.get_instance_id(), "scene_id": scene.get_instance_id(), "frame_id": frame.get_instance_id(),
		"location_generation": bootstrap.get_location_generation(), "origin_revision": int(_state.get("origin_revision", -1))}
	if get_world_id() == WORLD_ID:
		context["landing_generation"] = _flow.ember_surface_loop_host.get_generation()
		context["attachment_generation"] = _flow.ember_surface_loop_host.get_attachment_generation()
		context["surface_token"] = _flow.ember_surface_loop_host.get("_berth_token")
		var berth: Node = _flow.ember_surface_loop_host.get("_berth")
		context["berth_id"] = berth.get_instance_id()
	else:
		context["surface_token"] = _arrival_owner(get_world_id()).get("_surface_token")
		var berth: Node = _arrival_owner(get_world_id()).get("_berth")
		context["berth_id"] = berth.get_instance_id()
	return context


## Scoped only to this synchronous explicit request and its ordinary ledger
## finalization. Generic BOARD and retained exterior return cannot borrow it.
func live_landed_cabin_admission_is_current(peer_id: int, request: Dictionary,
		confirmed: Dictionary = {}, body_created: bool = false) -> bool:
	if _live_crew_ticket.is_empty() or int(_live_crew_ticket.get("peer_id", 0)) != peer_id \
			or _live_crew_ticket.get("context") != _live_landed_context(peer_id):
		return false
	var expected := _live_crew_ticket.request as Dictionary
	for key in ["peer_id", "avatar_id", "ship_id", "ship_generation", "frame_id", "frame_generation",
		"seat_id", "seat_generation", "role"]:
		if request.get(key) != expected.get(key):
			return false
	if request.get("action") != NetworkBoardingIntent.ACTION_BOARD:
		return false
	var avatar := StringName(expected.avatar_id)
	var simulation: NetworkRemoteBodySimulation = _flow.get_network_remote_body_simulation()
	if _flow._network_ember_passenger_surfaces.has(avatar) or not is_instance_valid(simulation) \
			or simulation.get("_session") != _flow.network_session:
		return false
	if body_created:
		return _flow._network_boarded_body_is_current(peer_id, avatar, _flow.active_ship)
	if simulation.has_body(avatar):
		return false
	for occupancy: Dictionary in _flow.network_session.get_boarding_snapshot().get("occupancies", []):
		if int(occupancy.get("peer_id", 0)) == peer_id or occupancy.get("avatar_id") == avatar:
			if confirmed.is_empty() or occupancy != confirmed:
				return false
	return _flow._network_landed_crew_berth_is_safe(_flow.active_ship, StringName(expected.seat_id))


func _consume_live_landed_crew_request(peer_id: int, payload: Dictionary) -> void:
	if not _flow.network_session.is_server() or not _flow.network_session.get_admitted_peer_ids().has(peer_id):
		return
	# Even a refusal has the ordinary pending-request answer and visible reason.
	if not payload.get("sequence") is int or not payload.get("client_tick") is int:
		return
	var request: Dictionary = NetworkBoardingIntent.create(peer_id, _flow.network_client_boarding_avatar_id(peer_id),
		get_ship_id(), 1, StringName("frame_%s" % get_ship_id()), 1,
		_flow.network_cabin_berth_seat_id(get_ship_id(), 1), 1, _flow.NETWORK_CABIN_BERTH_ROLE,
		int(payload.get("sequence", -1)), int(payload.get("client_tick", -1)), NetworkBoardingIntent.ACTION_BOARD).to_dictionary()
	var context := _live_landed_context(peer_id)
	var eligible: bool = not context.is_empty() and payload.get("journey_epoch") == _epoch \
		and payload.get("world_id") == get_world_id() and payload.get("ship_id") == get_ship_id() \
		and payload.get("origin_revision") == _state.get("origin_revision") \
		and int(_live_crew_admissions.get(peer_id, 0)) != int(context.get("peer_generation", 0))
	var refusal: StringName = &"landed_crew_unavailable"
	if not context.is_empty():
		refusal = &"landed_crew_context_retired"
		if int(_live_crew_admissions.get(peer_id, 0)) == int(context.peer_generation):
			refusal = &"landed_crew_already_admitted"
	var chosen: Dictionary = {}
	if eligible:
		refusal = &"landed_crew_no_safe_berth"
		var ledger: Dictionary = _flow.network_session.get_boarding_snapshot()
		for occupancy: Dictionary in ledger.get("occupancies", []):
			if int(occupancy.get("peer_id", 0)) == peer_id or occupancy.get("avatar_id") == request.avatar_id:
				eligible = false
				refusal = &"avatar_already_occupied"
		if eligible:
			for seat: Dictionary in ledger.get("seats", []):
				if seat.get("ship_id") != get_ship_id() or seat.get("role") != _flow.NETWORK_CABIN_BERTH_ROLE:
					continue
				var occupied := false
				for held: Dictionary in ledger.get("occupancies", []):
					occupied = occupied or held.get("seat_id") == seat.get("seat_id")
				if not occupied and _flow._network_landed_crew_berth_is_safe(_flow.active_ship, StringName(seat.seat_id)):
					chosen = seat
					break
	if not chosen.is_empty():
		for key in ["ship_generation", "frame_id", "frame_generation", "seat_id", "seat_generation"]:
			request[key] = chosen[key]
		_live_crew_ticket = {"peer_id": peer_id, "context": context, "request": request.duplicate(true)}
	_flow.network_session.process_authenticated_boarding_intent(peer_id, request,
		refusal if chosen.is_empty() else &"")
	if not chosen.is_empty() and _flow._network_boarded_body_is_current(peer_id, StringName(request.avatar_id), _flow.active_ship):
		_live_crew_admissions[peer_id] = int(context.peer_generation)
	_live_crew_ticket.clear()
