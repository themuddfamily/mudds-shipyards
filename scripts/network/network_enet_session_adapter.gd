class_name NetworkEnetSessionAdapter
extends Node

## Production transport bridge for the detached authoritative session seams.
##
## This node owns only process transport and packet routing. Admission, peer
## generations, disconnect cleanup, and snapshot ordering remain owned by
## NetworkSnapshotLifecycleAdapter; the server is the only side allowed to
## publish a snapshot. GameFlow and scene replicas can compose this node later
## without taking ownership of transport or lifecycle policy themselves.

const LifecycleAdapter := preload("res://scripts/network/network_snapshot_lifecycle_adapter.gd")
const TransportSecurity := preload("res://scripts/network/network_transport_security.gd")
const MovementIntent := preload("res://scripts/network/network_movement_intent.gd")
const MovementAuthority := preload("res://scripts/network/network_movement_authority.gd")
const BoardingAuthority := preload("res://scripts/network/network_boarding_authority.gd")
const ProjectileAuthority := preload("res://scripts/network/network_projectile_authority.gd")
const LandingAuthority := preload("res://scripts/network/network_landing_authority.gd")
const LandingIntent := preload("res://scripts/network/network_landing_intent.gd")
const DamageRespawnIntegration := preload("res://scripts/network/network_damage_respawn_integration.gd")
const MovingInteriorAuthority := preload("res://scripts/network/network_moving_interior_authority.gd")
const ShipOwnershipAuthority := preload("res://scripts/network/network_ship_ownership_authority.gd")
const SeatAuthority := preload("res://scripts/network/network_seat_authority.gd")
const CrewRoleAuthority := preload("res://scripts/network/network_crew_role_authority.gd")
const CrewCommandAuthority := preload("res://scripts/network/network_crew_command_authority.gd")
const SessionMigration := preload("res://scripts/network/network_session_migration.gd")
const SessionHandshake := preload("res://scripts/network/network_session_handshake.gd")
const PredictionGuard := preload("res://scripts/network/network_prediction_correction_guard.gd")
const ServerBrowser := preload("res://scripts/network/network_server_browser.gd")
const EndpointValidator := preload("res://scripts/network/network_endpoint_validator.gd")
const SnapshotJitterBuffer := preload("res://scripts/network/network_snapshot_jitter_buffer.gd")
const ReplicationInterest := preload("res://scripts/network/network_replication_interest.gd")
const SnapshotDeltaCodec := preload("res://scripts/network/network_snapshot_delta_codec.gd")
const SnapshotFragmenter := preload("res://scripts/network/network_snapshot_fragmenter.gd")
const CrewSnapshotCodec := preload("res://scripts/network/network_crew_snapshot_codec.gd")
const MovingInteriorRelationship := preload("res://scripts/network/moving_interior_relationship.gd")
const MovingInteriorRelationshipStream := preload("res://scripts/network/moving_interior_relationship_stream.gd")
const MovingInteriorReplica := preload("res://scripts/network/network_moving_interior_replica.gd")
const MovingInteriorReplicaBinding := preload("res://scripts/network/network_moving_interior_replica_binding.gd")
const RemoteShipCommandSource := preload("res://scripts/network/network_remote_ship_command_source.gd")

signal session_started(mode: StringName)
signal session_stopped(reason: StringName)
signal peer_admitted(peer_id: int, receipt: Dictionary)
signal peer_disconnected(peer_id: int, receipt: Dictionary)
signal peer_keepalive_timeout(peer_id: int, receipt: Dictionary)
signal snapshot_published(packet: Dictionary)
signal snapshot_applied(result: Dictionary)
signal transport_rejected(status: StringName)
signal movement_intent_result(result: Dictionary)
signal boarding_intent_result(result: Dictionary)
signal projectile_intent_result(result: Dictionary)
signal projectile_replica_result(result: Dictionary)
signal projectile_replica_packet(packet: Dictionary, result: Dictionary)
signal landing_intent_result(result: Dictionary)
signal damage_respawn_result(result: Dictionary)
signal moving_interior_result(result: Dictionary)
signal ship_ownership_result(result: Dictionary)
signal seat_occupancy_result(result: Dictionary)
signal navigator_request_result_received(packet: Dictionary)
signal engineer_intent_requested(peer_id: int, payload: Dictionary)
signal engineer_snapshot_received(snapshot: Dictionary)
signal gunner_intent_requested(peer_id: int, payload: Dictionary)
signal gunner_snapshot_received(snapshot: Dictionary)
signal planetary_journey_state_received(snapshot: Dictionary)
signal planetary_journey_ready_received(peer_id: int, payload: Dictionary)

var _planetary_journey_revision := 0

signal crew_role_result(result: Dictionary)
signal crew_command_result(result: Dictionary)
signal crew_snapshot_published(snapshot: Dictionary)
signal crew_snapshot_applied(result: Dictionary)
signal cargo_manifest_result(result: Dictionary)
signal migration_preparing
signal migration_result(result: Dictionary)
signal prediction_correction_result(result: Dictionary)
signal server_browser_result(result: Dictionary)

const DEFAULT_PORT := 27101
const DEFAULT_MAX_CLIENTS := 8
const AUTHORITY_PEER_ID := 1
const NETWORK_PROTOCOL_VERSION := 1
const NETWORK_BUILD_VERSION := 1
const MAX_SECURE_PACKETS_PER_WINDOW := 32
const SECURE_WINDOW_MILLISECONDS := 1000
const RECONNECT_BACKOFF_BASE_MILLISECONDS := 250
const RECONNECT_BACKOFF_MAX_MILLISECONDS := 5000
const RECONNECT_BACKOFF_MAX_ATTEMPTS := 6
const HANDSHAKE_DEFAULT_TIMEOUT_MILLISECONDS := 5000
const HANDSHAKE_MAX_TIMEOUT_MILLISECONDS := 30000
const KEEPALIVE_DEFAULT_TIMEOUT_MILLISECONDS := 10000
const KEEPALIVE_MAX_TIMEOUT_MILLISECONDS := 60000
const MAX_PRESENTATION_ENTITIES := 256
const MAX_MOVING_INTERIOR_PACKET_BYTES := 12000
const MAX_PROJECTILE_REPLICATION_PACKET_BYTES := 6000
const PROJECTILE_BUDGET_WINDOW_TICKS := 10
const PROJECTILE_MAX_SNAPSHOTS_PER_WINDOW := 16
const PROJECTILE_MAX_BYTES_PER_WINDOW := 24000
const PROJECTILE_CANONICAL_MAX_RECORDS := 256
const PROJECTILE_TOMBSTONE_RETENTION_TICKS := 120
## Retired projectile ids a client keeps fenced. The projectile channel is
## reliable and ordered and the host drops a retired id's coalesced packets, so
## nothing for an id arrives after its terminal except a genuinely new
## generation; the ring only has to outlast in-flight duplicates.
const PROJECTILE_REPLICA_TOMBSTONE_LIMIT := 128
const MOVING_INTERIOR_BUDGET_WINDOW_TICKS := 10
const MOVING_INTERIOR_MAX_SNAPSHOTS_PER_WINDOW := 8
const MOVING_INTERIOR_MAX_BYTES_PER_WINDOW := 24000
## The production boarding ledger's tick window, in authority physics ticks.
## The authority advances its tick every physics tick (60 Hz), and a client
## stamps its request with its estimate of that tick -- the last tick it heard
## plus the physics frames since -- so a request arrives roughly one round trip
## behind the authority. Three seconds behind covers the 350 ms + jitter
## latency profile and a 1.5 s delivery stall with margin; anything older is a
## request made before a gap the requester never saw and is refused by name
## (`client_tick_too_old`). Half a second ahead absorbs a host whose physics ran
## briefly slower than the client's; a tick further ahead than that was never
## heard from this host (`client_tick_too_far_ahead`).
const BOARDING_MAX_TICK_BEHIND := 180
const BOARDING_MAX_TICK_AHEAD := 30

## Publication priority for one moving-interior relationship, and the whole of
## the rule the per-recipient budget applies to it.
##
## The budget above coalesces: past 8 snapshots in a 10-tick window a further
## snapshot is parked as this recipient's newest pending pose for that entity
## and sent when the window rolls. For a crew member walking the aisle that is
## exactly right — the pose they are parked at is stale by a few ticks and then
## replaced. For an occupant the authority has *secured* into a seat or a bunk
## it is wrong: that snapshot is not one of a stream, it is the statement that
## the pilot is now in the pilot seat, and a busy cabin that coalesces it leaves
## the pilot drawn standing in mid-cabin on every other client until they get up
## again. `CRITICAL` is therefore reserved for exactly that — a seat or bunk
## pose, published by `GameFlow` from `NetworkMovingInteriorRelationship`'s own
## `is_secured_occupancy()` — and it buys one thing only: the snapshot is sent
## in the window it was published in instead of being parked. It never raises
## the byte ceiling, never bypasses the packet-size limit, and grants no
## authority; a flood of critical snapshots is a flood of ordinary packets.
const MOVING_INTERIOR_PRIORITY_NORMAL := 0
const MOVING_INTERIOR_PRIORITY_CRITICAL := 1
## How often the publisher re-states a secured occupant whose pose has not
## changed. The transition is published at once; between transitions the seat
## pose is skipped and re-sent only on this cadence. It is the client ordering
## buffer's own gap limit, so a cabin whose only occupant is a seated pilot is
## a quiet stream and never a stall to re-baseline.
const MOVING_INTERIOR_SECURED_KEEPALIVE_TICKS := SnapshotJitterBuffer.MAX_TICK_GAP
## The authoritative moving-interior publication rate. A relationship carries a
## `server_tick`, but `NetworkMovingInteriorReplica` interpolates and
## extrapolates on a wall-clock seconds axis, so the tick is converted once, at
## the single seam that records an arrival
## (`_present_moving_interior_relationship()`), and every caller-facing sample
## time is therefore real seconds. Before this conversion the replica was fed
## raw tick numbers while its constants were named seconds, which made
## `_max_extrapolation_seconds = 0.25` behave as 0.25 *ticks* of a velocity
## published in metres per *second* — self-consistent only by accident, and
## unusable by a presenter sampling on a render clock.
const MOVING_INTERIOR_SERVER_TICK_RATE_HZ := 60.0
const MOVING_INTERIOR_SERVER_TICK_SECONDS := 1.0 / MOVING_INTERIOR_SERVER_TICK_RATE_HZ
const DAMAGE_PRESENTATION_STATES := [
	&"active", &"healthy", &"damaged", &"destroyed", &"recovering",
	&"recovery_ready", &"ready", &"respawn_pending", &"respawning",
	# Existing station-defense publications remain valid standalone records;
	# their canonical cache form is normalized by _canonical_damage_state().
	&"active_wave", &"critical",
]
const DAMAGE_COMPONENT_FLOAT_FIELDS := [
	&"maximum_health", &"engine_power", &"weapon_power", &"targeting_power",
]
const DAMAGE_COMPONENT_BOOL_FIELDS := [
	&"engine_disabled", &"weapon_disabled", &"targeting_disabled",
]
const REPAIR_PRESENTATION_STATES := [&"started", &"progress", &"completed", &"aborted"]

var _peer: ENetMultiplayerPeer
var _native_peer_links: Dictionary = {}
var _lifecycle
var _transport
var _movement
var _remote_ship_commands
var _remote_pilot_replica: Dictionary = {}
var _boarding
var _projectile
var _landing
var _damage_respawn
var _moving_interior
var _ship_ownership
var _seat_authority
var _crew_roles
var _crew_commands
var _migration
var _prediction
var _server_browser
var _snapshot_jitter
var _moving_jitter
var _replication_interest
var _snapshot_delta_encoder
var _snapshot_delta_decoder
var _snapshot_fragmenter
var _crew_snapshot_codec
var _crew_snapshot_fragmenter
var _crew_snapshot_revision := 0
var _cargo_manifest_revision := 0
var _cargo_manifest_replica_revision := 0
var _cargo_manifest_replica_generation := 0
var _cargo_manifest_terminal_generation := 0
var _crew_replica_snapshot: Dictionary = {}
var _engineer_snapshot_revision := 0
var _engineer_replica_snapshot: Dictionary = {}
var _gunner_snapshot_revision := 0
var _gunner_replica_snapshot: Dictionary = {}
var _passenger_snapshot_revision := 0
var _passenger_replica_snapshot: Dictionary = {}
var _moving_replica_samples: Dictionary = {}
var _moving_relationship_stream
var _moving_replica
var _moving_replica_binding
var _moving_replica_binding_ids: Dictionary = {}
var _moving_snapshot_revision := 0
var _moving_resync_revision := 0
var _moving_recipient_budgets: Dictionary = {}
var _moving_recipient_entities: Dictionary = {}
var _moving_recipient_pending: Dictionary = {}
var _moving_recipient_revisions: Dictionary = {}
## Test-only transport shim for the moving-interior relationship stream. In
## production this stays unset and every relationship packet goes straight to
## the authority RPC below, so the only cost is one `Callable.is_null()` per
## published packet. A latency harness installs a Callable that receives
## `(peer_id, wire)`, holds/re-orders/drops the packet, and hands each survivor
## back through `deliver_moving_interior_wire_packet()`. The hook can only
## delay what the server already decided to send: it is not an authority seam
## and no other stream is routed through it.
var _moving_interior_transport_hook := Callable()
## Counts the times a delivery stall longer than the ordering window forced the
## per-recipient moving cursor to re-baseline. Observation only.
var _moving_stall_rebaselines := 0
## Authoritative-snapshot baselines re-adopted after a gap the jitter window
## could never fill. See `_broadcast_snapshot_fragment()`.
var _snapshot_rebaselines := 0
var _projectile_jitter
var _projectile_replica_samples: Dictionary = {}
var _projectile_snapshot_revision := 0
var _projectile_recipient_budgets: Dictionary = {}
var _projectile_recipient_pending: Dictionary = {}
var _projectile_published_generations: Dictionary = {}
var _projectile_replica_generations: Dictionary = {}
var _projectile_replica_ticks: Dictionary = {}
var _projectile_replica_packet_revisions: Dictionary = {}
var _projectile_replica_terminal_generations: Dictionary = {}
## Insertion-ordered set of retired ids, oldest first. See
## `PROJECTILE_REPLICA_TOMBSTONE_LIMIT`.
var _projectile_replica_tombstones: Dictionary = {}
var _projectile_replica_revision := 0
var _projectile_replica_migration_generation := 1
var _canonical_projectile_revision := 0
var _projectile_authoritative_records: Dictionary = {}
var _landing_jitter
var _landing_replica_samples: Dictionary = {}
var _landing_snapshot_revision := 0
var _landing_authoritative_records: Dictionary = {}
var _damage_jitter
var _damage_replica_samples: Dictionary = {}
var _damage_snapshot_revision := 0
var _damage_authoritative_records: Dictionary = {}
var _boarding_jitter
var _boarding_replica_samples: Dictionary = {}
var _boarding_snapshot_revision := 0
var _canonical_ownership_revision := 0
var _canonical_boarding_revision := 0
var _ownership_authoritative_records: Dictionary = {}
var _boarding_authoritative_records: Dictionary = {}
var _ownership_transition_states: Dictionary = {}
var _boarding_transition_states: Dictionary = {}
## Client-side replica of the authority's answer to this peer's *own*
## boarding intents. The ledger stays on the server; a client keeps only the
## last answer it was handed plus the ledger tick that answer was stamped
## with, which is what lets its next request land inside the authority's
## bounded tick window instead of guessing.
var _boarding_intent_result_replica: Dictionary = {}
var _boarding_result_server_tick := 0
var _boarding_answer_revision := 0
## Production GameFlow supplies physical exterior-departure safety. This
## callback owns no seats; the existing ledger still validates every intent.
var _boarding_departure_guard: Callable
var _boarding_result_finalizer: Callable
## The engine physics frame on which this client last heard the ledger tick
## (from admission, a boarding answer or a validated piloted-craft sample), or -1
## before it has heard
## one. The authority advances its tick once per physics tick, so the heard
## tick plus the physics frames since is the client's estimate of "now" on the
## host -- behind it by the one-way latency, which the ledger's window absorbs.
var _boarding_heard_physics_frame := -1
var _migration_jitter
var _migration_replica_generation := 0
var _migration_replica_samples: Dictionary = {}
var _interest_jitter
var _interest_replica_samples: Dictionary = {}
var _interest_retired_revisions: Dictionary = {}
var _presentation_evictions := 0
var _is_server := false
var _configured := false
var _peer_generations: Dictionary = {}
var _migration_captured_peers: Dictionary = {}
var _peer_admission_epoch := 0
var _peer_keepalive_deadlines: Dictionary = {}
var _keepalive_timeout_milliseconds := KEEPALIVE_DEFAULT_TIMEOUT_MILLISECONDS
var _projectile_sources: Dictionary = {}
var _landing_entities: Dictionary = {}
var _damage_entities: Dictionary = {}
var _moving_occupants: Dictionary = {}
var _seat_moving_relationships: Dictionary = {}
var _last_result: Dictionary = {}
var _server_offer: Dictionary = {}
var _bound_port := 0
var _session_max_clients := DEFAULT_MAX_CLIENTS
var _hosted_directory_entries: Array = []
var _hosted_directory_generation := 0
var _hosted_directory_tick := 0
var _latest_snapshot_revision := 0
var _prediction_entities: Dictionary = {}
var _next_peer_generation := 1
var _replication_budget_counters: Dictionary = {}
var _secure_sequences: Dictionary = {}
var _security_strikes: Dictionary = {}
var _secure_window_started := 0
var _secure_window_counts: Dictionary = {}
var _reconnect_attempts := 0
var _reconnect_next_allowed_milliseconds := 0
var _session_end_reason: Dictionary = {
	"reason": &"unknown",
	"peer_generation": 0,
	"migration_generation": 0,
	"sequence": 0,
}
var _handshake_deadline: Dictionary = {
	"active": false,
	"deadline_milliseconds": 0,
	"peer_generation": 0,
	"migration_generation": 0,
	"timeout_milliseconds": HANDSHAKE_DEFAULT_TIMEOUT_MILLISECONDS,
}
var _next_join_intent_sequence := 1
var _last_join_intent_sequence := 0
var _handshake_protocol_version := NETWORK_PROTOCOL_VERSION
var _handshake_package_generation := NETWORK_BUILD_VERSION
## The live join has no authoritative generations until a validated offer.
## Pin its clock to the native peer instead of using the detached handshake API.
var _pending_join_peer: ENetMultiplayerPeer
var _pending_join_deadline_milliseconds := 0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	_lifecycle = LifecycleAdapter.new(AUTHORITY_PEER_ID)
	_transport = TransportSecurity.new(AUTHORITY_PEER_ID)
	_movement = MovementAuthority.new(AUTHORITY_PEER_ID)
	_remote_ship_commands = RemoteShipCommandSource.new()
	_boarding = BoardingAuthority.new(
		AUTHORITY_PEER_ID, BOARDING_MAX_TICK_BEHIND, BOARDING_MAX_TICK_AHEAD
	)
	_projectile = ProjectileAuthority.new(AUTHORITY_PEER_ID)
	_landing = LandingAuthority.new(AUTHORITY_PEER_ID)
	_damage_respawn = DamageRespawnIntegration.new(AUTHORITY_PEER_ID)
	_moving_interior = MovingInteriorAuthority.new(AUTHORITY_PEER_ID)
	_moving_relationship_stream = MovingInteriorRelationshipStream.new(AUTHORITY_PEER_ID, 2)
	_moving_replica = MovingInteriorReplica.new(AUTHORITY_PEER_ID, 2, 0.0, 0.25, 8.0)
	_moving_replica_binding = MovingInteriorReplicaBinding.new(8.0)
	_ship_ownership = ShipOwnershipAuthority.new(AUTHORITY_PEER_ID)
	_seat_authority = SeatAuthority.new(AUTHORITY_PEER_ID)
	_crew_roles = CrewRoleAuthority.new(_seat_authority, AUTHORITY_PEER_ID)
	_crew_commands = CrewCommandAuthority.new(_crew_roles, AUTHORITY_PEER_ID)
	_migration = SessionMigration.new(AUTHORITY_PEER_ID)
	_prediction = PredictionGuard.new(AUTHORITY_PEER_ID)
	_server_browser = ServerBrowser.new(AUTHORITY_PEER_ID)
	_snapshot_jitter = SnapshotJitterBuffer.new()
	_moving_jitter = SnapshotJitterBuffer.new()
	_replication_interest = ReplicationInterest.new(AUTHORITY_PEER_ID)
	_snapshot_delta_encoder = SnapshotDeltaCodec.new()
	_snapshot_delta_decoder = SnapshotDeltaCodec.new()
	_snapshot_fragmenter = SnapshotFragmenter.new()
	_crew_snapshot_codec = CrewSnapshotCodec.new()
	_crew_snapshot_fragmenter = SnapshotFragmenter.new()
	_projectile_jitter = SnapshotJitterBuffer.new()
	_landing_jitter = SnapshotJitterBuffer.new()
	_damage_jitter = SnapshotJitterBuffer.new()
	_boarding_jitter = SnapshotJitterBuffer.new()
	_migration_jitter = SnapshotJitterBuffer.new()
	_interest_jitter = SnapshotJitterBuffer.new()
	_last_result = {"accepted": false, "status": &"uninitialized"}


func _process(_delta: float) -> void:
	_expire_pending_join_if_due()


func _exit_tree() -> void:
	_retire_pending_join()


func _retire_pending_join() -> void:
	_pending_join_peer = null
	_pending_join_deadline_milliseconds = 0
	set_process(false)


func _expire_pending_join_if_due() -> bool:
	if _pending_join_peer == null:
		return false
	if not _configured or _is_server or _peer != _pending_join_peer:
		_retire_pending_join()
		return false
	if Time.get_ticks_msec() < _pending_join_deadline_milliseconds:
		return false
	# Retire before shutdown can notify callers and synchronously start a retry.
	_retire_pending_join()
	shutdown(&"connection_timeout")
	return true


func host(port: int = DEFAULT_PORT, max_clients: int = DEFAULT_MAX_CLIENTS) -> Dictionary:
	if _configured:
		return _remember(_result(false, &"already_started"))
	_retire_pending_join()
	_peer = ENetMultiplayerPeer.new()
	var status := _peer.create_server(maxi(1, port), maxi(1, max_clients))
	if status != OK:
		_peer = null
		return _remember(_result(false, &"listen_failed", {"error": status}))
	_is_server = true
	_session_max_clients = maxi(1, max_clients)
	_configure_multiplayer()
	_reset_session_end_reason()
	_reset_handshake_deadline()
	_next_join_intent_sequence = 1
	_last_join_intent_sequence = 0
	session_started.emit(&"server")
	_bound_port = maxi(1, port)
	return _remember(_result(true, &"server_started", {"port": _bound_port, "capacity": get_session_capacity_snapshot()}))


func join(address: String = "127.0.0.1", port: int = DEFAULT_PORT) -> Dictionary:
	if _configured:
		return _remember(_result(false, &"already_started"))
	_retire_pending_join()
	var endpoint := EndpointValidator.normalize_direct_connect_endpoint(address, port)
	if not bool(endpoint.get("accepted", false)):
		return _remember(_result(
			false,
			StringName(endpoint.get("status", &"invalid_address")),
			{"message": str(endpoint.get("message", "Invalid direct-connect endpoint."))}
		))
	var normalized_address := str(endpoint.get("address", ""))
	var normalized_port := int(endpoint.get("port", 0))
	_peer = ENetMultiplayerPeer.new()
	var status := _peer.create_client(normalized_address, normalized_port)
	if status != OK:
		_peer = null
		return _remember(_result(false, &"connect_failed", {"error": status}))
	var started_at := Time.get_ticks_msec()
	_is_server = false
	_session_max_clients = 0
	_configure_multiplayer()
	_reset_session_end_reason()
	_reset_handshake_deadline()
	_next_join_intent_sequence = 1
	_last_join_intent_sequence = 0
	_pending_join_peer = _peer
	_pending_join_deadline_milliseconds = started_at + HANDSHAKE_DEFAULT_TIMEOUT_MILLISECONDS
	set_process(true)
	session_started.emit(&"client")
	_bound_port = normalized_port
	return _remember(_result(true, &"client_started", {"address": normalized_address, "port": _bound_port}))


func configure_handshake_versions(protocol_version: int, package_generation: int) -> Dictionary:
	if protocol_version <= 0 or package_generation <= 0:
		return _remember(_result(false, &"invalid_handshake_versions"))
	_handshake_protocol_version = protocol_version
	_handshake_package_generation = package_generation
	return _remember(_result(true, &"handshake_versions_configured"))


func consume_direct_connect_intent(intent: Dictionary) -> Dictionary:
	var endpoint := EndpointValidator.normalize_direct_connect_endpoint(
		intent.get("address", ""), intent.get("port", null)
	)
	var protocol_version := int(intent.get("protocol_version", NETWORK_PROTOCOL_VERSION))
	var package_generation := int(intent.get("package_generation", NETWORK_BUILD_VERSION))
	if not bool(endpoint.get("accepted", false)):
		return _remember(_result(
			false,
			StringName(endpoint.get("status", &"invalid_address")),
			{"message": str(endpoint.get("message", "Invalid direct-connect endpoint."))}
		))
	if protocol_version != NETWORK_PROTOCOL_VERSION or package_generation != NETWORK_BUILD_VERSION:
		return _remember(_result(false, &"direct_connect_protocol_mismatch"))
	return join(str(endpoint.get("address", "")), int(endpoint.get("port", 0)))


func cancel_direct_connect() -> Dictionary:
	return shutdown(&"manual_cancel")


func shutdown(reason: StringName = &"requested") -> Dictionary:
	_retire_pending_join()
	_boarding_departure_guard = Callable()
	_boarding_result_finalizer = Callable()
	if not _configured:
		return _remember(_result(false, &"not_started"))
	if _is_server:
		for peer_id_variant in _peer_generations.keys():
			var peer_id := int(peer_id_variant)
			var generation := int(_peer_generations.get(peer_id, 0))
			if generation > 0:
				_lifecycle.disconnect_peer(AUTHORITY_PEER_ID, peer_id, generation)
			_boarding.release_peer(AUTHORITY_PEER_ID, peer_id)
			for source_id_variant in _projectile_sources.keys():
				var source_id := StringName(source_id_variant)
				var source := _projectile_sources[source_id] as Dictionary
				if int(source.get("owner_peer_id", 0)) == peer_id:
					_projectile.retire_source(
						AUTHORITY_PEER_ID, source_id, int(source.get("source_generation", 0))
					)
					_projectile_sources.erase(source_id)
			for entity_id_variant in _landing_entities.keys():
				var entity_id := StringName(entity_id_variant)
				var entity := _landing_entities[entity_id] as Dictionary
				if int(entity.get("owner_peer_id", 0)) == peer_id:
					_landing.retire_entity(
						AUTHORITY_PEER_ID, entity_id, int(entity.get("entity_generation", 0))
					)
					_landing_entities.erase(entity_id)
			for damage_id_variant in _damage_entities.keys():
				var damage_id := StringName(damage_id_variant)
				var damage_entity := _damage_entities[damage_id] as Dictionary
				if int(damage_entity.get("owner_peer_id", 0)) == peer_id:
					_damage_respawn.retire_entity(
						AUTHORITY_PEER_ID, damage_id, int(damage_entity.get("entity_generation", 0))
					)
					_damage_entities.erase(damage_id)
			if _moving_occupants.has(peer_id):
				_moving_interior.release_peer(AUTHORITY_PEER_ID, peer_id)
				_moving_occupants.erase(peer_id)
			_ship_ownership.release_peer(AUTHORITY_PEER_ID, peer_id)
			_seat_authority.release_peer(AUTHORITY_PEER_ID, peer_id)
			_movement.release_peer(AUTHORITY_PEER_ID, peer_id)
			_migration.disconnect_peer(AUTHORITY_PEER_ID, peer_id, int(_peer_generations.get(peer_id, 0)))
			_crew_commands.release_peer(AUTHORITY_PEER_ID, peer_id, int(_peer_generations.get(peer_id, 0)))
			_security_strikes.erase(peer_id)
			_secure_window_counts.erase(peer_id)
			for prediction_id_variant in _prediction_entities.keys():
				var prediction_id := StringName(prediction_id_variant)
				var prediction_entity := _prediction_entities[prediction_id] as Dictionary
				if int(prediction_entity.get("owner_peer_id", 0)) == peer_id:
					_prediction.retire_entity(
						AUTHORITY_PEER_ID, prediction_id, int(prediction_entity.get("entity_generation", 0))
					)
					_prediction_entities.erase(prediction_id)
	# Authority-owned production sources are not associated with a remote peer,
	# so the peer loop above cannot retire them. Close every remaining source
	# before the adapter drops server mode; otherwise a later host session could
	# inherit its generation and accepted intent sequence.
	for source_id_variant in _projectile_sources.keys():
		var source_id := StringName(source_id_variant)
		var source := _projectile_sources[source_id] as Dictionary
		_projectile.retire_source(
			AUTHORITY_PEER_ID, source_id, int(source.get("source_generation", 0))
		)
	_projectile_sources.clear()
	if _peer != null:
		_peer.close()
		_peer = null
	if multiplayer != null:
		# A stopped session is the same situation as no session at all, so the
		# API goes back to the peer a fresh `SceneMultiplayer` carries rather than
		# to none at all. `get_unique_id()` then answers 1 offline, the way it
		# does before anyone ever hosts; leaving it peerless makes every caller
		# that asks it each frame — `ShipCommandSource.get_local_peer_id()` and
		# `MovingInteriorFrame._can_simulate_occupant()` both do — take an engine
		# error instead of an answer for the rest of the process.
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_configured = false
	_is_server = false
	_peer_generations.clear()
	_native_peer_links.clear()
	_migration_captured_peers.clear()
	_peer_admission_epoch += 1
	_seat_moving_relationships.clear()
	_moving_recipient_budgets.clear()
	_moving_recipient_entities.clear()
	_moving_recipient_pending.clear()
	_moving_recipient_revisions.clear()
	_projectile_snapshot_revision = 0
	_projectile_recipient_budgets.clear()
	_projectile_recipient_pending.clear()
	_projectile_published_generations.clear()
	_reset_projectile_replica_state(1)
	_canonical_projectile_revision = 0
	_projectile_authoritative_records.clear()
	_landing_snapshot_revision = 0
	_landing_authoritative_records.clear()
	_damage_snapshot_revision = 0
	_damage_authoritative_records.clear()
	_canonical_ownership_revision = 0
	_canonical_boarding_revision = 0
	_ownership_authoritative_records.clear()
	_boarding_authoritative_records.clear()
	_ownership_transition_states.clear()
	_boarding_transition_states.clear()
	_boarding_intent_result_replica.clear()
	_boarding_result_server_tick = 0
	_boarding_heard_physics_frame = -1
	_boarding_answer_revision = 0
	# Every occupancy -- the host's own seat included -- and the ledger clock
	# go with the session, so a re-host starts from an empty ledger at tick 0.
	_boarding.end_session(AUTHORITY_PEER_ID)
	_remote_ship_commands.reset_all(reason)
	_peer_keepalive_deadlines.clear()
	_session_max_clients = DEFAULT_MAX_CLIENTS
	_server_offer.clear()
	_crew_snapshot_fragmenter.reset()
	_crew_snapshot_revision = 0
	_cargo_manifest_revision = 0
	_cargo_manifest_replica_revision = 0
	_cargo_manifest_replica_generation = 0
	_cargo_manifest_terminal_generation = 0
	_crew_replica_snapshot.clear()
	_planetary_journey_revision = 0
	_engineer_snapshot_revision = 0
	_engineer_replica_snapshot.clear()
	_gunner_snapshot_revision = 0
	_gunner_replica_snapshot.clear()
	_passenger_replica_snapshot.clear()
	_passenger_snapshot_revision = 0
	# A new admitted peer receives a fresh per-recipient moving stream at revision 1.
	# Retire the old ordering cursor along with its presentation bindings.
	_reset_moving_interior_jitter(int(
		_moving_relationship_stream.get_snapshot().get("migration_generation", 1)
	), true)
	mark_reconnect_succeeded()
	record_session_end(reason)
	_reset_handshake_deadline()
	_server_browser.detach(AUTHORITY_PEER_ID)
	_next_join_intent_sequence = 1
	_last_join_intent_sequence = 0
	session_stopped.emit(reason)
	return _remember(_result(true, &"stopped", {"reason": reason}))


func is_server() -> bool:
	return _is_server and _configured


## True from a successful `host()`/`join()` until `shutdown()`: a new host or
## join request is refused (`already_started`) for exactly this long.
func is_session_active() -> bool:
	return _configured


func get_local_port() -> int:
	return _bound_port


func get_server_offer() -> Dictionary:
	return _server_offer.duplicate(true)


func get_session_capacity_snapshot() -> Dictionary:
	return {
		"occupancy": _peer_generations.size(),
		"max_players": _session_max_clients,
		"available_slots": maxi(0, _session_max_clients - _peer_generations.size()),
	}.duplicate(true)


func configure_peer_keepalive(timeout_milliseconds: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	_keepalive_timeout_milliseconds = clampi(timeout_milliseconds, 1, KEEPALIVE_MAX_TIMEOUT_MILLISECONDS)
	return _remember(_result(true, &"keepalive_configured", {
		"timeout_milliseconds": _keepalive_timeout_milliseconds,
	}))


func refresh_peer_keepalive(source_peer_id: int, peer_id: int, peer_generation: int, now_milliseconds: int) -> Dictionary:
	if not is_server() or source_peer_id != AUTHORITY_PEER_ID:
		return _remember(_result(false, &"authority_required"))
	if now_milliseconds < 0 or int(_peer_generations.get(peer_id, 0)) != peer_generation:
		return _remember(_result(false, &"stale_peer_generation"))
	_peer_keepalive_deadlines[peer_id] = now_milliseconds + _keepalive_timeout_milliseconds
	return _remember(_result(true, &"keepalive_refreshed", {"peer_id": peer_id, "deadline_milliseconds": _peer_keepalive_deadlines[peer_id]}))


func check_peer_keepalives(source_peer_id: int, now_milliseconds: int) -> Dictionary:
	if not is_server() or source_peer_id != AUTHORITY_PEER_ID:
		return _remember(_result(false, &"authority_required"))
	if now_milliseconds < 0:
		return _remember(_result(false, &"invalid_keepalive_clock"))
	var timed_out: Array = []
	for peer_variant in _peer_keepalive_deadlines.keys():
		var peer_id := int(peer_variant)
		if now_milliseconds < int(_peer_keepalive_deadlines[peer_id]):
			continue
		timed_out.append(peer_id)
		if _peer != null and multiplayer != null and multiplayer.get_peers().has(peer_id):
			_peer.disconnect_peer(peer_id)
		_on_peer_disconnected(peer_id, &"timeout")
	return _remember(_result(true, &"keepalives_checked", {"timed_out_peer_ids": timed_out}))


func get_snapshot() -> Dictionary:
	return _lifecycle.get_snapshot()


func get_authoritative_snapshot() -> Dictionary:
	return _lifecycle.get_authoritative_snapshot()


func register_avatar(
	owner_peer_id: int,
	entity_id: StringName,
	entity_generation: int,
	mode: StringName = &"on_foot"
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_movement.register_avatar(
		AUTHORITY_PEER_ID, owner_peer_id, entity_id, entity_generation, mode
	))


func set_movement_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_movement.set_server_tick(AUTHORITY_PEER_ID, server_tick))


func get_movement_server_tick() -> int:
	return _movement.get_server_tick()


## Retires one exact avatar generation. The mirror of [method register_avatar];
## a server-owned remote body that leaves the cabin retires its avatar here so
## a later body under the same entity id starts with an empty intent queue.
func retire_avatar(entity_id: StringName, entity_generation: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_movement.retire_avatar(AUTHORITY_PEER_ID, entity_id, entity_generation))


## Records the physical seat result for one avatar in the movement ledger.
## Server only, and only after the real seat authority has committed: a
## server-owned body that claims a seat or bunk is put into `seated` here, so a
## walking intent from its owner is refused by name and counted at the ledger
## instead of reaching a body that would have to ignore it; standing puts it
## back `on_foot`.
func set_avatar_mode(entity_id: StringName, entity_generation: int, mode: StringName) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_movement.set_avatar_mode(AUTHORITY_PEER_ID, entity_id, entity_generation, mode))


func get_movement_authority_audit() -> Dictionary:
	return _movement.audit()


## Widens or narrows the movement authority's client-tick window. Server only;
## see `NetworkMovementAuthority.configure_tick_window()` for why a remote
## body's owner needs more than the six-tick default.
func configure_movement_tick_window(max_tick_behind: int, max_tick_ahead: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_movement.configure_tick_window(
		AUTHORITY_PEER_ID, max_tick_behind, max_tick_ahead
	))


## Delivers at most one accepted, due intent for one avatar per server tick.
## This is the only seam through which a client's on-foot intent reaches a body
## the server simulates; the authority has already checked ownership,
## generation, stream order and the tick window before anything is queued.
func consume_movement_intent(
	entity_id: StringName, entity_generation: int, server_tick: int
) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	return _movement.consume_for_tick(entity_id, entity_generation, server_tick)


func get_movement_avatar_snapshot(entity_id: StringName) -> Dictionary:
	return _movement.get_avatar_snapshot(entity_id)


func send_movement_intent(wire: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured:
		return _remember(_result(false, &"not_started"))
	# A remote body's owner streams every few ticks, including across its own
	# reconnect. Until the transport is connected there is nobody to send to,
	# and asking the RPC anyway only logs an engine error per attempt.
	if _peer == null or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return _remember(_result(false, &"not_connected"))
	_receive_movement_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"movement", wire))
	return _remember(_result(true, &"queued"))


func register_boarding_ship(
	ship_id: StringName,
	ship_generation: int,
	frame_id: StringName,
	frame_generation: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_boarding.register_ship(
		AUTHORITY_PEER_ID, ship_id, ship_generation, frame_id, frame_generation
	))


func publish_boarding_snapshot(
	ship_id: StringName,
	owner_peer_id: int,
	seat_id: StringName,
	ship_generation: int,
	seat_generation: int,
	occupied: bool,
	recipients: Array = [],
	server_tick: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if ship_id.is_empty() or seat_id.is_empty() or ship_generation <= 0 or seat_generation <= 0:
		return _remember(_result(false, &"invalid_boarding_snapshot"))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	_boarding_snapshot_revision += 1
	var packet := {
		"revision": _boarding_snapshot_revision,
		"server_tick": maxi(0, server_tick),
		"boarding": {
			"ship_id": ship_id,
			"seat_id": seat_id,
			"seat_generation": seat_generation,
			"occupied": occupied,
		},
		"ownership": {
			"ship_id": ship_id,
			"ship_generation": ship_generation,
			"owner_peer_id": owner_peer_id,
		},
	}
	for peer_variant in target_peers:
		if _peer != null:
			_send_boarding_snapshot.rpc_id(int(peer_variant), packet)
	return _remember(_result(true, &"boarding_snapshot_published", {"packet": packet, "recipients": target_peers.size()}))


func register_boarding_seat(
	seat_id: StringName,
	ship_id: StringName,
	seat_generation: int,
	role: StringName
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_boarding.register_seat(
		AUTHORITY_PEER_ID, seat_id, ship_id, seat_generation, role
	))


func set_boarding_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_boarding.set_server_tick(AUTHORITY_PEER_ID, server_tick))


## The per-physics-tick form of `set_boarding_server_tick()`. Same ledger
## validation (a regressed tick is refused `stale_server_tick`), but it does not
## overwrite this adapter's last remembered result sixty times a second.
func advance_boarding_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	return _boarding.set_server_tick(AUTHORITY_PEER_ID, server_tick)


## The ledger's current tick on the authority.
func get_boarding_server_tick() -> int:
	return _boarding.get_server_tick()


## Client estimate of the authority's ledger tick right now: the last tick this
## peer heard (admission, boarding answer or fresh validated pilot craft sample)
## plus the physics frames that
## have run here since. 0 before anything was heard. This is what a boarding
## request is stamped with, so a first request made straight after joining
## already lands inside the authority's window rather than costing a refusal
## and a re-stamp.
func get_boarding_server_tick_estimate() -> int:
	if _boarding_heard_physics_frame < 0:
		return _boarding_result_server_tick
	return _boarding_result_server_tick + maxi(
		0, Engine.get_physics_frames() - _boarding_heard_physics_frame
	)


## GameFlow calls this only after accepting a fresh authoritative sample for
## this client's claimed pilot craft. Compare real observations, not the
## extrapolated estimate: after a host stall the estimate must move down while
## the sender's existing monotonic packet stamps catch up at their own cadence.
func observe_piloted_craft_boarding_tick(server_tick: int) -> void:
	if is_server() or not _configured or server_tick <= _boarding_result_server_tick:
		return
	_note_boarding_server_tick_heard(server_tick)


## The host player's own seat, written into the same ledger remote claims are
## judged against. Only the authority may call it; a seat any occupant already
## holds is refused `seat_occupied` and leaves the host where it was.
func claim_host_boarding_seat(avatar_id: StringName, seat_id: StringName) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_boarding.claim_authority_seat(AUTHORITY_PEER_ID, avatar_id, seat_id))


func release_host_boarding_seat(avatar_id: StringName) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_boarding.release_authority_seat(AUTHORITY_PEER_ID, avatar_id))


func _note_boarding_server_tick_heard(server_tick: int) -> void:
	_boarding_result_server_tick = maxi(0, server_tick)
	_boarding_heard_physics_frame = Engine.get_physics_frames()


func send_boarding_intent(wire: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured:
		return _remember(_result(false, &"not_started"))
	# A boarding request the transport cannot carry is not a request at all:
	# the caller must be told now rather than wait out a timeout for an answer
	# that was never going to be asked for.
	if _peer == null or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return _remember(_result(false, &"not_connected"))
	_receive_boarding_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"boarding", wire))
	return _remember(_result(true, &"queued"))


func register_remote_ship_pilot(peer_id: int, ship_id: StringName, generation: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_remote_ship_commands.register_pilot(peer_id, ship_id, generation))


## Per-physics-tick clock for remote helm commands, kept equal to the boarding
## ledger's so one client estimate stamps both. Not remembered, like
## `advance_boarding_server_tick()`.
func advance_remote_ship_command_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	return _remote_ship_commands.set_server_tick(server_tick)


## The per-physics-tick form of `consume_remote_ship_command()`: the same one
## delivered command per ship and tick, without overwriting this adapter's last
## remembered result every tick.
func drain_remote_ship_command(ship_id: StringName, server_tick: int) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	return _remote_ship_commands.consume(ship_id, server_tick)


func consume_remote_ship_command(ship_id: StringName, server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_remote_ship_commands.consume(ship_id, server_tick))


func reset_remote_ship_pilot(ship_id: StringName, reason: StringName = &"reset") -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_remote_ship_commands.reset(ship_id, reason))


func get_remote_ship_command_snapshot() -> Dictionary:
	return _remote_ship_commands.get_snapshot()


func publish_remote_ship_pilot_resync(peer_id: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var packet := {
		"migration_generation": int(_migration.get_snapshot().get("migration_generation", 1)),
		"pilot": _remote_ship_commands.get_snapshot(),
	}
	if _peer != null:
		_send_remote_ship_pilot_resync.rpc_id(peer_id, packet)
	return _remember(_result(true, &"remote_pilot_resync_published", {"packet": packet}))


func get_remote_pilot_replica() -> Dictionary:
	return _remote_pilot_replica.duplicate(true)


func get_boarding_snapshot() -> Dictionary:
	return _boarding.get_snapshot()


func set_boarding_departure_guard(guard: Callable) -> void:
	_boarding_departure_guard = guard


## The server's physical owner finalizes a committed claim before it is
## announced. Public notification listeners only receive detached copies.
func set_boarding_result_finalizer(finalizer: Callable) -> void:
	_boarding_result_finalizer = finalizer


func release_exact_server_boarding_occupancy(expected: Dictionary) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	return _boarding.release_exact_occupancy(AUTHORITY_PEER_ID, expected)


## The authority's answer to one boarding request, addressed to the peer that
## made it. Only the ledger's verdict and the request's own identity travel:
## no transform, no roster, and no other peer's occupancy. `server_tick` is the
## ledger's current tick, which is the only way a client can stamp its next
## request inside the authority's bounded acceptance window.
func _boarding_intent_answer_packet(result: Dictionary, request: Dictionary) -> Dictionary:
	var occupancy: Dictionary = {}
	if result.get("occupancy") is Dictionary:
		occupancy = result.get("occupancy") as Dictionary
	var released: Dictionary = {}
	if result.get("released_occupancy") is Dictionary:
		released = result.get("released_occupancy") as Dictionary
	_boarding_answer_revision += 1
	# `seat_id` is the seat the ledger actually assigned when it assigned one
	# (a `board_any` whose preferred berth was held lands in another), and the
	# requested seat otherwise. `released_seat_id` is the one added field: the
	# seat an accepted swap gave up in the same transaction, empty for anything
	# else.
	return {
		"revision": _boarding_answer_revision,
		"migration_generation": int(
			_migration.get_snapshot().get("migration_generation", 1)
		),
		"server_tick": _boarding.get_server_tick(),
		"result": {
			"accepted": bool(result.get("accepted", false)),
			"status": StringName(result.get("status", &"")),
			"action": StringName(request.get("action", &"")),
			"ship_id": StringName(request.get("ship_id", &"")),
			"seat_id": StringName(occupancy.get("seat_id", request.get("seat_id", &""))),
			"role": StringName(occupancy.get("role", request.get("role", &""))),
			"avatar_id": StringName(request.get("avatar_id", &"")),
			"sequence": int(request.get("sequence", -1)),
			"released_seat_id": StringName(released.get("seat_id", &"")),
		},
	}


## Client half of the boarding handshake. The answer is a presentation fact,
## never an authority one: it is stored as a replica, the ledger it came from
## is not mirrored here, and nothing in this adapter lets a client change an
## occupancy. Revisions are monotonic per session, so a late duplicate is
## dropped rather than replayed over a newer verdict.
func consume_boarding_intent_result(packet: Dictionary) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.get("result") is Dictionary:
		return _result(false, &"invalid_boarding_result")
	var answer := packet.get("result") as Dictionary
	var sequence := int(answer.get("sequence", -1))
	var status := StringName(answer.get("status", &""))
	var revision := int(packet.get("revision", 0))
	if sequence < 0 or String(status).is_empty() or revision <= 0:
		return _result(false, &"invalid_boarding_result")
	# Revisions are monotonic only within one authority. A host that migrated
	# or rehosted restarts its counter, and reading those answers as stale
	# would silently mute every boarding request for the rest of the session,
	# so the generation is what scopes the comparison.
	var generation := maxi(1, int(packet.get("migration_generation", 1)))
	if generation != int(_boarding_intent_result_replica.get("migration_generation", 0)):
		_boarding_intent_result_replica.clear()
	if revision <= int(_boarding_intent_result_replica.get("revision", 0)):
		return _result(false, &"stale_boarding_result")
	# The authority's ledger tick only ever advances within one generation. An
	# answer stamped behind the tick this peer already heard from the same
	# authority is not a newer verdict whatever its revision says, and taking
	# its tick would drag every later request out of the window.
	var answer_tick := int(packet.get("server_tick", -1))
	if answer_tick < 0:
		return _result(false, &"invalid_boarding_result")
	if not _boarding_intent_result_replica.is_empty() \
			and answer_tick < int(_boarding_intent_result_replica.get("server_tick", 0)):
		return _result(false, &"stale_server_tick")
	_note_boarding_server_tick_heard(answer_tick)
	var applied := {
		"accepted": bool(answer.get("accepted", false)),
		"status": status,
		"action": StringName(answer.get("action", &"")),
		"ship_id": StringName(answer.get("ship_id", &"")),
		"seat_id": StringName(answer.get("seat_id", &"")),
		"role": StringName(answer.get("role", &"")),
		"avatar_id": StringName(answer.get("avatar_id", &"")),
		"sequence": sequence,
		"released_seat_id": StringName(answer.get("released_seat_id", &"")),
		"server_tick": _boarding_result_server_tick,
		"revision": revision,
		"migration_generation": generation,
		"presentation_only": true,
	}
	_boarding_intent_result_replica = applied.duplicate(true)
	return _remember(applied.duplicate(true))


func get_boarding_intent_result_replica() -> Dictionary:
	return _boarding_intent_result_replica.duplicate(true)


## The ledger tick this client was last told about, or 0 before any answer.
func get_boarding_result_server_tick() -> int:
	return _boarding_result_server_tick


func register_projectile_source(
	owner_peer_id: int,
	source_entity_id: StringName,
	source_generation: int,
	faction_id: StringName,
	weapon_profiles: Dictionary
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _projectile.register_source(
		AUTHORITY_PEER_ID, owner_peer_id, source_entity_id, source_generation,
		faction_id, weapon_profiles
	)
	if bool(result.get("accepted", false)):
		_projectile_sources[source_entity_id] = {
			"owner_peer_id": owner_peer_id,
			"source_generation": source_generation,
		}
	return _remember(result)


## Retires one exact server-owned source lifecycle. Production projectile
## composers use this before reusing a stable entity ID so a later generation
## cannot inherit intent sequences, canonical flight records, or ownership.
func retire_projectile_source(
	source_entity_id: StringName,
	source_generation: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var registered := _projectile_sources.get(source_entity_id, {}) as Dictionary
	if registered.is_empty():
		return _remember(_result(false, &"unknown_source"))
	if int(registered.get("source_generation", 0)) != source_generation:
		return _remember(_result(false, &"stale_source_generation"))
	var result: Dictionary = _projectile.retire_source(
		AUTHORITY_PEER_ID, source_entity_id, source_generation
	)
	if bool(result.get("accepted", false)):
		_abort_canonical_projectiles_for_source(source_entity_id, source_generation)
		_projectile_sources.erase(source_entity_id)
	return _remember(result)


func get_projectile_source_snapshot(source_entity_id: StringName) -> Dictionary:
	return (_projectile_sources.get(source_entity_id, {}) as Dictionary).duplicate(true)


func set_projectile_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_projectile.set_server_tick(AUTHORITY_PEER_ID, server_tick))


func publish_projectile_snapshot(
	projectile: Dictionary,
	recipients: Array = [],
	terminal: bool = false,
	budget_tick: int = -1,
	initial_transition: bool = true,
	require_registered_source: bool = false
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var validation := _validate_projectile_replica_snapshot(projectile)
	if not bool(validation.get("accepted", false)):
		return _remember(validation)
	if require_registered_source:
		var source_validation := _validate_registered_projectile_source(projectile)
		if not bool(source_validation.get("accepted", false)):
			return _remember(source_validation)
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	var logical_tick := int(projectile.get("last_update_tick", 0)) if budget_tick < 0 else budget_tick
	var canonical_stage := _stage_canonical_projectile_record(
		projectile, terminal, logical_tick
	)
	if not bool(canonical_stage.get("accepted", false)):
		return _remember(canonical_stage)
	_projectile_snapshot_revision += 1
	var packet := {
		"revision": _projectile_snapshot_revision,
		"server_tick": logical_tick,
		"migration_generation": int(_migration.get_snapshot().get("migration_generation", 1)),
		"projectile": projectile.duplicate(true),
		"terminal": terminal,
	}
	var encoded_size := Marshalls.variant_to_base64(packet).to_utf8_buffer().size()
	if encoded_size > MAX_PROJECTILE_REPLICATION_PACKET_BYTES:
		return _remember(_result(false, &"projectile_packet_too_large"))
	var coalesced := 0
	for peer_variant in target_peers:
		var peer_id := int(peer_variant)
		# Native disconnect can precede logical admission cleanup. Skip before
		# budget rollover can flush pending packets or consume delivery work.
		# Detached adapters retain their existing budget-simulation path.
		if _peer != null and not _native_recipient_is_connected(peer_id):
			continue
		var published: Dictionary = _projectile_published_generations.get(peer_id, {}) as Dictionary
		var projectile_id := StringName(projectile.get("projectile_id", &""))
		var transition := terminal or (initial_transition and (
			not published.has(projectile_id)
			or int(published.get(projectile_id, 0)) != int(projectile.get("projectile_generation", 0))
		))
		var budget := _projectile_budget_decision(peer_id, packet, logical_tick, transition)
		if bool(budget.get("accepted", false)) and _peer != null:
			_send_projectile_snapshot.rpc_id(peer_id, packet)
		elif budget.get("status") == &"coalesced":
			coalesced += 1
		if bool(budget.get("accepted", false)):
			if terminal:
				# A retired id is forgotten for this peer, and any flying update
				# still coalesced behind the budget is dropped rather than sent
				# after its terminal.
				published.erase(projectile_id)
				(_projectile_recipient_pending.get(peer_id, {}) as Dictionary).erase(projectile_id)
			else:
				published[projectile_id] = int(projectile.get("projectile_generation", 0))
			_projectile_published_generations[peer_id] = published
	_commit_canonical_projectile_record(canonical_stage)
	var status: StringName = &"projectile_snapshot_coalesced" if coalesced == target_peers.size() and not target_peers.is_empty() else &"projectile_snapshot_published"
	return _remember(_result(true, status, {
		"revision": _projectile_snapshot_revision,
		"recipients": target_peers.size(),
		"coalesced": coalesced,
		"terminal": terminal,
		"packet": packet,
	}))


## Promotes the projectile records already admitted by
## publish_projectile_snapshot() into the canonical late-join envelope. The
## existing movement and damage sections are retained from the last accepted
## authority packet, and this adapter chooses a monotonic envelope tick so a
## caller-local projectile cadence cannot regress another server publisher.
func publish_projectile_canonical_snapshot(minimum_server_tick: int = 0) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if minimum_server_tick < 0:
		return _remember(_result(false, &"invalid_server_tick"))
	var authoritative := get_authoritative_snapshot()
	var sections := authoritative.get("sections", {}) as Dictionary
	var current_server_tick := int(authoritative.get("server_tick", -1))
	# Equal outer ticks are valid because the lifecycle adapter advances the
	# canonical event sequence/revision. Avoid inventing an extra clock step here:
	# GameFlow's ship telemetry publisher must remain able to advance on its next
	# physics sample even when a release occurs between frames.
	var canonical_server_tick := maxi(
		minimum_server_tick, maxi(0, current_server_tick)
	)
	var movement := (sections.get(&"movement", []) as Array).duplicate(true)
	var respawn := (sections.get(&"respawn", []) as Array).duplicate(true)
	var published := publish_snapshot(canonical_server_tick, movement, [], respawn)
	if not bool(published.get("accepted", false)):
		return published
	var result := published.duplicate(true)
	result["status"] = &"projectile_canonical_snapshot_published"
	result["server_tick"] = canonical_server_tick
	return _remember(result)


func get_projectile_replication_budget(peer_id: int = 0) -> Dictionary:
	if peer_id > 0:
		return (_projectile_recipient_budgets.get(peer_id, {}) as Dictionary).duplicate(true)
	return _projectile_recipient_budgets.duplicate(true)


## Read-only receipt for the projectile replica lifecycle already admitted by
## this adapter. GameFlow uses it to prove that a presentation callback came
## from the current migration and exact projectile generation; the receipt does
## not expose a mutation path or grant projectile/combat authority.
func get_projectile_replica_lifecycle_snapshot() -> Dictionary:
	return {
		"migration_generation": _projectile_replica_migration_generation,
		"generations": _projectile_replica_generations.duplicate(true),
		"terminal_generations": _projectile_replica_terminal_generations.duplicate(true),
	}.duplicate(true)


func publish_projectile_resync(peer_id: int, budget_tick: int = -1) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var published_count := 0
	var coalesced_count := 0
	for projectile_variant in _projectile.get_projectiles_snapshot():
		var result: Dictionary = publish_projectile_snapshot(
			projectile_variant as Dictionary, [peer_id], false, budget_tick, false
		)
		if not bool(result.get("accepted", false)):
			return _remember(result)
		published_count += 1
		coalesced_count += int(result.get("coalesced", 0))
	return _remember(_result(true, &"projectile_resync_published", {
		"peer_id": peer_id,
		"projectile_count": published_count,
		"coalesced": coalesced_count,
	}))


func _validate_projectile_replica_snapshot(projectile: Dictionary) -> Dictionary:
	for key in ["projectile_id", "projectile_generation", "source_entity_id", "source_generation",
			"owner_peer_id", "position", "last_update_tick", "state"]:
		if not projectile.has(key):
			return _result(false, &"invalid_projectile_snapshot")
	var position_variant: Variant = projectile.get("position")
	if not position_variant is Vector3 or not (position_variant as Vector3).is_finite():
		return _result(false, &"invalid_projectile_snapshot")
	if StringName(projectile.get("projectile_id", &"")).is_empty() \
			or int(projectile.get("projectile_generation", 0)) <= 0 \
			or StringName(projectile.get("source_entity_id", &"")).is_empty() \
			or int(projectile.get("source_generation", 0)) <= 0 \
			or int(projectile.get("owner_peer_id", 0)) <= 0 \
			or int(projectile.get("last_update_tick", -1)) < 0:
		return _result(false, &"invalid_projectile_snapshot")
	return _result(true, &"valid_projectile_snapshot")


func _validate_registered_projectile_source(projectile: Dictionary) -> Dictionary:
	var source_entity_id := StringName(projectile.get("source_entity_id", &""))
	var registered := _projectile_sources.get(source_entity_id, {}) as Dictionary
	if registered.is_empty():
		return _result(false, &"projectile_source_not_registered")
	if int(projectile.get("source_generation", 0)) \
			!= int(registered.get("source_generation", -1)):
		return _result(false, &"projectile_source_generation_mismatch")
	if int(projectile.get("owner_peer_id", 0)) \
			!= int(registered.get("owner_peer_id", -1)):
		return _result(false, &"projectile_source_owner_mismatch")
	return _result(true, &"registered_projectile_source_valid")


func _stage_canonical_projectile_record(
	projectile: Dictionary, terminal: bool, logical_tick: int
) -> Dictionary:
	if logical_tick < 0:
		return _result(false, &"invalid_projectile_snapshot")
	var projectile_id := StringName(projectile.get("projectile_id", &""))
	var generation := int(projectile.get("projectile_generation", 0))
	var prior := _projectile_authoritative_records.get(projectile_id, {}) as Dictionary
	var effective_terminal := terminal or StringName(projectile.get("state", &"")) != &"flying"
	var canonical_state := _canonical_projectile_state(projectile, effective_terminal, prior)
	if not prior.is_empty():
		var prior_generation := int(prior.get("projectile_generation", 0))
		if generation < prior_generation:
			return _result(false, &"stale_projectile_generation")
		if generation == prior_generation:
			if StringName(prior.get("source_entity_id", &"")) \
					!= StringName(projectile.get("source_entity_id", &"")) \
					or int(prior.get("source_generation", 0)) \
					!= int(projectile.get("source_generation", 0)):
				return _result(false, &"projectile_source_generation_mismatch")
			if int(prior.get("owner_peer_id", 0)) != int(projectile.get("owner_peer_id", 0)):
				return _result(false, &"projectile_owner_mismatch")
			if bool(prior.get("terminal", false)):
				if not effective_terminal \
						or canonical_state != StringName(prior.get("state", &"")) \
						or (projectile.get("position", Vector3.ZERO) as Vector3) \
						!= prior.get("position", Vector3.ZERO):
					return _result(false, &"projectile_generation_terminal")
				return _result(true, &"canonical_projectile_unchanged", {
					"changed": false, "record": prior.duplicate(true),
				})
			if logical_tick < int(prior.get("projectile_server_tick", 0)):
				return _result(false, &"stale_projectile_server_tick")
			if logical_tick == int(prior.get("projectile_server_tick", 0)):
				if effective_terminal == bool(prior.get("terminal", false)) \
						and (projectile.get("position", Vector3.ZERO) as Vector3) \
						== prior.get("position", Vector3.ZERO):
					return _result(true, &"canonical_projectile_unchanged", {
						"changed": false, "record": prior.duplicate(true),
					})
				if not effective_terminal:
					return _result(false, &"stale_projectile_server_tick")
	var evict_id: StringName = &""
	if prior.is_empty() and _projectile_authoritative_records.size() \
			>= PROJECTILE_CANONICAL_MAX_RECORDS:
		evict_id = _oldest_projectile_tombstone_id()
		if evict_id.is_empty():
			return _result(false, &"projectile_snapshot_capacity")
	var record := {
		"projectile_id": projectile_id,
		"projectile_generation": generation,
		"source_entity_id": StringName(projectile.get("source_entity_id", &"")),
		"source_generation": int(projectile.get("source_generation", 0)),
		"owner_peer_id": int(projectile.get("owner_peer_id", 0)),
		"projectile_revision": _canonical_projectile_revision + 1,
		"projectile_server_tick": logical_tick,
		"position": projectile.get("position", Vector3.ZERO),
		"terminal": effective_terminal,
		"state": canonical_state,
	}
	return _result(true, &"canonical_projectile_staged", {
		"changed": true,
		"record": record,
		"evict_projectile_id": evict_id,
	})


func _commit_canonical_projectile_record(stage: Dictionary) -> void:
	if not bool(stage.get("changed", false)):
		return
	var evict_id := StringName(stage.get("evict_projectile_id", &""))
	if not evict_id.is_empty():
		_projectile_authoritative_records.erase(evict_id)
	var record := (stage.get("record", {}) as Dictionary).duplicate(true)
	_canonical_projectile_revision = int(record.get("projectile_revision", 0))
	_projectile_authoritative_records[StringName(record.get("projectile_id", &""))] = record


func _canonical_projectile_state(
	projectile: Dictionary, terminal: bool, prior: Dictionary
) -> StringName:
	if terminal:
		var raw_state := StringName(projectile.get("state", &""))
		var terminal_intent := projectile.get("terminal_intent", {}) as Dictionary
		if raw_state == &"expired" \
				or StringName(terminal_intent.get("kind", &"")) == &"expiry":
			return &"expired"
		if raw_state in [&"resolved", &"impacted", &"impact_pending"] \
				or not terminal_intent.is_empty():
			return &"impacted"
		return &"aborted"
	return &"spawned" if prior.is_empty() \
		or int(projectile.get("projectile_generation", 0)) \
		> int(prior.get("projectile_generation", 0)) else &"active"


func _oldest_projectile_tombstone_id() -> StringName:
	var oldest_id: StringName = &""
	var oldest_tick := 9_223_372_036_854_775_807
	for projectile_id_variant in _projectile_authoritative_records.keys():
		var record := _projectile_authoritative_records[projectile_id_variant] as Dictionary
		if not bool(record.get("terminal", false)):
			continue
		var tick := int(record.get("projectile_server_tick", 0))
		if tick < oldest_tick:
			oldest_tick = tick
			oldest_id = StringName(projectile_id_variant)
	return oldest_id


func _canonical_projectile_records(server_tick: int) -> Array:
	var expired_tombstones: Array[StringName] = []
	var records: Array = []
	for projectile_id_variant in _projectile_authoritative_records.keys():
		var projectile_id := StringName(projectile_id_variant)
		var record := _projectile_authoritative_records[projectile_id] as Dictionary
		if bool(record.get("terminal", false)) \
				and server_tick - int(record.get("projectile_server_tick", 0)) \
				> PROJECTILE_TOMBSTONE_RETENTION_TICKS:
			expired_tombstones.append(projectile_id)
			continue
		records.append(record.duplicate(true))
	for projectile_id in expired_tombstones:
		_projectile_authoritative_records.erase(projectile_id)
	records.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("projectile_id", "")) < str(right.get("projectile_id", ""))
	)
	return records


func _abort_canonical_projectiles_for_source(
	source_entity_id: StringName, source_generation: int
) -> void:
	for projectile_id_variant in _projectile_authoritative_records.keys():
		var projectile_id := StringName(projectile_id_variant)
		var prior := _projectile_authoritative_records[projectile_id] as Dictionary
		if StringName(prior.get("source_entity_id", &"")) != source_entity_id \
				or int(prior.get("source_generation", 0)) != source_generation \
				or bool(prior.get("terminal", false)):
			continue
		_canonical_projectile_revision += 1
		var aborted := prior.duplicate(true)
		aborted["projectile_revision"] = _canonical_projectile_revision
		aborted["projectile_server_tick"] = int(prior.get("projectile_server_tick", 0)) + 1
		aborted["terminal"] = true
		aborted["state"] = &"aborted"
		_projectile_authoritative_records[projectile_id] = aborted


func _projectile_budget_decision(
	peer_id: int,
	packet: Dictionary,
	logical_tick: int,
	transition: bool
) -> Dictionary:
	var size_bytes := Marshalls.variant_to_base64(packet).to_utf8_buffer().size()
	var state: Dictionary = _projectile_recipient_budgets.get(peer_id, {}) as Dictionary
	if state.is_empty():
		state = {"window_tick": logical_tick, "snapshot_count": 0, "byte_count": 0,
			"coalesced_count": 0, "transition_count": 0, "forced_transition_count": 0, "pending_count": 0}
	elif logical_tick < int(state.get("window_tick", logical_tick)):
		return _result(false, &"stale_projectile_budget_tick")
	elif logical_tick >= int(state.get("window_tick", logical_tick)) + PROJECTILE_BUDGET_WINDOW_TICKS:
		state.window_tick = logical_tick
		state.snapshot_count = 0
		state.byte_count = 0
		var pending: Dictionary = _projectile_recipient_pending.get(peer_id, {}) as Dictionary
		var published: Dictionary = _projectile_published_generations.get(peer_id, {}) as Dictionary
		for pending_id_variant in pending.keys():
			var pending_packet := pending[pending_id_variant] as Dictionary
			var pending_size := Marshalls.variant_to_base64(pending_packet).to_utf8_buffer().size()
			if int(state.snapshot_count) >= PROJECTILE_MAX_SNAPSHOTS_PER_WINDOW \
					or int(state.byte_count) + pending_size > PROJECTILE_MAX_BYTES_PER_WINDOW:
				break
			if _peer != null:
				_send_projectile_snapshot.rpc_id(peer_id, pending_packet)
			state.snapshot_count = int(state.snapshot_count) + 1
			state.byte_count = int(state.byte_count) + pending_size
			var pending_projectile := pending_packet.get("projectile", {}) as Dictionary
			published[StringName(pending_projectile.get("projectile_id", &""))] = int(
				pending_projectile.get("projectile_generation", 0)
			)
			pending.erase(pending_id_variant)
		_projectile_recipient_pending[peer_id] = pending
		_projectile_published_generations[peer_id] = published
		state.pending_count = pending.size()
	if int(state.snapshot_count) >= PROJECTILE_MAX_SNAPSHOTS_PER_WINDOW \
			or int(state.byte_count) + size_bytes > PROJECTILE_MAX_BYTES_PER_WINDOW:
		if transition:
			state.forced_transition_count = int(state.get("forced_transition_count", 0)) + 1
		else:
			var pending: Dictionary = _projectile_recipient_pending.get(peer_id, {}) as Dictionary
			var projectile_id := StringName((packet.get("projectile", {}) as Dictionary).get("projectile_id", &""))
			pending[projectile_id] = packet.duplicate(true)
			_projectile_recipient_pending[peer_id] = pending
			state.coalesced_count = int(state.get("coalesced_count", 0)) + 1
			state.pending_count = pending.size()
			_projectile_recipient_budgets[peer_id] = state
			return _result(false, &"coalesced", {"pending_count": pending.size()})
	if transition:
		state.transition_count = int(state.get("transition_count", 0)) + 1
	state.snapshot_count = int(state.snapshot_count) + 1
	state.byte_count = int(state.byte_count) + size_bytes
	_projectile_recipient_budgets[peer_id] = state
	return _result(true, &"sent", {"bytes": size_bytes})


func send_projectile_intent(wire: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured:
		return _remember(_result(false, &"not_started"))
	_receive_projectile_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"projectile", wire))
	return _remember(_result(true, &"queued"))


func get_projectile(projectile_id: StringName) -> Dictionary:
	return _projectile.get_projectile(projectile_id)


func register_landing_entity(
	owner_peer_id: int,
	entity_id: StringName,
	entity_generation: int,
	state: StringName = LandingAuthority.STATE_FLYING
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if owner_peer_id != AUTHORITY_PEER_ID and not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _landing.register_entity(
		AUTHORITY_PEER_ID, owner_peer_id, entity_id, entity_generation, state
	)
	if bool(result.get("accepted", false)):
		_landing_entities[entity_id] = {
			"owner_peer_id": owner_peer_id,
			"entity_generation": entity_generation,
		}
	return _remember(result)


func publish_landing_snapshot(
	entity_id: StringName,
	entity_generation: int,
	position: Vector3,
	state: StringName,
	recipients: Array = [],
	server_tick: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if entity_id.is_empty() or entity_generation <= 0 or not position.is_finite():
		return _remember(_result(false, &"invalid_landing_snapshot"))
	var authoritative_entity: Dictionary = _landing.get_entity_snapshot(entity_id)
	if authoritative_entity.is_empty() \
			or int(authoritative_entity.get("entity_generation", 0)) != entity_generation:
		return _remember(_result(false, &"stale_landing_entity"))
	if StringName(authoritative_entity.get("state", &"")) != state:
		return _remember(_result(false, &"landing_state_not_committed"))
	var prior := _landing_authoritative_records.get(entity_id, {}) as Dictionary
	if not prior.is_empty() \
			and maxi(0, server_tick) < int(prior.get("landing_server_tick", 0)):
		return _remember(_result(false, &"stale_landing_server_tick"))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	_landing_snapshot_revision += 1
	var packet := {
		"revision": _landing_snapshot_revision,
		"server_tick": maxi(0, server_tick),
		"landing": {
			"entity_id": entity_id,
			"entity_generation": entity_generation,
			"position": position,
			"state": state,
		},
	}
	_landing_authoritative_records[entity_id] = {
		"entity_id": entity_id,
		"entity_generation": entity_generation,
		"landing_revision": _landing_snapshot_revision,
		"landing_server_tick": maxi(0, server_tick),
		"position": position,
		"state": state,
	}
	for peer_variant in target_peers:
		if _peer != null:
			_send_landing_snapshot.rpc_id(int(peer_variant), packet)
	return _remember(_result(true, &"landing_snapshot_published", {"packet": packet, "recipients": target_peers.size()}))


func register_landing_target(
	target_id: StringName,
	region_id: StringName,
	target_generation: int = 1
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_landing.register_landing_target(
		AUTHORITY_PEER_ID, target_id, region_id, target_generation
	))


func set_landing_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_landing.set_server_tick(AUTHORITY_PEER_ID, server_tick))


func send_landing_intent(wire: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured:
		return _remember(_result(false, &"not_started"))
	_receive_landing_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"landing", wire))
	return _remember(_result(true, &"queued"))


func get_landing_entity(entity_id: StringName) -> Dictionary:
	return _landing.get_entity_snapshot(entity_id)


## Mirrors a server-validated physical berth reservation into the existing
## landing authority. The caller must own the actual berth lease; this adapter
## only creates the network lifecycle token and cannot choose a pose or occupy
## a berth. Clients cannot invoke this path.
func reserve_server_landing(
	entity_id: StringName,
	entity_generation: int,
	region_id: StringName,
	target_id: StringName,
	stream_id: int,
	sequence: int,
	server_tick: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var entity: Dictionary = _landing.get_entity_snapshot(entity_id)
	if entity.is_empty() \
			or int(entity.get("owner_peer_id", 0)) != AUTHORITY_PEER_ID \
			or int(entity.get("entity_generation", 0)) != entity_generation:
		return _remember(_result(false, &"stale_landing_entity"))
	var tick_result: Dictionary = _landing.set_server_tick(AUTHORITY_PEER_ID, server_tick)
	if not bool(tick_result.get("accepted", false)):
		return _remember(tick_result)
	var intent = LandingIntent.create(
		AUTHORITY_PEER_ID, entity_id, entity_generation, stream_id, sequence,
		server_tick, LandingIntent.ACTION_LANDING, region_id, target_id
	)
	var result: Dictionary = _landing.accept_intent(
		AUTHORITY_PEER_ID, intent.to_dictionary()
	)
	landing_intent_result.emit(result.duplicate(true))
	return _remember(result)


func commit_server_landing(
	entity_id: StringName,
	entity_generation: int,
	lease_id: StringName
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _landing.commit_landing(
		AUTHORITY_PEER_ID, entity_id, entity_generation, lease_id
	)
	landing_intent_result.emit(result.duplicate(true))
	return _remember(result)


func abort_server_landing(
	entity_id: StringName,
	entity_generation: int,
	lease_id: StringName
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _landing.abort_landing(
		AUTHORITY_PEER_ID, entity_id, entity_generation, lease_id
	)
	landing_intent_result.emit(result.duplicate(true))
	return _remember(result)


## Retires one committed landed generation after the server-observed physical
## departure, which releases the authority target occupancy, then registers the
## strictly newer flying generation. No client transform or lease is consumed.
func release_server_landing(
	entity_id: StringName,
	entity_generation: int,
	lease_id: StringName
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var entity: Dictionary = _landing.get_entity_snapshot(entity_id)
	if entity.is_empty() \
			or int(entity.get("entity_generation", 0)) != entity_generation \
			or StringName(entity.get("state", &"")) != LandingAuthority.STATE_LANDED \
			or StringName(entity.get("lease_id", &"")) != lease_id:
		return _remember(_result(false, &"stale_landing_handoff"))
	if entity_generation >= LandingAuthority.MAX_SAFE_INTEGER:
		return _remember(_result(false, &"entity_generation_exhausted"))
	var retired: Dictionary = _landing.retire_entity(
		AUTHORITY_PEER_ID, entity_id, entity_generation
	)
	if not bool(retired.get("accepted", false)):
		return _remember(retired)
	var next_generation := entity_generation + 1
	var registered: Dictionary = _landing.register_entity(
		AUTHORITY_PEER_ID, AUTHORITY_PEER_ID, entity_id, next_generation,
		LandingAuthority.STATE_FLYING
	)
	if not bool(registered.get("accepted", false)):
		return _remember(_result(false, &"landing_release_registration_failed", {
			"mutation_committed": true,
			"retired_generation": entity_generation,
		}))
	_landing_entities[entity_id] = {
		"owner_peer_id": AUTHORITY_PEER_ID,
		"entity_generation": next_generation,
	}
	var result := _result(true, &"landing_released", {
		"entity_id": entity_id,
		"entity_generation": next_generation,
		"retired_generation": entity_generation,
	})
	landing_intent_result.emit(result.duplicate(true))
	return _remember(result)


func register_damage_entity(
	owner_peer_id: int,
	entity_id: StringName,
	entity_generation: int,
	component_generation: int,
	recovery_seconds: float = 2.0,
	invulnerability_seconds: float = 0.75
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if owner_peer_id != AUTHORITY_PEER_ID and not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _damage_respawn.register_entity(
		AUTHORITY_PEER_ID, owner_peer_id, entity_id, entity_generation,
		component_generation, recovery_seconds, invulnerability_seconds
	)
	if bool(result.get("accepted", false)):
		_damage_entities[entity_id] = {
			"owner_peer_id": owner_peer_id,
			"entity_generation": entity_generation,
		}
	return _remember(result)


func record_damage(
	entity_id: StringName,
	entity_generation: int,
	damage_event: Dictionary,
	component_receipt: Dictionary,
	destroyed: bool
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _damage_respawn.record_damage(
		AUTHORITY_PEER_ID, entity_id, entity_generation,
		damage_event, component_receipt, destroyed
	)
	damage_respawn_result.emit(result.duplicate(true))
	return _remember(result)


func publish_damage_respawn_snapshot(
	entity_id: StringName,
	entity_generation: int,
	health: float,
	state: StringName,
	destroyed: bool = false,
	recovery_generation: int = 0,
	recipients: Array = [],
	server_tick: int = 0,
	component_summary: Dictionary = {}
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if entity_id.is_empty() or entity_generation <= 0 or not is_finite(health) or health < 0.0:
		return _remember(_result(false, &"invalid_damage_snapshot"))
	var authoritative_entity: Dictionary = _damage_respawn.get_entity_snapshot(entity_id)
	if authoritative_entity.is_empty() \
			or int(authoritative_entity.get("entity_generation", 0)) != entity_generation:
		return _remember(_result(false, &"stale_damage_entity"))
	var canonical_state := _canonical_damage_state(state)
	if state not in DAMAGE_PRESENTATION_STATES or recovery_generation < 0 \
			or (canonical_state == &"destroyed" and (not destroyed or health > 0.0)) \
			or (canonical_state in [&"active", &"healthy", &"damaged"] and destroyed) \
			or not _valid_damage_component_summary(component_summary, health):
		return _remember(_result(false, &"invalid_damage_snapshot"))
	var prior := _damage_authoritative_records.get(entity_id, {}) as Dictionary
	if not prior.is_empty() \
			and maxi(0, server_tick) < int(prior.get("damage_server_tick", 0)):
		return _remember(_result(false, &"stale_damage_server_tick"))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	_damage_snapshot_revision += 1
	var component_generation := int(authoritative_entity.get("component_generation", 0))
	var damage_event_count := int(authoritative_entity.get("damage_event_count", 0))
	var damage_record := {
		"entity_id": entity_id,
		"entity_generation": entity_generation,
		"component_generation": component_generation,
		"damage_revision": _damage_snapshot_revision,
		"damage_server_tick": maxi(0, server_tick),
		"health": health,
		"state": canonical_state,
		"destroyed": destroyed,
		"recovery_generation": recovery_generation,
		"damage_event_count": damage_event_count,
	}
	# Repair presentation is a bounded projection on this exact damage record.
	# Hull-only updates must not erase an in-flight or terminal repair receipt;
	# a component-generation change (respawn/reset) retires it automatically.
	if not prior.is_empty() \
			and int(prior.get("component_generation", 0)) == component_generation \
			and prior.get("repair", null) is Dictionary:
		damage_record["repair"] = (prior.get("repair", {}) as Dictionary).duplicate(true)
	for field_variant in component_summary.keys():
		damage_record[StringName(field_variant)] = component_summary[field_variant]
	var presentation_record := damage_record.duplicate(true)
	presentation_record["state"] = state
	var packet := {
		"revision": _damage_snapshot_revision,
		"server_tick": maxi(0, server_tick),
		"damage": presentation_record,
	}
	_damage_authoritative_records[entity_id] = damage_record.duplicate(true)
	for peer_variant in target_peers:
		if _peer != null:
			_send_damage_respawn_snapshot.rpc_id(int(peer_variant), packet)
	return _remember(_result(true, &"damage_snapshot_published", {"packet": packet, "recipients": target_peers.size()}))


## Projects one already-authorized Halyard engineer repair receipt into the
## craft's canonical damage record. RepairAuthority and ShipComponentDamage
## remain the only mutators; this method owns only monotonic presentation
## metadata and atomically publishes the resulting late-join snapshot.
func publish_repair_lifecycle_snapshot(
	entity_id: StringName,
	entity_generation: int,
	lifecycle: Dictionary,
	server_tick: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var prior := _damage_authoritative_records.get(entity_id, {}) as Dictionary
	if prior.is_empty() \
			or int(prior.get("entity_generation", 0)) != entity_generation:
		return _remember(_result(false, &"stale_damage_entity"))
	var state := StringName(lifecycle.get("state", &""))
	var component_id := StringName(lifecycle.get("component_id", &""))
	var component_generation := int(lifecycle.get("component_generation", 0))
	var progress_variant: Variant = lifecycle.get("progress", NAN)
	var owner_peer_id := int(lifecycle.get("owner_peer_id", 0))
	var owner_peer_generation := (
		1 if owner_peer_id == AUTHORITY_PEER_ID
		else int(_peer_generations.get(owner_peer_id, 0))
	)
	if state not in REPAIR_PRESENTATION_STATES \
			or component_id.is_empty() \
			or component_generation != int(prior.get("component_generation", 0)) \
			or not (progress_variant is int or progress_variant is float) \
			or not is_finite(float(progress_variant)) \
			or float(progress_variant) < 0.0 or float(progress_variant) > 1.0 \
			or owner_peer_id <= 0 or owner_peer_generation <= 0 \
			or server_tick < int(prior.get("damage_server_tick", 0)):
		return _remember(_result(false, &"invalid_repair_snapshot"))
	var terminal := state in [&"completed", &"aborted"]
	if (state == &"started" and float(progress_variant) != 0.0) \
			or (state == &"progress" and float(progress_variant) <= 0.0) \
			or (state == &"completed" and float(progress_variant) != 1.0):
		return _remember(_result(false, &"invalid_repair_progress"))
	var prior_repair := prior.get("repair", {}) as Dictionary
	var repair_generation := int(prior_repair.get("repair_generation", 0))
	if state == &"started":
		if not prior_repair.is_empty() and not bool(prior_repair.get("terminal", false)):
			return _remember(_result(false, &"repair_already_active"))
		repair_generation += 1
	elif repair_generation <= 0 or bool(prior_repair.get("terminal", false)):
		return _remember(_result(false, &"repair_start_required"))
	var repair_sequence := int(prior_repair.get("repair_sequence", 0)) + 1
	var receipt := lifecycle.get("receipt", {}) as Dictionary
	var operation := receipt.get("operation", {}) as Dictionary
	var repair_record := {
		"repair_generation": repair_generation,
		"repair_sequence": repair_sequence,
		"repair_server_tick": server_tick,
		"component_id": component_id,
		"component_generation": component_generation,
		"owner_peer_id": owner_peer_id,
		"owner_peer_generation": owner_peer_generation,
		"avatar_id": StringName(lifecycle.get("avatar_id", &"")),
		"seat_id": StringName(lifecycle.get("seat_id", &"")),
		"seat_generation": maxi(0, int(lifecycle.get("seat_generation", 0))),
		"progress": float(progress_variant),
		"state": state,
		"terminal": terminal,
		# Only bounded identity/status fields from the existing receipt cross the
		# network boundary; the repair ledger itself remains ship-local.
		"receipt_status": StringName(receipt.get("reason", receipt.get("status", &""))),
		"receipt_token": maxi(-1, int(receipt.get("token", lifecycle.get("token", -1)))),
		"receipt_operation_generation": maxi(0, int(operation.get("generation", 0))),
		"receipt_operation_sequence": maxi(0, int(operation.get("sequence", 0))),
	}
	var damage_revision_before := _damage_snapshot_revision
	var record_before := prior.duplicate(true)
	_damage_snapshot_revision += 1
	var next_record := prior.duplicate(true)
	next_record["damage_revision"] = _damage_snapshot_revision
	next_record["damage_server_tick"] = server_tick
	next_record["repair"] = repair_record
	_damage_authoritative_records[entity_id] = next_record
	var authoritative := get_authoritative_snapshot()
	var sections := authoritative.get("sections", {}) as Dictionary
	var canonical_tick := maxi(server_tick, maxi(0, int(authoritative.get("server_tick", -1))))
	var published := publish_snapshot(
		canonical_tick,
		(sections.get(&"movement", []) as Array).duplicate(true),
		[],
		(sections.get(&"respawn", []) as Array).duplicate(true)
	)
	if not bool(published.get("accepted", false)):
		_damage_snapshot_revision = damage_revision_before
		_damage_authoritative_records[entity_id] = record_before
		return _remember(published)
	var result := published.duplicate(true)
	result["status"] = &"repair_lifecycle_snapshot_published"
	result["repair"] = repair_record.duplicate(true)
	return _remember(result)


func tick_damage_recovery(entity_id: StringName, entity_generation: int, delta: float) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _damage_respawn.tick_recovery(
		AUTHORITY_PEER_ID, entity_id, entity_generation, delta
	)
	damage_respawn_result.emit(result.duplicate(true))
	return _remember(result)


func reserve_damage_respawn(
	entity_id: StringName,
	entity_generation: int,
	reservation: Dictionary
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _damage_respawn.reserve_respawn(
		AUTHORITY_PEER_ID, entity_id, entity_generation, reservation
	)
	damage_respawn_result.emit(result.duplicate(true))
	return _remember(result)


func commit_damage_respawn(
	entity_id: StringName,
	entity_generation: int,
	commit: Dictionary,
	component_reset: Dictionary
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _damage_respawn.commit_respawn(
		AUTHORITY_PEER_ID, entity_id, entity_generation, commit, component_reset
	)
	if bool(result.get("accepted", false)) and _damage_entities.has(entity_id):
		_damage_entities[entity_id]["entity_generation"] = int(result.get("entity_generation", entity_generation))
	damage_respawn_result.emit(result.duplicate(true))
	return _remember(result)


func get_damage_entity(entity_id: StringName) -> Dictionary:
	return _damage_respawn.get_entity_snapshot(entity_id)


func register_moving_interior_frame(frame_id: StringName, frame_generation: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _moving_interior.register_frame(
		AUTHORITY_PEER_ID, frame_id, frame_generation
	)
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func retire_moving_interior_frame(frame_id: StringName, frame_generation: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _moving_interior.retire_frame(
		AUTHORITY_PEER_ID, frame_id, frame_generation
	)
	if bool(result.get("accepted", false)):
		for peer_id_variant in _moving_occupants.keys():
			var peer_id := int(peer_id_variant)
			for released in result.get("released_occupancies", []) as Array:
				if int((released as Dictionary).get("peer_id", 0)) == peer_id:
					_moving_occupants.erase(peer_id)
					break
		moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func set_moving_interior_server_tick(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _moving_interior.set_server_tick(AUTHORITY_PEER_ID, server_tick)
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func register_moving_interior_occupancy(
	owner_peer_id: int,
	entity_id: StringName,
	entity_generation: int,
	frame_id: StringName,
	frame_generation: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if owner_peer_id != AUTHORITY_PEER_ID and not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _moving_interior.register_occupancy(
		AUTHORITY_PEER_ID, owner_peer_id, entity_id, entity_generation,
		frame_id, frame_generation
	)
	if bool(result.get("accepted", false)):
		_moving_occupants[owner_peer_id] = true
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


## Ends one entity's occupancy of a moving interior. The mirror of
## [method register_moving_interior_occupancy], and the server-side half of a
## release: `publish_moving_interior_release()` tells the other clients to stop
## drawing a crew member, but only this retires the authority's own record, so
## without it the entity id stays claimed and can never be re-registered under a
## fresh generation.
func retire_moving_interior_occupancy(
	entity_id: StringName,
	entity_generation: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _moving_interior.retire_occupancy(
		AUTHORITY_PEER_ID, entity_id, entity_generation
	)
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func handoff_moving_interior_sample(sample: Dictionary) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _moving_interior.handoff_latency_sample(
		AUTHORITY_PEER_ID, sample
	)
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func get_moving_interior_occupancy(entity_id: StringName) -> Dictionary:
	return _moving_interior.get_occupancy(entity_id)


## Publishes one server-captured moving-interior relationship to admitted peers.
## The relationship contract is the wire codec; this adapter only adds bounded
## revision/generation framing and never accepts a client publication.
func publish_moving_interior_snapshot(
	relationship_snapshot: Dictionary,
	recipients: Array = [],
	budget_tick: int = -1,
	priority: int = MOVING_INTERIOR_PRIORITY_NORMAL
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var relationship := MovingInteriorRelationship.from_dictionary(relationship_snapshot)
	if not relationship.is_valid():
		return _remember(_result(false, &"invalid_moving_interior_relationship", {
			"errors": relationship.get_validation_errors(),
		}))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		var peer_id := int(peer_variant)
		if peer_id <= 0 or not _peer_generations.has(peer_id):
			return _remember(_result(false, &"peer_not_admitted"))
	var generation := int(_migration.get_snapshot().get("migration_generation", 1))
	var logical_tick := relationship.get_server_tick() if budget_tick < 0 else budget_tick
	var next_revision := _moving_snapshot_revision + 1
	var packet := {
		"revision": next_revision,
		"server_tick": relationship.get_server_tick(),
		"migration_generation": generation,
		"relationship": relationship.get_snapshot(),
	}
	if Marshalls.variant_to_base64(packet).to_utf8_buffer().size() > MAX_MOVING_INTERIOR_PACKET_BYTES:
		return _remember(_result(false, &"moving_interior_packet_too_large"))
	_moving_snapshot_revision = next_revision
	var coalesced := 0
	for peer_variant in target_peers:
		var peer_id := int(peer_variant)
		var entity_id := relationship.get_entity_id()
		var prior: Dictionary = (_moving_recipient_entities.get(peer_id, {}) as Dictionary).get(entity_id, {}) as Dictionary
		var transition := prior.is_empty() or int(prior.get("entity_generation", 0)) != relationship.get_entity_generation()
		var budget := _moving_budget_decision(
			peer_id, packet, entity_id, logical_tick, transition, priority
		)
		if bool(budget.get("accepted", false)) and _peer != null:
			_send_moving_interior_packet(peer_id, packet)
		elif budget.get("status") == &"coalesced":
			coalesced += 1
	var result := _result(true, &"moving_interior_snapshot_coalesced" if coalesced == target_peers.size() and not target_peers.is_empty() else &"moving_interior_snapshot_published", {
		"revision": next_revision,
		"migration_generation": generation,
		"recipients": target_peers.size(),
		"coalesced": coalesced,
		"priority": priority,
		"packet": packet,
	})
	moving_interior_result.emit(result.duplicate(true))
	return _remember(result)


func publish_moving_interior_release(
	entity_id: StringName,
	entity_generation: int,
	recipients: Array = []
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if entity_id.is_empty() or entity_generation <= 0:
		return _remember(_result(false, &"invalid_moving_interior_release"))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	var packet := {"entity_id": entity_id, "entity_generation": entity_generation}
	var discarded := 0
	for peer_variant in target_peers:
		var peer_id := int(peer_variant)
		# A release has to retire this entity's *withheld* snapshot as well as the
		# ones already sent. The per-recipient budget parks a coalesced pose and
		# flushes it when the window rolls; left in place, that flush re-publishes a
		# crew member who has already left the cabin, and every other client stands
		# them back up mid-aisle for good. Reachable whenever a busy cabin is
		# coalescing, which is exactly when somebody is most likely to step out of it.
		var pending: Dictionary = _moving_recipient_pending.get(peer_id, {}) as Dictionary
		if pending.has(entity_id):
			pending.erase(entity_id)
			_moving_recipient_pending[peer_id] = pending
			discarded += 1
			if _moving_recipient_budgets.has(peer_id):
				_moving_recipient_budgets[peer_id]["pending_count"] = pending.size()
		var entities: Dictionary = _moving_recipient_entities.get(peer_id, {}) as Dictionary
		if entities.has(entity_id):
			entities.erase(entity_id)
			_moving_recipient_entities[peer_id] = entities
		if _peer != null:
			_send_moving_interior_release_packet(peer_id, packet)
	return _remember(_result(true, &"moving_interior_release_published", {
		"packet": packet,
		"discarded_pending": discarded,
	}))


func publish_moving_interior_resync(peer_id: int, budget_tick: int = -1) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var relationships: Array = []
	for relationship_key_variant in _seat_moving_relationships.keys():
		var relationship_key := String(relationship_key_variant)
		if not relationship_key.begins_with("%d:" % peer_id):
			continue
		relationships.append((_seat_moving_relationships[relationship_key_variant] as Dictionary).duplicate(true))
	if relationships.size() > 128:
		return _remember(_result(false, &"moving_interior_resync_capacity"))
	var prior_entities: Dictionary = _moving_recipient_entities.get(peer_id, {}) as Dictionary
	var current_entities: Dictionary = {}
	for relationship_variant in relationships:
		var relationship := relationship_variant as Dictionary
		current_entities[StringName(relationship.get("entity_id", &""))] = relationship.duplicate(true)
	var released_entities: Array = []
	for entity_variant in prior_entities.keys():
		if not current_entities.has(entity_variant):
			released_entities.append(StringName(entity_variant))
	var packet := {
		"authority_peer_id": AUTHORITY_PEER_ID,
		"recipient_peer_id": peer_id,
		"migration_generation": int(_migration.get_snapshot().get("migration_generation", 1)),
		"revision": maxi(1, _moving_snapshot_revision),
		"snapshot_revision": int(_moving_recipient_revisions.get(peer_id, 0)),
		"relationships": relationships,
		"released_entities": released_entities,
	}
	if Marshalls.variant_to_base64(packet).to_utf8_buffer().size() > MAX_MOVING_INTERIOR_PACKET_BYTES:
		return _remember(_result(false, &"moving_interior_packet_too_large"))
	var logical_tick := budget_tick if budget_tick >= 0 else int(_migration.get_snapshot().get("migration_generation", 1))
	var transition := not released_entities.is_empty()
	for entity_variant in current_entities.keys():
		var prior: Dictionary = prior_entities.get(entity_variant, {}) as Dictionary
		var current: Dictionary = current_entities[entity_variant] as Dictionary
		if prior.is_empty() or int(prior.get("entity_generation", 0)) != int(current.get("entity_generation", 0)):
			transition = true
	var budget := _moving_budget_decision(peer_id, packet, &"__resync__", logical_tick, transition)
	if bool(budget.get("accepted", false)) and _peer != null:
		_send_moving_interior_packet(peer_id, packet)
	if bool(budget.get("accepted", false)):
		_moving_recipient_entities[peer_id] = current_entities
	return _remember(_result(bool(budget.get("accepted", false)), budget.get("status", &"moving_interior_resync_published"), {
		"peer_id": peer_id,
		"relationship_count": relationships.size(),
		"released_count": released_entities.size(),
		"packet": packet,
	}))


## Installs (or, with an empty Callable, removes) the moving-interior transport
## shim described on `_moving_interior_transport_hook`. Only a test harness
## calls this; production never installs a hook.
func set_moving_interior_transport_hook(hook: Callable) -> Dictionary:
	_moving_interior_transport_hook = hook
	return _remember(_result(true, &"moving_interior_transport_hook_set", {
		"installed": not hook.is_null(),
	}))


## Second half of the shim: hands a previously withheld relationship packet to
## the real authority RPC. Server-only, and it publishes nothing new.
func deliver_moving_interior_wire_packet(peer_id: int, wire: Dictionary) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if _peer == null or not _peer_generations.has(peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	if wire.has("relationship"):
		_broadcast_moving_interior_snapshot.rpc_id(peer_id, wire)
	elif wire.has("entity_id"):
		_broadcast_moving_interior_release.rpc_id(peer_id, wire)
	else:
		return _remember(_result(false, &"invalid_moving_interior_snapshot"))
	return _remember(_result(true, &"moving_interior_wire_delivered", {"peer_id": peer_id}))


## Every peer this session has admitted. One fresh array per call, so a caller
## that needs it every tick pairs it with [method get_admitted_peer_epoch] and
## only rebuilds when that integer moves.
func get_admitted_peer_ids() -> Array:
	return _peer_generations.keys()


## Bumped by every admission and every departure, and by nothing else. A
## per-tick publisher compares this instead of rebuilding a recipient list for a
## membership that has not changed.
func get_admitted_peer_epoch() -> int:
	return _peer_admission_epoch


func get_moving_interior_budget_snapshot(peer_id: int = 0) -> Dictionary:
	if peer_id > 0:
		return (_moving_recipient_budgets.get(peer_id, {}) as Dictionary).duplicate(true)
	return _moving_recipient_budgets.duplicate(true)


## A release is the relationship stream's own tombstone, so it takes the same
## ordered path as the snapshots it retires. Production sends both directly.
func _send_moving_interior_release_packet(peer_id: int, packet: Dictionary) -> void:
	if _moving_interior_transport_hook.is_null():
		# Simultaneous departures can reset a native link before its queued
		# disconnect callback removes the corresponding admission record.
		if not _native_recipient_is_connected(peer_id):
			return
		_broadcast_moving_interior_release.rpc_id(peer_id, packet)
	else:
		_moving_interior_transport_hook.call(peer_id, packet.duplicate(true))


## Admission cleanup can lag native ENet disconnection by a poll. Never send
## to that retired channel; the logical disconnect owner still retires claims.
func _native_recipient_is_connected(peer_id: int) -> bool:
	if _peer == null or not multiplayer.get_peers().has(peer_id):
		return false
	# get_peer() itself logs an error after a force-close removes its native
	# mapping. The connection callback retained this exact link while valid.
	var link := _native_peer_links.get(peer_id) as ENetPacketPeer
	return link != null and link.get_state() == ENetPacketPeer.STATE_CONNECTED


func _send_moving_interior_packet(peer_id: int, packet: Dictionary) -> void:
	# Test transport hooks retain their existing relationship-delivery path.
	# Resync always uses native RPC. Skip before consuming pending work or a
	# recipient revision: nothing was delivered on a disconnected transport.
	if (not packet.has("relationship") or _moving_interior_transport_hook.is_null()) \
			and not _native_recipient_is_connected(peer_id):
		return
	var wire := packet.duplicate(true)
	if wire.has("relationship"):
		var revision := int(_moving_recipient_revisions.get(peer_id, 0)) + 1
		_moving_recipient_revisions[peer_id] = revision
		wire["revision"] = revision
		var relationship := wire.relationship as Dictionary
		var entity_id := StringName(relationship.get("entity_id", &""))
		var pending: Dictionary = _moving_recipient_pending.get(peer_id, {}) as Dictionary
		pending.erase(entity_id)
		_moving_recipient_pending[peer_id] = pending
		if _moving_recipient_budgets.has(peer_id):
			_moving_recipient_budgets[peer_id]["pending_count"] = pending.size()
		if _moving_interior_transport_hook.is_null():
			_broadcast_moving_interior_snapshot.rpc_id(peer_id, wire)
		else:
			_moving_interior_transport_hook.call(peer_id, wire.duplicate(true))
	else:
		# Resync records form one authority baseline, irrespective of their count
		# and their independently advancing entity ticks.
		wire["snapshot_revision"] = int(_moving_recipient_revisions.get(peer_id, 0))
		_send_moving_interior_resync.rpc_id(peer_id, wire)


func _moving_budget_decision(
	peer_id: int,
	packet: Dictionary,
	entity_id: StringName,
	logical_tick: int,
	transition: bool,
	priority: int = MOVING_INTERIOR_PRIORITY_NORMAL
) -> Dictionary:
	var size_bytes := Marshalls.variant_to_base64(packet).to_utf8_buffer().size()
	if size_bytes > MAX_MOVING_INTERIOR_PACKET_BYTES:
		return _result(false, &"moving_interior_packet_too_large")
	var state: Dictionary = _moving_recipient_budgets.get(peer_id, {}) as Dictionary
	if state.is_empty():
		state = {"window_tick": logical_tick, "snapshot_count": 0, "byte_count": 0,
			"coalesced_count": 0, "transition_count": 0, "forced_transition_count": 0,
			"forced_priority_count": 0, "pending_count": 0}
	elif logical_tick < int(state.get("window_tick", logical_tick)):
		return _result(false, &"stale_moving_interior_budget_tick")
	elif logical_tick >= int(state.get("window_tick", logical_tick)) + MOVING_INTERIOR_BUDGET_WINDOW_TICKS:
		state["window_tick"] = logical_tick
		state["snapshot_count"] = 0
		state["byte_count"] = 0
		var pending: Dictionary = _moving_recipient_pending.get(peer_id, {}) as Dictionary
		for pending_entity in pending.keys():
			var pending_packet := pending[pending_entity] as Dictionary
			var pending_size := Marshalls.variant_to_base64(pending_packet).to_utf8_buffer().size()
			if int(state.snapshot_count) >= MOVING_INTERIOR_MAX_SNAPSHOTS_PER_WINDOW \
					or int(state.byte_count) + pending_size > MOVING_INTERIOR_MAX_BYTES_PER_WINDOW:
				break
			if _peer != null:
				_send_moving_interior_packet(peer_id, pending_packet)
			state.snapshot_count = int(state.snapshot_count) + 1
			state.byte_count = int(state.byte_count) + pending_size
			pending.erase(pending_entity)
		state.pending_count = pending.size()
		_moving_recipient_pending[peer_id] = pending
	if int(state.snapshot_count) >= MOVING_INTERIOR_MAX_SNAPSHOTS_PER_WINDOW \
			or int(state.byte_count) + size_bytes > MOVING_INTERIOR_MAX_BYTES_PER_WINDOW:
		if transition or priority >= MOVING_INTERIOR_PRIORITY_CRITICAL:
			# A generation transition and a secured-occupancy snapshot are the two
			# things a full window may not swallow. Both are sent now and counted, so
			# an over-budget window stays visible in the audit rather than silent.
			if transition:
				state.forced_transition_count = int(state.get("forced_transition_count", 0)) + 1
			else:
				state.forced_priority_count = int(state.get("forced_priority_count", 0)) + 1
		else:
			var pending: Dictionary = _moving_recipient_pending.get(peer_id, {}) as Dictionary
			pending[entity_id] = packet.duplicate(true)
			_moving_recipient_pending[peer_id] = pending
			state.coalesced_count = int(state.get("coalesced_count", 0)) + 1
			state.pending_count = pending.size()
			_moving_recipient_budgets[peer_id] = state
			return _result(false, &"coalesced", {"pending_count": pending.size()})
	if transition:
		state.transition_count = int(state.get("transition_count", 0)) + 1
	state.snapshot_count = int(state.snapshot_count) + 1
	state.byte_count = int(state.byte_count) + size_bytes
	_moving_recipient_budgets[peer_id] = state
	if entity_id != &"__resync__":
		var entities: Dictionary = _moving_recipient_entities.get(peer_id, {}) as Dictionary
		var relationship: Dictionary = packet.get("relationship", {}) as Dictionary
		entities[entity_id] = relationship.duplicate(true)
		_moving_recipient_entities[peer_id] = entities
	return _result(true, &"sent", {"bytes": size_bytes})


func register_owned_ship(
	ship_id: StringName,
	ship_generation: int,
	owner_peer_id: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if owner_peer_id > 0 and not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _ship_ownership.register_ship(
		AUTHORITY_PEER_ID, ship_id, ship_generation, owner_peer_id
	)
	if bool(result.get("accepted", false)):
		_ownership_transition_states[ship_id] = &"owned" if owner_peer_id > 0 else &"released"
	ship_ownership_result.emit(result.duplicate(true))
	return _remember(result)


func claim_ship_for_peer(
	claimant_peer_id: int,
	ship_id: StringName,
	ship_generation: int,
	request_sequence: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(claimant_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _ship_ownership.claim(
		AUTHORITY_PEER_ID, claimant_peer_id, ship_id, ship_generation, request_sequence
	)
	if bool(result.get("accepted", false)):
		_ownership_transition_states[ship_id] = &"owned"
	ship_ownership_result.emit(result.duplicate(true))
	return _remember(result)


func transfer_owned_ship(
	from_peer_id: int,
	to_peer_id: int,
	ship_id: StringName,
	ship_generation: int,
	request_sequence: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(from_peer_id) or not _peer_generations.has(to_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _ship_ownership.transfer(
		AUTHORITY_PEER_ID, from_peer_id, to_peer_id, ship_id, ship_generation, request_sequence
	)
	if bool(result.get("accepted", false)):
		_ownership_transition_states[ship_id] = &"transferred"
	ship_ownership_result.emit(result.duplicate(true))
	return _remember(result)


func release_owned_ship(
	owner_peer_id: int,
	ship_id: StringName,
	ship_generation: int,
	request_sequence: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _ship_ownership.release(
		AUTHORITY_PEER_ID, owner_peer_id, ship_id, ship_generation, request_sequence
	)
	if bool(result.get("accepted", false)):
		_ownership_transition_states[ship_id] = &"released"
	ship_ownership_result.emit(result.duplicate(true))
	return _remember(result)


func get_owned_ship(ship_id: StringName) -> Dictionary:
	return _ship_ownership.get_ship_snapshot(ship_id)


## The physical engineer binding, rather than pilot ownership, admits this
## role. All requests use the same authenticated, replay/rate limited envelope.
func send_engineer_intent(payload: Dictionary) -> Dictionary:
	if is_server() or not _configured:
		return _result(false, &"client_required")
	var queued: Error = rpc_id(AUTHORITY_PEER_ID, &"_receive_engineer_intent", _make_secure_rpc_packet(&"engineer", payload))
	return _result(queued == OK, &"queued" if queued == OK else &"queue_failed")


func publish_planetary_journey_state(state: Dictionary, reliable: bool = false, recipient: int = 0) -> Dictionary:
	if not is_server():
		return _result(false, &"authority_required")
	_planetary_journey_revision += 1
	for peer_id in get_admitted_peer_ids():
		if recipient > 0 and peer_id != recipient:
			continue
		var packet := state.duplicate(true)
		packet["recipient_peer_id"] = peer_id
		packet["peer_generation"] = int(_peer_generations[peer_id])
		packet["session_generation"] = int(_transport.get_snapshot().session_generation)
		packet["migration_generation"] = int(_migration.get_snapshot().migration_generation)
		packet["revision"] = _planetary_journey_revision
		if reliable:
			_broadcast_planetary_journey_bootstrap.rpc_id(peer_id, packet)
		else:
			_broadcast_planetary_journey_focus.rpc_id(peer_id, packet)
	return _result(true, &"published")


func send_planetary_journey_ready(payload: Dictionary) -> Dictionary:
	if is_server() or not _configured:
		return _result(false, &"client_required")
	_receive_planetary_journey_ready.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"planetary_ready", payload))
	return _result(true, &"queued")


@rpc("any_peer", "call_remote", "reliable", 0)
func _receive_planetary_journey_ready(wire: Dictionary) -> void:
	if not is_server():
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(peer_id, wire, &"planetary_ready")
	if not payload.is_empty():
		planetary_journey_ready_received.emit(peer_id, payload)


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_planetary_journey_bootstrap(packet: Dictionary) -> void:
	_consume_planetary_journey_state(packet)


@rpc("authority", "call_remote", "unreliable_ordered", 0)
func _broadcast_planetary_journey_focus(packet: Dictionary) -> void:
	_consume_planetary_journey_state(packet)


func _consume_planetary_journey_state(packet: Dictionary) -> void:
	if is_server() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	if int(packet.get("recipient_peer_id", 0)) != multiplayer.get_unique_id() \
			or int(packet.get("peer_generation", 0)) != _next_peer_generation - 1 \
			or int(packet.get("session_generation", 0)) != int(_transport.get_snapshot().session_generation) \
			or int(packet.get("migration_generation", 0)) != int(_migration.get_snapshot().migration_generation) \
			or int(packet.get("revision", 0)) <= _planetary_journey_revision:
		return
	_planetary_journey_revision = int(packet.revision)
	planetary_journey_state_received.emit(packet.duplicate(true))


func publish_engineer_snapshot(peer_id: int, snapshot: Dictionary) -> Dictionary:
	if not is_server() or not _peer_generations.has(peer_id):
		return _result(false, &"peer_not_admitted")
	if not _native_recipient_is_connected(peer_id):
		return _result(false, &"peer_not_connected")
	var packet := snapshot.duplicate(true)
	packet["recipient_peer_id"] = peer_id
	packet["peer_generation"] = int(_peer_generations[peer_id])
	packet["session_generation"] = int(_transport.get_snapshot().session_generation)
	packet["migration_generation"] = int(_migration.get_snapshot().migration_generation)
	_engineer_snapshot_revision += 1
	packet["revision"] = _engineer_snapshot_revision
	packet["server_tick"] = get_boarding_server_tick()
	_broadcast_engineer_snapshot.rpc_id(peer_id, packet)
	return _result(true, &"published")


func get_engineer_replica_snapshot() -> Dictionary:
	return _engineer_replica_snapshot.duplicate(true)


@rpc("any_peer", "call_remote", "reliable", 0)
func _receive_engineer_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(peer_id, wire, &"engineer")
	if not payload.is_empty():
		engineer_intent_requested.emit(peer_id, payload)


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_engineer_snapshot(packet: Dictionary) -> void:
	if is_server() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	if int(packet.get("recipient_peer_id", 0)) != multiplayer.get_unique_id() \
			or int(packet.get("peer_generation", 0)) != _next_peer_generation - 1 \
			or int(packet.get("session_generation", 0)) != int(_transport.get_snapshot().session_generation) \
			or int(packet.get("migration_generation", 0)) != int(_migration.get_snapshot().migration_generation) \
			or int(packet.get("revision", 0)) <= _engineer_snapshot_revision:
		return
	_engineer_snapshot_revision = int(packet.revision)
	_engineer_replica_snapshot = packet.duplicate(true)
	_note_boarding_server_tick_heard(int(packet.get("server_tick", 0)))
	engineer_snapshot_received.emit(packet.duplicate(true))


## Only the host physical Bulwark chair binding admits siege-lance requests.
func send_gunner_intent(payload: Dictionary) -> Dictionary:
	if is_server() or not _configured:
		return _result(false, &"client_required")
	_receive_gunner_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"gunner", payload))
	return _result(true, &"queued")


func publish_gunner_snapshot(peer_id: int, snapshot: Dictionary) -> Dictionary:
	if not is_server() or not _peer_generations.has(peer_id):
		return _result(false, &"peer_not_admitted")
	if not _native_recipient_is_connected(peer_id):
		return _result(false, &"peer_not_connected")
	var packet := snapshot.duplicate(true)
	packet["recipient_peer_id"] = peer_id
	packet["peer_generation"] = int(_peer_generations[peer_id])
	packet["session_generation"] = int(_transport.get_snapshot().session_generation)
	packet["migration_generation"] = int(_migration.get_snapshot().migration_generation)
	_gunner_snapshot_revision += 1
	packet["revision"] = _gunner_snapshot_revision
	packet["server_tick"] = get_boarding_server_tick()
	_broadcast_gunner_snapshot.rpc_id(peer_id, packet)
	return _result(true, &"published")


func get_gunner_replica_snapshot() -> Dictionary:
	return _gunner_replica_snapshot.duplicate(true)


@rpc("any_peer", "call_remote", "reliable", 0)
func _receive_gunner_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(peer_id, wire, &"gunner")
	if not payload.is_empty():
		gunner_intent_requested.emit(peer_id, payload)


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_gunner_snapshot(packet: Dictionary) -> void:
	if is_server() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	if int(packet.get("recipient_peer_id", 0)) != multiplayer.get_unique_id() \
			or int(packet.get("peer_generation", 0)) != _next_peer_generation - 1 \
			or int(packet.get("session_generation", 0)) != int(_transport.get_snapshot().session_generation) \
			or int(packet.get("migration_generation", 0)) != int(_migration.get_snapshot().migration_generation) \
			or int(packet.get("revision", 0)) <= _gunner_snapshot_revision:
		return
	_gunner_snapshot_revision = int(packet.revision)
	_gunner_replica_snapshot = packet.duplicate(true)
	_note_boarding_server_tick_heard(int(packet.get("server_tick", 0)))
	gunner_snapshot_received.emit(packet.duplicate(true))


## Physical passenger confirmation; no occupancy claim or action RPC is exposed.
func publish_passenger_snapshot(peer_id: int, snapshot: Dictionary) -> Dictionary:
	if not is_server() or not _peer_generations.has(peer_id):
		return _result(false, &"peer_not_admitted")
	if not _native_recipient_is_connected(peer_id):
		return _result(false, &"peer_not_connected")
	var packet := snapshot.duplicate(true)
	packet["recipient_peer_id"] = peer_id
	packet["peer_generation"] = int(_peer_generations[peer_id])
	packet["session_generation"] = int(_transport.get_snapshot().session_generation)
	packet["migration_generation"] = int(_migration.get_snapshot().migration_generation)
	_passenger_snapshot_revision += 1
	packet["revision"] = _passenger_snapshot_revision
	packet["server_tick"] = get_boarding_server_tick()
	_broadcast_passenger_snapshot.rpc_id(peer_id, packet)
	return _result(true, &"published")


func get_passenger_replica_snapshot() -> Dictionary:
	return _passenger_replica_snapshot.duplicate(true)


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_passenger_snapshot(packet: Dictionary) -> void:
	if is_server() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	if int(packet.get("recipient_peer_id", 0)) != multiplayer.get_unique_id() \
			or int(packet.get("peer_generation", 0)) != _next_peer_generation - 1 \
			or int(packet.get("session_generation", 0)) != int(_transport.get_snapshot().session_generation) \
			or int(packet.get("migration_generation", 0)) != int(_migration.get_snapshot().migration_generation) \
			or int(packet.get("revision", 0)) <= _passenger_snapshot_revision:
		return
	_passenger_snapshot_revision = int(packet.revision)
	_passenger_replica_snapshot = packet.duplicate(true)
	_note_boarding_server_tick_heard(int(packet.get("server_tick", 0)))


## Immediate terminal response for one fully validated original navigator
## request. This never replaces passenger state or accepted crew publication.
func publish_navigator_request_result(peer_id: int, request: Dictionary, result: Dictionary) -> Dictionary:
	if not is_server() or not _peer_generations.has(peer_id):
		return _result(false, &"peer_not_admitted")
	var packet := {"request": request.duplicate(true), "result": result.duplicate(true),
		"recipient_peer_id": peer_id, "peer_generation": int(_peer_generations[peer_id]),
		"session_generation": int(_transport.get_snapshot().session_generation),
		"migration_generation": int(_migration.get_snapshot().migration_generation),
		"server_tick": get_boarding_server_tick()}
	_receive_navigator_request_result.rpc_id(peer_id, packet)
	return _result(true, &"published")


@rpc("authority", "call_remote", "reliable", 0)
func _receive_navigator_request_result(packet: Dictionary) -> void:
	if is_server() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	if int(packet.get("recipient_peer_id", 0)) != multiplayer.get_unique_id() \
			or int(packet.get("peer_generation", 0)) != _next_peer_generation - 1 \
			or int(packet.get("session_generation", 0)) != int(_transport.get_snapshot().session_generation) \
			or int(packet.get("migration_generation", 0)) != int(_migration.get_snapshot().migration_generation) \
			or not packet.get("request") is Dictionary or not packet.get("result") is Dictionary:
		return
	navigator_request_result_received.emit(packet.duplicate(true))


func register_crew_seat(
	seat_id: StringName,
	vessel_id: StringName,
	role: StringName,
	frame_id: StringName = &"",
	seat_generation: int = 1
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if _ship_ownership.get_ship_snapshot(vessel_id).is_empty():
		return _remember(_result(false, &"unknown_ship"))
	var result: Dictionary = _seat_authority.register_seat(
		seat_id, vessel_id, role, frame_id, seat_generation
	)
	if bool(result.get("accepted", false)):
		_boarding_transition_states[seat_id] = &"released"
	seat_occupancy_result.emit(result.duplicate(true))
	return _remember(result)


func claim_crew_seat(
	occupant_peer_id: int,
	avatar_id: StringName,
	seat_id: StringName,
	requested_role: StringName,
	request_sequence: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(occupant_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var seat: Dictionary = _seat_authority.get_snapshot()
	var seat_record: Dictionary = {}
	for candidate in seat.get("seats", []) as Array:
		if StringName((candidate as Dictionary).get("seat_id", &"")) == seat_id:
			seat_record = candidate as Dictionary
			break
	if seat_record.is_empty():
		return _remember(_result(false, &"unknown_seat"))
	var ship: Dictionary = _ship_ownership.get_ship_snapshot(StringName(seat_record.get("vessel_id", &"")))
	if int(ship.get("owner_peer_id", 0)) != occupant_peer_id:
		return _remember(_result(false, &"ship_owner_mismatch"))
	var frame_status := _validate_seat_moving_frame(seat_record)
	if not frame_status.is_empty():
		return _remember(_result(false, frame_status))
	var result: Dictionary = _seat_authority.claim(
		AUTHORITY_PEER_ID, occupant_peer_id, avatar_id, seat_id, requested_role, request_sequence
	)
	if bool(result.get("accepted", false)):
		_boarding_transition_states[seat_id] = &"boarded"
		var assignment: Dictionary = result.get("assignment", {}) as Dictionary
		var relationship := _relationship_for_seat_assignment(assignment)
		_seat_moving_relationships[_seat_relationship_key(occupant_peer_id, avatar_id)] = relationship.get_snapshot()
		result["moving_interior_relationship"] = relationship.get_snapshot()
	seat_occupancy_result.emit(result.duplicate(true))
	return _remember(result)


func release_crew_seat(
	occupant_peer_id: int,
	avatar_id: StringName,
	seat_id: StringName,
	request_sequence: int,
	seat_generation: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(occupant_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _seat_authority.release(
		AUTHORITY_PEER_ID, occupant_peer_id, avatar_id, seat_id, request_sequence, seat_generation
	)
	if bool(result.get("accepted", false)):
		_boarding_transition_states[seat_id] = &"released"
		_seat_moving_relationships.erase(_seat_relationship_key(occupant_peer_id, avatar_id))
		_crew_roles.release_avatar(AUTHORITY_PEER_ID, occupant_peer_id,
			int(_peer_generations.get(occupant_peer_id, 0)), avatar_id)
		_crew_commands.release_avatar(AUTHORITY_PEER_ID, occupant_peer_id,
			int(_peer_generations.get(occupant_peer_id, 0)), avatar_id)
	seat_occupancy_result.emit(result.duplicate(true))
	return _remember(result)


func transfer_crew_seat(
	from_peer_id: int,
	to_peer_id: int,
	avatar_id: StringName,
	seat_id: StringName,
	request_sequence: int,
	seat_generation: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(from_peer_id) or not _peer_generations.has(to_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _seat_authority.transfer(
		AUTHORITY_PEER_ID, from_peer_id, to_peer_id, avatar_id, seat_id, request_sequence, seat_generation
	)
	if bool(result.get("accepted", false)):
		_boarding_transition_states[seat_id] = &"transferred"
		var relationship_key := _seat_relationship_key(from_peer_id, avatar_id)
		var relationship: Dictionary = _seat_moving_relationships.get(relationship_key, {}) as Dictionary
		_seat_moving_relationships.erase(relationship_key)
		if not relationship.is_empty():
			_seat_moving_relationships[_seat_relationship_key(to_peer_id, avatar_id)] = relationship
	seat_occupancy_result.emit(result.duplicate(true))
	return _remember(result)


func get_crew_assignment(occupant_peer_id: int, avatar_id: StringName) -> Dictionary:
	return _seat_authority.get_assignment(occupant_peer_id, avatar_id)


func get_crew_moving_interior_relationship(occupant_peer_id: int, avatar_id: StringName) -> Dictionary:
	return (_seat_moving_relationships.get(
		_seat_relationship_key(occupant_peer_id, avatar_id), {}
	) as Dictionary).duplicate(true)


func accept_crew_role_intent(
	peer_id: int,
	peer_generation: int,
	avatar_id: StringName,
	requested_role: StringName,
	request_sequence: int,
	ship_id: StringName = &"",
	ship_generation: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _crew_roles.accept_role_intent(
		AUTHORITY_PEER_ID, peer_id, peer_generation, avatar_id, requested_role, request_sequence,
		ship_id, ship_generation
	)
	crew_role_result.emit(result.duplicate(true))
	return _remember(result)


func get_crew_role_snapshot() -> Dictionary:
	return _crew_roles.get_snapshot()


func send_crew_role_intent(
	avatar_id: StringName,
	requested_role: StringName,
	request_sequence: int,
	ship_id: StringName = &"",
	ship_generation: int = 0
) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured or avatar_id.is_empty() or request_sequence <= 0:
		return _remember(_result(false, &"invalid_role_intent"))
	_receive_crew_role_intent.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"crew_role", {
		"avatar_id": avatar_id,
		"requested_role": requested_role,
		"request_sequence": request_sequence,
		"ship_id": ship_id,
		"ship_generation": ship_generation,
	}))
	return _remember(_result(true, &"queued"))


func accept_crew_command(
	peer_id: int,
	peer_generation: int,
	avatar_id: StringName,
	action: StringName,
	request_sequence: int,
	server_tick: int,
	payload: Dictionary,
	ship_id: StringName = &"",
	ship_generation: int = 0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _crew_commands.accept_command(
		AUTHORITY_PEER_ID, peer_id, peer_generation, avatar_id, action,
		request_sequence, server_tick, payload, ship_id, ship_generation
	)
	crew_command_result.emit(result.duplicate(true))
	return _remember(result)


func get_crew_command_snapshot() -> Dictionary:
	return _crew_commands.get_snapshot()


func send_crew_command(
	avatar_id: StringName,
	action: StringName,
	request_sequence: int,
	server_tick: int,
	payload: Dictionary,
	ship_id: StringName = &"",
	ship_generation: int = 0
) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not _configured or avatar_id.is_empty() or action.is_empty() \
		or request_sequence <= 0 or server_tick < 0:
		return _remember(_result(false, &"invalid_crew_command"))
	_receive_crew_command.rpc_id(AUTHORITY_PEER_ID, _make_secure_rpc_packet(&"crew_command", {
		"avatar_id": avatar_id,
		"action": action,
		"request_sequence": request_sequence,
		"server_tick": server_tick,
		"ship_id": ship_id,
		"ship_generation": ship_generation,
		"payload": payload.duplicate(true),
	}))
	return _remember(_result(true, &"queued"))


func rotate_session_migration(next_package_generation: int = -1) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	for value in _migration.get_snapshot().get("peers", []):
		var peer := value as Dictionary
		if bool(peer.get("rebind_required", false)) \
				and _has_current_migration_attachment(int(peer.get("peer_id", 0))):
			# Serialize epochs while a real retained attachment awaits its new
			# authenticated hello; a second notice cannot overtake that offer.
			return _remember(_result(false, &"rebind_pending"))
	_migration_captured_peers.clear()
	migration_preparing.emit()
	var result: Dictionary = _migration.rotate_server(AUTHORITY_PEER_ID, next_package_generation)
	if bool(result.get("accepted", false)):
		var migration_generation: int = int(result.migration_generation)
		_crew_roles.reset_migration(AUTHORITY_PEER_ID, migration_generation)
		_crew_commands.reset_migration(AUTHORITY_PEER_ID, migration_generation)
		_moving_snapshot_revision = 0
		_moving_recipient_budgets.clear()
		_moving_recipient_entities.clear()
		_moving_recipient_pending.clear()
		_moving_recipient_revisions.clear()
		_projectile_snapshot_revision = 0
		_projectile_recipient_budgets.clear()
		_projectile_recipient_pending.clear()
		_projectile_published_generations.clear()
		_reset_projectile_replica_state(
			int(_migration.get_snapshot().get("migration_generation", 1))
		)
		_reset_peer_keepalive_deadlines(Time.get_ticks_msec())
		# Deliver the accepted epoch before the next role/relationship packet.
		# This mirrors metadata only; retained attachment rebind stays owned
		# by the existing server migration contract.
		var epoch: Dictionary = _migration.get_snapshot()
		for peer_id in _peer_generations:
			_broadcast_session_migration.rpc_id(int(peer_id), {
				"recipient_peer_id": int(peer_id), "peer_generation": int(_peer_generations[peer_id]),
				"transport_session_generation": int(_transport.get_snapshot().session_generation),
				"protocol_version": int(epoch.protocol_version), "package_generation": int(epoch.package_generation),
				"session_generation": int(epoch.session_generation), "migration_generation": int(epoch.migration_generation),
				"rebind_available": _has_current_migration_attachment(int(peer_id)),
			})
	migration_result.emit(result.duplicate(true))
	return _remember(result)


func _has_current_migration_attachment(peer_id: int) -> bool:
	if not _migration_captured_peers.has(peer_id):
		return false
	var attachment: Dictionary = _migration.get_peer(peer_id).get("attachment", {})
	if attachment.is_empty():
		return false
	var interest: Dictionary = (_lifecycle.get_snapshot().lifecycle.peer_interest as Dictionary).get(peer_id, {})
	if interest != attachment.get("interest", {}):
		return false
	# Retained metadata is never an occupancy grant. Only a still-held boarding
	# receipt can reopen the transport through the migration rebind owner.
	for value in _boarding.get_snapshot().get("occupancies", []):
		var occupancy := value as Dictionary
		if int(occupancy.get("peer_id", 0)) == peer_id \
				and occupancy.get("seat_id") == attachment.seat.seat_id \
				and occupancy.get("seat_generation") == attachment.seat.seat_generation \
				and occupancy.get("ship_id") == attachment.ship.ship_id \
				and occupancy.get("ship_generation") == attachment.ship.ship_generation:
			return true
	return false


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_session_migration(packet: Dictionary) -> void:
	if is_server() or not _configured or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	var fields := ["recipient_peer_id", "peer_generation", "transport_session_generation", "protocol_version", "package_generation", "session_generation", "migration_generation"]
	if packet.size() != fields.size() + 1 or not packet.get("rebind_available") is bool:
		return
	for field in fields:
		if not packet.get(field) is int or int(packet[field]) <= 0 or int(packet[field]) > 9007199254740991:
			return
	var prior: Dictionary = _migration.get_snapshot()
	if int(packet.recipient_peer_id) != multiplayer.get_unique_id() \
			or int(packet.peer_generation) != _next_peer_generation - 1 \
			or int(packet.transport_session_generation) != int(_transport.get_snapshot().session_generation) \
			or int(packet.protocol_version) != int(prior.protocol_version) \
			or int(packet.package_generation) != _handshake_package_generation \
			or int(packet.session_generation) != int(prior.session_generation) + 1 \
			or int(packet.migration_generation) != int(prior.migration_generation) + 1:
		return
	_adopt_client_migration_epoch(int(packet.protocol_version), packet)
	migration_result.emit(_result(true, &"server_rotation_presented", {
		"migration_generation": int(packet.migration_generation), "presentation_only": true,
	}))
	if bool(packet.rebind_available):
		_send_peer_hello()


func _adopt_client_migration_epoch(protocol_version: int, epoch: Dictionary) -> void:
	_migration = SessionMigration.new(AUTHORITY_PEER_ID, protocol_version,
		int(epoch.package_generation), int(epoch.session_generation), int(epoch.migration_generation))
	_reset_moving_interior_jitter(int(epoch.migration_generation))
	_engineer_replica_snapshot.clear()
	_gunner_replica_snapshot.clear()
	_passenger_replica_snapshot.clear()
	_passenger_snapshot_revision = 0


func accept_migration_packet(source_peer_id: int, packet: Dictionary) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _migration.accept_packet(source_peer_id, packet)
	migration_result.emit(result.duplicate(true))
	return _remember(result)


func _reset_peer_keepalive_deadlines(now_milliseconds: int) -> void:
	for peer_variant in _peer_generations.keys():
		_peer_keepalive_deadlines[int(peer_variant)] = now_milliseconds + _keepalive_timeout_milliseconds


func rebind_migration_peer(source_peer_id: int, packet: Dictionary) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _migration.rebind_peer(source_peer_id, packet)
	migration_result.emit(result.duplicate(true))
	return _remember(result)


func bind_migration_attachment(
	peer_id: int,
	peer_generation: int,
	seat_id: StringName,
	seat_generation: int,
	ship_id: StringName,
	ship_generation: int,
	interest_center: Vector3,
	interest_radius: float,
	interest_max_entities: int = 512
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _migration.bind_attachment(
		AUTHORITY_PEER_ID, peer_id, peer_generation, seat_id, seat_generation,
		ship_id, ship_generation, interest_center, interest_radius, interest_max_entities
	)
	if bool(result.get("accepted", false)):
		_migration_captured_peers[peer_id] = true
	migration_result.emit(result.duplicate(true))
	return _remember(result)


func set_peer_lifecycle_interest(peer_id: int, peer_generation: int,
	center: Vector3, radius: float, max_entities: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_lifecycle.set_interest(AUTHORITY_PEER_ID, peer_id, peer_generation,
		center, radius, max_entities))


func get_migration_snapshot() -> Dictionary:
	var snapshot: Dictionary = _migration.get_snapshot()
	snapshot["latest_snapshot_revision"] = _latest_snapshot_revision
	return snapshot.duplicate(true)


func register_prediction_entity(
	owner_peer_id: int,
	entity_id: StringName,
	entity_generation: int
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _peer_generations.has(owner_peer_id):
		return _remember(_result(false, &"peer_not_admitted"))
	var result: Dictionary = _prediction.register_entity(
		AUTHORITY_PEER_ID, entity_id, entity_generation, owner_peer_id
	)
	if bool(result.get("accepted", false)):
		_prediction_entities[entity_id] = {
			"owner_peer_id": owner_peer_id,
			"entity_generation": entity_generation,
		}
	prediction_correction_result.emit(result.duplicate(true))
	return _remember(result)


func publish_prediction_snapshot(
	entity_id: StringName,
	entity_generation: int,
	server_tick: int,
	event_sequence: int,
	position: Vector3,
	velocity: Vector3
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _prediction_entities.has(entity_id):
		return _remember(_result(false, &"unknown_entity"))
	var entity: Dictionary = _prediction_entities[entity_id]
	var owner_peer_id := int(entity.get("owner_peer_id", 0))
	var snapshot := PredictionGuard.create_snapshot(
		AUTHORITY_PEER_ID, entity_id, entity_generation, owner_peer_id,
		server_tick, event_sequence, position, velocity
	)
	var packet := {
		"snapshot": snapshot,
		"migration_generation": int(_migration.get_snapshot().get("migration_generation", 0)),
	}.duplicate(true)
	_broadcast_prediction_correction.rpc(packet)
	prediction_correction_result.emit({"accepted": true, "status": &"snapshot_published", "packet": packet}.duplicate(true))
	return _remember({"accepted": true, "status": &"snapshot_published", "packet": packet})


func apply_prediction_correction(
	client_tick: int,
	predicted_state: Dictionary,
	packet: Dictionary
) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	if not packet.has("snapshot") or not packet.has("migration_generation"):
		return _remember(_result(false, &"invalid_prediction_packet"))
	if int(packet.get("migration_generation", -1)) != int(_migration.get_snapshot().get("migration_generation", 0)):
		return _remember(_result(false, &"stale_migration_generation"))
	var snapshot: Dictionary = packet.get("snapshot", {}) as Dictionary
	var entity_id := StringName(snapshot.get("entity_id", &""))
	var entity_generation := int(snapshot.get("entity_generation", 0))
	var owner_peer_id := int(snapshot.get("owner_peer_id", 0))
	if owner_peer_id != multiplayer.get_unique_id():
		return _remember(_result(false, &"owner_mismatch"))
	if _prediction.get_entity_snapshot(entity_id).is_empty():
		_prediction.register_entity(AUTHORITY_PEER_ID, entity_id, entity_generation, owner_peer_id)
	var result: Dictionary = _prediction.accept_snapshot(
		AUTHORITY_PEER_ID, owner_peer_id, client_tick, predicted_state, snapshot
	)
	prediction_correction_result.emit(result.duplicate(true))
	return _remember(result)


func get_prediction_entity(entity_id: StringName) -> Dictionary:
	return _prediction.get_entity_snapshot(entity_id)


func reset_snapshot_jitter(migration_generation: int = 1) -> Dictionary:
	_remote_pilot_replica.clear()
	if is_server():
		return _remember(_result(false, &"client_required"))
	_retire_pending_join()
	mark_reconnect_succeeded()
	if migration_generation > 1:
		_crew_roles.reset_migration(AUTHORITY_PEER_ID, migration_generation)
		_crew_commands.reset_migration(AUTHORITY_PEER_ID, migration_generation)
	_reset_session_end_reason()
	_reset_handshake_deadline()
	_server_browser.detach(AUTHORITY_PEER_ID)
	_next_join_intent_sequence = 1
	_last_join_intent_sequence = 0
	_snapshot_delta_decoder.reset()
	_snapshot_fragmenter.reset()
	_crew_snapshot_fragmenter.reset()
	_crew_snapshot_codec = CrewSnapshotCodec.new()
	_crew_snapshot_revision = 0
	_crew_replica_snapshot.clear()
	_planetary_journey_revision = 0
	_engineer_snapshot_revision = 0
	_engineer_replica_snapshot.clear()
	_gunner_snapshot_revision = 0
	_gunner_replica_snapshot.clear()
	_passenger_replica_snapshot.clear()
	_passenger_snapshot_revision = 0
	_reset_moving_interior_jitter(migration_generation)
	_projectile_snapshot_revision = 0
	_projectile_recipient_budgets.clear()
	_projectile_recipient_pending.clear()
	_projectile_published_generations.clear()
	_reset_projectile_replica_state(migration_generation)
	_canonical_projectile_revision = 0
	_projectile_authoritative_records.clear()
	_landing_replica_samples.clear()
	_landing_snapshot_revision = 0
	_landing_authoritative_records.clear()
	_landing_jitter.reset(migration_generation)
	_damage_replica_samples.clear()
	_damage_snapshot_revision = 0
	_damage_authoritative_records.clear()
	_damage_jitter.reset(migration_generation)
	_boarding_replica_samples.clear()
	_boarding_snapshot_revision = 0
	_canonical_ownership_revision = 0
	_canonical_boarding_revision = 0
	_ownership_authoritative_records.clear()
	_boarding_authoritative_records.clear()
	_ownership_transition_states.clear()
	_boarding_transition_states.clear()
	_boarding_intent_result_replica.clear()
	_boarding_result_server_tick = 0
	_boarding_heard_physics_frame = -1
	_boarding_answer_revision = 0
	_boarding_jitter.reset(migration_generation)
	_migration_replica_generation = migration_generation
	_migration_replica_samples.clear()
	_migration_jitter.reset(migration_generation)
	_interest_replica_samples.clear()
	_interest_retired_revisions.clear()
	_presentation_evictions = 0
	_interest_jitter.reset(migration_generation)
	return _remember(_snapshot_jitter.reset(migration_generation))


func _reset_moving_interior_jitter(
	migration_generation: int,
	clear_tracked_entities: bool = false
) -> Dictionary:
	_moving_replica_samples.clear()
	_moving_snapshot_revision = 0
	_moving_resync_revision = 0
	_moving_recipient_budgets.clear()
	_moving_recipient_entities.clear()
	_moving_recipient_pending.clear()
	_moving_recipient_revisions.clear()
	for entity_variant in _moving_replica_binding_ids.keys():
		_moving_replica_binding.detach(StringName(entity_variant))
	_moving_replica_binding_ids.clear()
	if migration_generation > int(_moving_relationship_stream.get_snapshot().get("migration_generation", 1)):
		_moving_relationship_stream.reset_migration(AUTHORITY_PEER_ID, migration_generation)
		_moving_replica.reset_migration(AUTHORITY_PEER_ID, migration_generation)
	elif clear_tracked_entities:
		# Tearing the session down is not a migration, so the generation check
		# above cannot clear anything: the per-entity tick cursors and the last
		# received poses survive into the next session. A client that reconnects
		# to the same host then shows the cabin's other occupants exactly where
		# they stood when the link dropped, and any entity whose server tick
		# restarts lower is rejected as stale for the rest of the session.
		_moving_relationship_stream.clear_entities()
		_moving_replica.clear_entities()
	return _moving_jitter.reset(migration_generation)


## Caller-driven reconnect scheduling. This records a capped delay only; it
## never starts a timer, process loop, or transport attempt.
func schedule_reconnect_attempt(now_milliseconds: int) -> Dictionary:
	if now_milliseconds < 0:
		return _remember(_result(false, &"invalid_reconnect_clock"))
	if now_milliseconds < _reconnect_next_allowed_milliseconds:
		return _remember(_result(false, &"reconnect_backoff_active", {
			"retry_after_milliseconds": _reconnect_next_allowed_milliseconds - now_milliseconds,
		}))
	_reconnect_attempts = mini(_reconnect_attempts + 1, RECONNECT_BACKOFF_MAX_ATTEMPTS)
	var exponent := mini(_reconnect_attempts - 1, 5)
	var delay := mini(RECONNECT_BACKOFF_BASE_MILLISECONDS * (1 << exponent), RECONNECT_BACKOFF_MAX_MILLISECONDS)
	_reconnect_next_allowed_milliseconds = now_milliseconds + delay
	return _remember(_result(true, &"reconnect_attempt_scheduled", {
		"attempt": _reconnect_attempts,
		"delay_milliseconds": delay,
		"next_allowed_milliseconds": _reconnect_next_allowed_milliseconds,
	}))


func mark_reconnect_succeeded() -> Dictionary:
	_reconnect_attempts = 0
	_reconnect_next_allowed_milliseconds = 0
	return _remember(_result(true, &"reconnect_backoff_reset"))


func get_reconnect_backoff_state() -> Dictionary:
	return {
		"attempts": _reconnect_attempts,
		"next_allowed_milliseconds": _reconnect_next_allowed_milliseconds,
		"base_delay_milliseconds": RECONNECT_BACKOFF_BASE_MILLISECONDS,
		"max_delay_milliseconds": RECONNECT_BACKOFF_MAX_MILLISECONDS,
		"max_attempts": RECONNECT_BACKOFF_MAX_ATTEMPTS,
	}.duplicate(true)


func record_session_end(
		raw_reason: StringName,
		peer_generation: int = 0,
		migration_generation: int = 0
) -> Dictionary:
	var normalized := &"unknown"
	if raw_reason in [&"timeout", &"timed_out", &"connection_timeout"]:
		normalized = &"timeout"
	elif raw_reason in [&"rejected", &"admission_rejected", &"transport_rejected"]:
		normalized = &"rejected"
	elif raw_reason in [&"protocol_mismatch", &"incompatible_protocol"]:
		normalized = &"protocol_mismatch"
	elif raw_reason in [&"host_migration", &"migration"]:
		normalized = &"host_migration"
	elif raw_reason in [&"manual_leave", &"requested", &"probe_complete"]:
		normalized = &"manual_leave"
	var current_migration := int(_session_end_reason.get("migration_generation", 0))
	if migration_generation > 0 and current_migration > 0 and migration_generation < current_migration:
		return _remember(_result(false, &"stale_session_end_generation", {
			"snapshot": _session_end_reason.duplicate(true),
		}))
	_session_end_reason = {
		"reason": normalized,
		"peer_generation": maxi(0, peer_generation),
		"migration_generation": maxi(0, migration_generation),
		"sequence": int(_session_end_reason.get("sequence", 0)) + 1,
	}
	return _remember(_result(true, &"session_end_recorded", {
		"snapshot": _session_end_reason.duplicate(true),
	}))


func get_session_end_reason_snapshot() -> Dictionary:
	return _session_end_reason.duplicate(true)


func begin_handshake(
		now_milliseconds: int,
		peer_generation: int,
		migration_generation: int,
		timeout_milliseconds: int = HANDSHAKE_DEFAULT_TIMEOUT_MILLISECONDS
) -> Dictionary:
	if now_milliseconds < 0 or peer_generation <= 0 or migration_generation <= 0 \
			or timeout_milliseconds <= 0 or timeout_milliseconds > HANDSHAKE_MAX_TIMEOUT_MILLISECONDS:
		return _remember(_result(false, &"invalid_handshake_deadline"))
	_handshake_deadline = {
		"active": true,
		"deadline_milliseconds": now_milliseconds + timeout_milliseconds,
		"peer_generation": peer_generation,
		"migration_generation": migration_generation,
		"timeout_milliseconds": timeout_milliseconds,
	}
	return _remember(_result(true, &"handshake_deadline_started", {
		"deadline": _handshake_deadline.duplicate(true),
	}))


func check_handshake_deadline(
		now_milliseconds: int,
		peer_generation: int,
		migration_generation: int
) -> Dictionary:
	if now_milliseconds < 0 or peer_generation <= 0 or migration_generation <= 0:
		return _remember(_result(false, &"invalid_handshake_deadline"))
	if not bool(_handshake_deadline.get("active", false)):
		return _remember(_result(true, &"handshake_inactive"))
	if peer_generation != int(_handshake_deadline.peer_generation) \
			or migration_generation != int(_handshake_deadline.migration_generation):
		return _remember(_result(false, &"stale_handshake_generation"))
	if now_milliseconds < int(_handshake_deadline.deadline_milliseconds):
		return _remember(_result(true, &"handshake_pending", {
			"remaining_milliseconds": int(_handshake_deadline.deadline_milliseconds) - now_milliseconds,
		}))
	_handshake_deadline.active = false
	record_session_end(&"timeout", peer_generation, migration_generation)
	return _remember(_result(false, &"handshake_timeout", {
		"generation": {"peer_generation": peer_generation, "migration_generation": migration_generation},
	}))


func accept_handshake(peer_generation: int, migration_generation: int) -> Dictionary:
	if not bool(_handshake_deadline.get("active", false)):
		return _remember(_result(false, &"handshake_inactive"))
	if peer_generation != int(_handshake_deadline.peer_generation) \
			or migration_generation != int(_handshake_deadline.migration_generation):
		return _remember(_result(false, &"stale_handshake_generation"))
	_reset_handshake_deadline()
	return _remember(_result(true, &"handshake_accepted"))


func get_handshake_deadline_state() -> Dictionary:
	return _handshake_deadline.duplicate(true)


func get_presentation_cursor_audit() -> Dictionary:
	return {
		"capacity_per_category": MAX_PRESENTATION_ENTITIES,
		"moving_interior_count": _moving_replica_samples.size(),
		"projectile_count": _projectile_replica_samples.size(),
		"landing_count": _landing_replica_samples.size(),
		"damage_count": _damage_replica_samples.size(),
		"boarding_count": _boarding_replica_samples.size(),
		"interest_count": _interest_replica_samples.size(),
		"eviction_count": _presentation_evictions,
	}.duplicate(true)


func _reset_session_end_reason() -> void:
	_session_end_reason = {
		"reason": &"unknown",
		"peer_generation": 0,
		"migration_generation": 0,
		"sequence": 0,
	}


func _reset_handshake_deadline() -> void:
	_handshake_deadline = {
		"active": false,
		"deadline_milliseconds": 0,
		"peer_generation": 0,
		"migration_generation": 0,
		"timeout_milliseconds": HANDSHAKE_DEFAULT_TIMEOUT_MILLISECONDS,
	}


func _store_presentation_sample(store: Dictionary, entity_id: StringName, record: Dictionary) -> void:
	if not store.has(entity_id) and store.size() >= MAX_PRESENTATION_ENTITIES:
		var keys: Array = store.keys()
		keys.sort_custom(func(left: Variant, right: Variant) -> bool: return str(left) < str(right))
		if not keys.is_empty():
			store.erase(keys[0])
			_presentation_evictions += 1
	store[entity_id] = record.duplicate(true)


## Presents a released authoritative moving-interior relationship without
## mutating authority or scene state. Packets are ordered by their own jitter
## buffer before the relationship is interpolated in frame-local coordinates.
func consume_moving_interior_snapshot(
	packet: Dictionary,
	frame_world_transform: Transform3D = Transform3D.IDENTITY,
	alpha: float = 1.0
) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("relationship"):
		return _remember(_result(false, &"invalid_moving_interior_snapshot"))
	if not is_finite(alpha):
		return _remember(_result(false, &"invalid_interpolation_alpha"))
	var buffered: Dictionary = _moving_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		if StringName(buffered.get("status", &"buffer_rejected")) != &"snapshot_gap_too_large":
			return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
		# A delivery stall longer than the ordering window is a stream
		# discontinuity, not a corrupt packet. The buffer compares each packet
		# against the last revision it released, so once a stall exceeds that
		# window every later packet is rejected too and the recipient never
		# recovers: the remote crew member stays frozen in the moving cabin for
		# the rest of the session. Re-baseline this recipient's cursor on the
		# first packet after the stall and let the relationship stream below do
		# the documented freeze-then-resume on its own tick gap.
		_moving_stall_rebaselines += 1
		_moving_jitter.reset(
			int(_moving_jitter.get_snapshot().get("migration_generation", 1)),
			maxi(1, int(packet.get("revision", 1)))
		)
		buffered = _moving_jitter.push(packet)
		if not bool(buffered.get("accepted", false)):
			return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _moving_jitter.pop_ready()
		if ready.is_empty():
			break
		var applied := _present_moving_interior_relationship(ready, frame_world_transform, alpha)
		if not bool(applied.get("accepted", false)) or applied.get("status") == &"moving_interior_waiting_for_gap":
			return _remember(applied)
		presented.append_array(applied.get("samples", []) as Array)
	if presented.is_empty():
		return _remember(_result(true, &"moving_interior_waiting_for_gap", {
			"samples": _frozen_moving_interior_samples(frame_world_transform),
			"buffered_revision": int(buffered.get("revision", 0)),
			"frozen": true,
		}))
	return _remember(_result(true, &"moving_interior_presented", {
		"samples": presented,
		"buffered_revision": int(buffered.get("revision", 0)),
	}))


func _present_moving_interior_relationship(ready: Dictionary, frame_world_transform: Transform3D, alpha: float) -> Dictionary:
	var raw_relationship: Variant = ready.get("relationship")
	if not raw_relationship is Dictionary:
		return _remember(_result(false, &"invalid_moving_interior_relationship"))
	var stream_generation := int(_moving_relationship_stream.get_snapshot().get("migration_generation", 1))
	var replica_gate: Dictionary = _moving_replica.accept_snapshot(
		AUTHORITY_PEER_ID,
		raw_relationship as Dictionary,
		stream_generation,
		moving_interior_tick_to_seconds(int(ready.get("server_tick", 0)))
	)
	if not bool(replica_gate.get("accepted", false)):
		return _remember(_result(false, replica_gate.get("status", &"replica_rejected")))
	var relationship_gate: Dictionary = _moving_relationship_stream.accept_snapshot(
		AUTHORITY_PEER_ID,
		raw_relationship as Dictionary,
		stream_generation
	)
	if not bool(relationship_gate.get("accepted", false)):
		return _remember(_result(false, relationship_gate.get("status", &"relationship_rejected")))
	if relationship_gate.get("status") == &"gap_hold":
		return _remember(_result(true, &"moving_interior_waiting_for_gap", {
			"samples": _frozen_moving_interior_samples(frame_world_transform),
			"buffered_revision": int(ready.get("revision", 0)),
			"frozen": true,
		}))
	var relationship := MovingInteriorRelationship.from_dictionary(raw_relationship as Dictionary)
	if not relationship.is_valid():
		return _remember(_result(false, &"invalid_moving_interior_relationship"))
	var entity_id := relationship.get_entity_id()
	var prior: Dictionary = _moving_replica_samples.get(entity_id, {})
	var local_transform := relationship.get_frame_local_transform()
	if not prior.is_empty():
		var prior_transform: Transform3D = prior.get("local_transform", Transform3D.IDENTITY)
		local_transform = prior_transform.interpolate_with(local_transform, clampf(alpha, 0.0, 1.0))
	_store_presentation_sample(_moving_replica_samples, entity_id, {
		"revision": int(ready.get("revision", 0)),
		"server_tick": relationship.get_server_tick(),
		"entity_generation": relationship.get_entity_generation(),
		"parent_frame_id": relationship.get_parent_frame_id(),
		"parent_frame_generation": relationship.get_parent_frame_generation(),
		"occupancy_state": relationship.get_occupancy_state(),
		"local_transform": local_transform,
		"published_local_transform": relationship.get_frame_local_transform(),
	})
	return _remember(_result(true, &"moving_interior_presented", {"samples": [{
		"revision": int(ready.get("revision", 0)),
		"server_tick": relationship.get_server_tick(),
		"entity_id": entity_id,
		"parent_frame_id": relationship.get_parent_frame_id(),
		"parent_frame_generation": relationship.get_parent_frame_generation(),
		"world_transform": frame_world_transform * local_transform,
	}]}))


## The one tick -> seconds conversion for the moving-interior replica timeline.
## Arrivals are recorded through this, so every `now_seconds` a caller passes to
## [method sample_moving_interior_replica] or [method apply_moving_interior_replica]
## is on the same real-seconds axis and may come from a render clock.
func moving_interior_tick_to_seconds(server_tick: int) -> float:
	return maxf(0.0, float(server_tick)) * MOVING_INTERIOR_SERVER_TICK_SECONDS


## The newest relationship this client has accepted for one entity, as the
## authority published it: the server tick and the exact frame-local pose on
## the wire, before any jitter-buffer blending. Empty when nothing has arrived.
## The owning client of a server-simulated body reconciles its local
## prediction against this, tick for tick.
func get_moving_interior_latest_relationship(entity_id: StringName) -> Dictionary:
	var sample: Dictionary = _moving_replica_samples.get(entity_id, {}) as Dictionary
	if sample.is_empty():
		return {}
	return {
		"entity_id": entity_id,
		"server_tick": int(sample.get("server_tick", -1)),
		"entity_generation": int(sample.get("entity_generation", 0)),
		"parent_frame_id": StringName(sample.get("parent_frame_id", &"")),
		"parent_frame_generation": int(sample.get("parent_frame_generation", 0)),
		"occupancy_state": int(sample.get("occupancy_state", 0)),
		"frame_local_transform": sample.get(
			"published_local_transform", sample.get("local_transform", Transform3D.IDENTITY)
		),
	}


## Newest authoritative tick this client has released into the replica, or -1.
## A presenter anchors its render clock on this: it is the tick whose arrival
## time the replica will interpolate away from, so `tick -> seconds` plus the
## real time since it was observed is the correct sample time.
func get_moving_interior_latest_server_tick() -> int:
	var latest := -1
	for entity_variant in _moving_replica_samples:
		var sample: Dictionary = _moving_replica_samples[entity_variant] as Dictionary
		latest = maxi(latest, int(sample.get("server_tick", -1)))
	return latest


## Cheap per-frame change detector for a presenter. Deliberately returns a plain
## int so a presenter can poll it every rendered frame without allocating, and
## only pay for [method get_moving_interior_presentation_entities] when the set
## has actually changed.
func get_moving_interior_presentation_entity_count() -> int:
	return _moving_replica_samples.size()


func get_moving_interior_presentation_generation() -> int:
	return int(_moving_relationship_stream.get_snapshot().get("migration_generation", 1))


## Identity and parent frame of every relationship this client is currently
## drawing. Presentation data only: no pose is returned here, because the pose a
## presenter must use is the replica sample for its own render time.
func get_moving_interior_presentation_entities() -> Array:
	var entities: Array = []
	for entity_variant in _moving_replica_samples:
		var sample: Dictionary = _moving_replica_samples[entity_variant] as Dictionary
		entities.append({
			"entity_id": StringName(entity_variant),
			"entity_generation": int(sample.get("entity_generation", 0)),
			"parent_frame_id": StringName(sample.get("parent_frame_id", &"")),
			"parent_frame_generation": int(sample.get("parent_frame_generation", 0)),
			"occupancy_state": int(sample.get("occupancy_state", 0)),
			"server_tick": int(sample.get("server_tick", -1)),
		})
	return entities


## What the authority last said this occupant is doing, as a plain int on
## `NetworkMovingInteriorRelationship`'s `STATE_*` scale. Deliberately allocation
## free: a presenter polls it every rendered frame to decide how to draw a body
## whose pose alone cannot distinguish sleeping from standing still.
func get_moving_interior_occupancy_state(entity_id: StringName) -> int:
	return int((_moving_replica_samples.get(entity_id, {}) as Dictionary).get("occupancy_state", 0))


func sample_moving_interior_replica(entity_id: StringName, now_seconds: float) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	return _remember(_moving_replica.sample(entity_id, now_seconds))


func detach_moving_interior_replica(entity_id: StringName) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var result: Dictionary = _moving_replica.detach_entity(entity_id)
	_moving_replica_binding.detach(entity_id)
	_moving_replica_binding_ids.erase(entity_id)
	return _remember(result)


func bind_moving_interior_replica(
	entity_id: StringName,
	entity_generation: int,
	avatar_node: Node3D,
	frame_node: Node3D,
	frame_generation: int
) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var result: Dictionary = _moving_replica_binding.bind(
		entity_id, entity_generation, avatar_node, frame_node, frame_generation
	)
	if bool(result.get("accepted", false)):
		_moving_replica_binding_ids[entity_id] = {
			"entity_generation": entity_generation,
			"frame_generation": frame_generation,
		}
	return _remember(result)


## Retires the presentation binding for one entity without touching which
## relationships this client tracks. A presenter that frees an avatar node calls
## this; `detach_moving_interior_replica()` is the stronger call that also drops
## the replica sample, and using it for a presentation-side free would discard a
## crew member the server is still publishing and respawn them on the next tick.
func unbind_moving_interior_replica(entity_id: StringName) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var result: Dictionary = _moving_replica_binding.detach(entity_id)
	_moving_replica_binding_ids.erase(entity_id)
	return _remember(result)


func apply_moving_interior_replica(entity_id: StringName, now_seconds: float) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var sampled: Dictionary = _moving_replica.sample(entity_id, now_seconds)
	if not bool(sampled.get("accepted", false)):
		return _remember(sampled)
	var binding_identity: Dictionary = _moving_replica_binding_ids.get(entity_id, {}) as Dictionary
	if binding_identity.is_empty():
		return _remember(_result(false, &"entity_not_bound"))
	var binding: Dictionary = _moving_replica_binding.apply_sample(
		entity_id,
		sampled,
		int(binding_identity.get("entity_generation", 0)),
		int(binding_identity.get("frame_generation", 0))
	)
	return _remember(binding)


func _frozen_moving_interior_samples(frame_world_transform: Transform3D) -> Array:
	var frozen: Array = []
	for entity_variant in _moving_replica_samples.keys():
		var entity_id := StringName(entity_variant)
		var sample: Dictionary = _moving_replica_samples[entity_id] as Dictionary
		frozen.append({
			"revision": int(sample.get("revision", 0)),
			"server_tick": int(sample.get("server_tick", 0)),
			"entity_id": entity_id,
			"parent_frame_id": StringName(sample.get("parent_frame_id", &"")),
			"parent_frame_generation": int(sample.get("parent_frame_generation", 0)),
			"world_transform": frame_world_transform * (sample.get("local_transform", Transform3D.IDENTITY) as Transform3D),
		})
	return frozen


## Presents server-owned projectile positions only. This is a replica-side
## presentation path; hit resolution and damage remain server authority.
func consume_projectile_snapshot(packet: Dictionary, alpha: float = 1.0) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("projectile"):
		return _remember(_result(false, &"invalid_projectile_snapshot"))
	if not is_finite(alpha):
		return _remember(_result(false, &"invalid_interpolation_alpha"))
	var projectile_variant: Variant = packet.get("projectile")
	if not projectile_variant is Dictionary:
		return _remember(_result(false, &"invalid_projectile_snapshot"))
	var projectile := projectile_variant as Dictionary
	var projectile_id := StringName(projectile.get("projectile_id", &""))
	var position_variant: Variant = projectile.get("position")
	if projectile_id.is_empty() or not position_variant is Vector3 \
			or not (position_variant as Vector3).is_finite():
		return _remember(_result(false, &"invalid_projectile_snapshot"))
	var buffered: Dictionary = _projectile_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _projectile_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_variant: Variant = ready.get("projectile")
		if not ready_variant is Dictionary:
			return _remember(_result(false, &"invalid_projectile_snapshot"))
		var ready_projectile := ready_variant as Dictionary
		var ready_id := StringName(ready_projectile.get("projectile_id", &""))
		var ready_position_variant: Variant = ready_projectile.get("position")
		if ready_id.is_empty() or not ready_position_variant is Vector3 \
				or not (ready_position_variant as Vector3).is_finite():
			return _remember(_result(false, &"invalid_projectile_snapshot"))
		var position: Vector3 = ready_position_variant as Vector3
		var prior: Dictionary = _projectile_replica_samples.get(ready_id, {})
		if not prior.is_empty():
			position = (prior.get("position", position) as Vector3).lerp(
				position, clampf(alpha, 0.0, 1.0)
			)
		_store_presentation_sample(_projectile_replica_samples, ready_id, {
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"position": position,
		})
		presented.append({
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"projectile_id": ready_id,
			"position": position,
		})
	if presented.is_empty():
		var frozen: Array = []
		for projectile_key in _projectile_replica_samples.keys():
			var sample: Dictionary = _projectile_replica_samples[projectile_key] as Dictionary
			frozen.append({
				"revision": int(sample.get("revision", 0)),
				"server_tick": int(sample.get("server_tick", 0)),
				"projectile_id": StringName(projectile_key),
				"position": sample.get("position", Vector3.ZERO),
			})
		return _remember(_result(true, &"projectile_waiting_for_gap", {
			"samples": frozen,
			"frozen": true,
		}))
	return _remember(_result(true, &"projectile_presented", {"samples": presented}))


func get_snapshot_jitter_state() -> Dictionary:
	var state: Dictionary = _snapshot_jitter.get_snapshot()
	state["rebaselines"] = _snapshot_rebaselines
	return state


## Client only: the transport's current round-trip time to the host, in
## milliseconds, or 0 when there is no host link. Remote-pilot reconciliation
## uses it to extrapolate the host's craft pose to where the local prediction
## already is.
func get_round_trip_milliseconds() -> int:
	if _peer == null or _is_server or not _configured:
		return 0
	var host_link := _peer.get_peer(AUTHORITY_PEER_ID)
	if host_link == null:
		return 0
	return maxi(0, int(host_link.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)))


func get_moving_interior_jitter_state() -> Dictionary:
	var state: Dictionary = _moving_jitter.get_snapshot()
	state["stall_rebaselines"] = _moving_stall_rebaselines
	return state


## Detached session-quality counters; these are observations, never admission
## or authority inputs. Every presentation cursor resets with migration.
func get_session_quality_telemetry() -> Dictionary:
	var buffers: Array = [_snapshot_jitter, _moving_jitter, _projectile_jitter, _landing_jitter,
		_damage_jitter, _boarding_jitter, _migration_jitter, _interest_jitter]
	var aggregate := {
		"accepted_count": 0,
		"released_count": 0,
		"stale_rejection_count": 0,
		"gap_rejection_count": 0,
		"pending_depth": 0,
		"max_pending_depth": 0,
		"buffer_count": buffers.size(),
	}
	for buffer in buffers:
		var telemetry: Dictionary = buffer.get_telemetry()
		for key in [&"accepted_count", &"released_count", &"stale_rejection_count", &"gap_rejection_count", &"pending_depth"]:
			aggregate[key] = int(aggregate[key]) + int(telemetry.get(key, 0))
		aggregate.max_pending_depth = maxi(int(aggregate.max_pending_depth), int(telemetry.get("max_pending_depth", 0)))
	return aggregate.duplicate(true)


## Tracks replica presentation lifetime for interest entries. This cache never
## grants replication authority and retired revisions cannot resurrect state.
func consume_interest_snapshot(packet: Dictionary) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("interest"):
		return _remember(_result(false, &"invalid_interest_snapshot"))
	var interest_variant: Variant = packet.get("interest")
	if not interest_variant is Dictionary:
		return _remember(_result(false, &"invalid_interest_snapshot"))
	var buffered: Dictionary = _interest_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _interest_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_interest := ready.get("interest", {}) as Dictionary
		var entity_id := StringName(ready_interest.get("entity_id", &""))
		var state_revision := int(ready_interest.get("state_revision", 0))
		if entity_id.is_empty() or state_revision <= 0:
			return _remember(_result(false, &"invalid_interest_snapshot"))
		var revision := int(ready.get("revision", 0))
		var retired_revision := int(_interest_retired_revisions.get(entity_id, -1))
		if revision <= retired_revision:
			return _remember(_result(false, &"stale_interest_entity"))
		var in_interest := bool(ready_interest.get("in_interest", false))
		if not in_interest:
			_interest_replica_samples.erase(entity_id)
			_interest_retired_revisions[entity_id] = revision
			presented.append({"revision": revision, "entity_id": entity_id, "in_interest": false})
			continue
		var entered := not _interest_replica_samples.has(entity_id)
		var record := {
			"revision": revision,
			"server_tick": int(ready.get("server_tick", 0)),
			"state_revision": state_revision,
			"entity_id": entity_id,
			"in_interest": true,
			"entered": entered,
			"state": (ready_interest.get("state", {}) as Dictionary).duplicate(true),
		}
		_store_presentation_sample(_interest_replica_samples, entity_id, record)
		presented.append(record)
	if presented.is_empty():
		return _remember(_result(true, &"interest_waiting_for_gap", {"samples": [], "frozen": true}))
	return _remember(_result(true, &"interest_presented", {"samples": presented}))


## Presents migration/session metadata only. A new generation retires all
## prior presentation cursors; admission and host authority stay server-owned.
func consume_migration_session_snapshot(packet: Dictionary) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("migration_generation") or not packet.has("session"):
		return _remember(_result(false, &"invalid_migration_snapshot"))
	var generation := int(packet.get("migration_generation", 0))
	if generation <= 0:
		return _remember(_result(false, &"invalid_migration_snapshot"))
	if _migration_replica_generation > 0 and generation < _migration_replica_generation:
		return _remember(_result(false, &"stale_migration_generation"))
	if generation != _migration_replica_generation:
		_migration_replica_generation = generation
		_migration_replica_samples.clear()
		_migration_jitter.reset(generation)
	var session_variant: Variant = packet.get("session")
	if not session_variant is Dictionary:
		return _remember(_result(false, &"invalid_migration_snapshot"))
	var buffered: Dictionary = _migration_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _migration_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_session: Variant = ready.get("session")
		if not ready_session is Dictionary:
			return _remember(_result(false, &"invalid_migration_snapshot"))
		var record := (ready_session as Dictionary).duplicate(true)
		record["revision"] = int(ready.get("revision", 0))
		record["server_tick"] = int(ready.get("server_tick", 0))
		record["migration_generation"] = generation
		_migration_replica_samples = record.duplicate(true)
		presented.append(record)
	if presented.is_empty():
		return _remember(_result(true, &"migration_waiting_for_gap", {
			"samples": [_migration_replica_samples.duplicate(true)] if not _migration_replica_samples.is_empty() else [],
			"frozen": true,
		}))
	return _remember(_result(true, &"migration_presented", {"samples": presented}))


## Presents occupancy and ownership records only. Seat claims and ship-owner
## changes remain server-authoritative; a gap freezes the last presentation.
func consume_boarding_ownership_snapshot(packet: Dictionary) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("boarding") or not packet.has("ownership"):
		return _remember(_result(false, &"invalid_boarding_snapshot"))
	var boarding_variant: Variant = packet.get("boarding")
	var ownership_variant: Variant = packet.get("ownership")
	if not boarding_variant is Dictionary or not ownership_variant is Dictionary:
		return _remember(_result(false, &"invalid_boarding_snapshot"))
	var buffered: Dictionary = _boarding_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _boarding_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_boarding: Variant = ready.get("boarding")
		var ready_ownership: Variant = ready.get("ownership")
		if not ready_boarding is Dictionary or not ready_ownership is Dictionary:
			return _remember(_result(false, &"invalid_boarding_snapshot"))
		var boarding := ready_boarding as Dictionary
		var ownership := ready_ownership as Dictionary
		var ship_id := StringName(ownership.get("ship_id", &""))
		var seat_id := StringName(boarding.get("seat_id", &""))
		if ship_id.is_empty() or seat_id.is_empty() \
				or StringName(boarding.get("ship_id", &"")) != ship_id:
			return _remember(_result(false, &"invalid_boarding_snapshot"))
		var record := {
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"ship_id": ship_id,
			"owner_peer_id": int(ownership.get("owner_peer_id", 0)),
			"seat_id": seat_id,
			"seat_occupied": bool(boarding.get("occupied", false)),
		}
		_store_presentation_sample(_boarding_replica_samples, ship_id, record)
		presented.append(record)
	if presented.is_empty():
		var frozen: Array = []
		for ship_variant in _boarding_replica_samples.keys():
			frozen.append((_boarding_replica_samples[ship_variant] as Dictionary).duplicate(true))
		return _remember(_result(true, &"boarding_waiting_for_gap", {"samples": frozen, "frozen": true}))
	return _remember(_result(true, &"boarding_presented", {"samples": presented}))


## Presents damage/respawn state only; health mutation and lifecycle remain
## server-owned. Delayed updates freeze the last known presentation.
func consume_damage_respawn_snapshot(packet: Dictionary, alpha: float = 1.0) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("damage") or not is_finite(alpha):
		return _remember(_result(false, &"invalid_damage_snapshot"))
	var damage_variant: Variant = packet.get("damage")
	if not damage_variant is Dictionary:
		return _remember(_result(false, &"invalid_damage_snapshot"))
	var damage := damage_variant as Dictionary
	var entity_id := StringName(damage.get("entity_id", &""))
	var health := float(damage.get("health", NAN))
	if entity_id.is_empty() or not is_finite(health):
		return _remember(_result(false, &"invalid_damage_snapshot"))
	var buffered: Dictionary = _damage_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _damage_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_variant: Variant = ready.get("damage")
		if not ready_variant is Dictionary:
			return _remember(_result(false, &"invalid_damage_snapshot"))
		var ready_damage := ready_variant as Dictionary
		var ready_id := StringName(ready_damage.get("entity_id", &""))
		var ready_health := float(ready_damage.get("health", NAN))
		if ready_id.is_empty() or not is_finite(ready_health):
			return _remember(_result(false, &"invalid_damage_snapshot"))
		var displayed_health := ready_health
		var prior: Dictionary = _damage_replica_samples.get(ready_id, {})
		if not prior.is_empty():
			displayed_health = lerpf(float(prior.get("health", ready_health)), ready_health, clampf(alpha, 0.0, 1.0))
		var state := StringName(ready_damage.get("state", &"active"))
		_store_presentation_sample(_damage_replica_samples, ready_id, {
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"health": displayed_health,
			"state": state,
		})
		presented.append({
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"entity_id": ready_id,
			"health": displayed_health,
			"state": state,
		})
	if presented.is_empty():
		var frozen: Array = []
		for entity_variant in _damage_replica_samples.keys():
			var sample: Dictionary = _damage_replica_samples[entity_variant] as Dictionary
			frozen.append({
				"revision": int(sample.get("revision", 0)),
				"server_tick": int(sample.get("server_tick", 0)),
				"entity_id": StringName(entity_variant),
				"health": float(sample.get("health", 0.0)),
				"state": sample.get("state", &"active"),
			})
		return _remember(_result(true, &"damage_waiting_for_gap", {"samples": frozen, "frozen": true}))
	return _remember(_result(true, &"damage_presented", {"samples": presented}))


## Presents landing/support state only; landing acceptance and support remain
## server-owned. Delayed packets freeze the last pose until the gap recovers.
func consume_landing_snapshot(packet: Dictionary, alpha: float = 1.0) -> Dictionary:
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("landing") or not is_finite(alpha):
		return _remember(_result(false, &"invalid_landing_snapshot"))
	var landing_variant: Variant = packet.get("landing")
	if not landing_variant is Dictionary:
		return _remember(_result(false, &"invalid_landing_snapshot"))
	var landing := landing_variant as Dictionary
	var entity_id := StringName(landing.get("entity_id", &""))
	var position_variant: Variant = landing.get("position")
	if entity_id.is_empty() or not position_variant is Vector3 \
			or not (position_variant as Vector3).is_finite():
		return _remember(_result(false, &"invalid_landing_snapshot"))
	var buffered: Dictionary = _landing_jitter.push(packet)
	if not bool(buffered.get("accepted", false)):
		return _remember(_result(false, StringName(buffered.get("status", &"buffer_rejected"))))
	var presented: Array = []
	while true:
		var ready: Dictionary = _landing_jitter.pop_ready()
		if ready.is_empty():
			break
		var ready_landing_variant: Variant = ready.get("landing")
		if not ready_landing_variant is Dictionary:
			return _remember(_result(false, &"invalid_landing_snapshot"))
		var ready_landing := ready_landing_variant as Dictionary
		var ready_id := StringName(ready_landing.get("entity_id", &""))
		var ready_position_variant: Variant = ready_landing.get("position")
		if ready_id.is_empty() or not ready_position_variant is Vector3 \
				or not (ready_position_variant as Vector3).is_finite():
			return _remember(_result(false, &"invalid_landing_snapshot"))
		var position: Vector3 = ready_position_variant as Vector3
		var prior: Dictionary = _landing_replica_samples.get(ready_id, {})
		if not prior.is_empty():
			position = (prior.get("position", position) as Vector3).lerp(
				position, clampf(alpha, 0.0, 1.0)
			)
		_store_presentation_sample(_landing_replica_samples, ready_id, {
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"position": position,
			"state": StringName(ready_landing.get("state", &"flying")),
		})
		presented.append({
			"revision": int(ready.get("revision", 0)),
			"server_tick": int(ready.get("server_tick", 0)),
			"entity_id": ready_id,
			"state": StringName(ready_landing.get("state", &"flying")),
			"position": position,
		})
	if presented.is_empty():
		var frozen: Array = []
		for entity_variant in _landing_replica_samples.keys():
			var sample: Dictionary = _landing_replica_samples[entity_variant] as Dictionary
			frozen.append({
				"revision": int(sample.get("revision", 0)),
				"server_tick": int(sample.get("server_tick", 0)),
				"entity_id": StringName(entity_variant),
				"state": sample.get("state", &"flying"),
				"position": sample.get("position", Vector3.ZERO),
			})
		return _remember(_result(true, &"landing_waiting_for_gap", {
			"samples": frozen,
			"frozen": true,
		}))
	return _remember(_result(true, &"landing_presented", {"samples": presented}))


func register_replication_entity(
	entity_id: StringName,
	entity_generation: int,
	owner_peer_id: int,
	position: Vector3,
	replication_radius: float = 1000.0
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_replication_interest.register_entity(
		AUTHORITY_PEER_ID, entity_id, entity_generation, owner_peer_id, position, replication_radius
	))


func register_replication_peer(peer_id: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_replication_interest.register_peer(AUTHORITY_PEER_ID, peer_id))


func publish_replication_state(
	entity_id: StringName,
	entity_generation: int,
	server_tick: int,
	position: Vector3,
	state: Dictionary
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_replication_interest.publish_state(
		AUTHORITY_PEER_ID, entity_id, entity_generation, server_tick, position, state
	))


func set_replication_interest(
	peer_id: int,
	center: Vector3,
	radius: float,
	max_entities: int = ReplicationInterest.MAX_ENTITIES
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_replication_interest.set_peer_interest(
		AUTHORITY_PEER_ID, peer_id, center, radius, max_entities
	))


func replicate_interest_for_peer(peer_id: int, server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	return _remember(_replication_interest.replicate(AUTHORITY_PEER_ID, peer_id, server_tick))


func replicate_interest_with_budget(peer_id: int, server_tick: int, max_bytes: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if max_bytes <= 0:
		return _remember(_result(false, &"invalid_replication_budget"))
	var batch: Dictionary = _replication_interest.replicate(AUTHORITY_PEER_ID, peer_id, server_tick)
	if not bool(batch.get("accepted", false)):
		return _remember(batch)
	var selected: Array = []
	var deferred: Array = []
	var used_bytes := 0
	var entities: Array = batch.get("entities", []) as Array
	entities.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		var left_owned := int(left.get("owner_peer_id", 0)) == peer_id
		var right_owned := int(right.get("owner_peer_id", 0)) == peer_id
		if left_owned != right_owned:
			return left_owned
		return int(left.get("state_revision", 0)) < int(right.get("state_revision", 0))
	)
	for entity_variant in entities:
		var entity: Dictionary = entity_variant as Dictionary
		var entity_bytes := JSON.stringify(entity).to_utf8_buffer().size()
		if used_bytes + entity_bytes > max_bytes:
			deferred.append(entity.get("entity_id", &""))
			continue
		selected.append(entity)
		used_bytes += entity_bytes
	_replication_budget_counters[peer_id] = {
		"last_server_tick": server_tick,
		"max_bytes": max_bytes,
		"used_bytes": used_bytes,
		"sent_entities": selected.size(),
		"deferred_entities": deferred.size(),
	}
	return _remember({
		"accepted": true,
		"status": &"replicated" if not selected.is_empty() else &"budget_deferred",
		"peer_id": peer_id,
		"server_tick": server_tick,
		"entities": selected,
		"deferred_entity_ids": deferred,
		"used_bytes": used_bytes,
		"max_bytes": max_bytes,
	})


func get_replication_budget_counters(peer_id: int = 0) -> Dictionary:
	if peer_id > 0:
		return (_replication_budget_counters.get(peer_id, {}) as Dictionary).duplicate(true)
	return _replication_budget_counters.duplicate(true)


func publish_server_directory(directory_generation: int, server_tick: int, entries: Array) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _server_browser.publish_snapshot(
		AUTHORITY_PEER_ID, directory_generation, server_tick, _decorate_hosted_directory(entries)
	)
	if bool(result.get("accepted", false)):
		_hosted_directory_entries = entries.duplicate(true)
		_hosted_directory_generation = directory_generation
		_hosted_directory_tick = server_tick
	server_browser_result.emit(result.duplicate(true))
	return _remember(result)


func _decorate_hosted_directory(entries: Array) -> Array:
	var decorated: Array = []
	var local_peer_id := multiplayer.get_unique_id() if multiplayer != null else AUTHORITY_PEER_ID
	var capacity := get_session_capacity_snapshot()
	var capacity_generation := int(_migration.get_snapshot().get("migration_generation", 1))
	for raw_entry in entries:
		var entry := (raw_entry as Dictionary).duplicate(true) if raw_entry is Dictionary else {}
		if int(entry.get("host_peer_id", 0)) == local_peer_id:
			entry["player_count"] = int(capacity.get("occupancy", 0))
			entry["max_players"] = int(capacity.get("max_players", 0))
			entry["available_slots"] = int(capacity.get("available_slots", 0))
			entry["capacity_generation"] = capacity_generation
			entry["protocol_version"] = NETWORK_PROTOCOL_VERSION
			entry["build_version"] = NETWORK_BUILD_VERSION
		decorated.append(entry)
	return decorated


func _refresh_hosted_directory() -> void:
	if not is_server() or _hosted_directory_entries.is_empty():
		return
	var result: Dictionary = _server_browser.publish_snapshot(
		AUTHORITY_PEER_ID, _hosted_directory_generation, _hosted_directory_tick,
		_decorate_hosted_directory(_hosted_directory_entries)
	)
	server_browser_result.emit(result.duplicate(true))


func apply_server_directory_snapshot(directory_generation: int, server_tick: int, entries: Array) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var result: Dictionary = _server_browser.publish_snapshot(
		AUTHORITY_PEER_ID, directory_generation, server_tick, entries
	)
	server_browser_result.emit(result.duplicate(true))
	return _remember(result)


func advance_server_directory_clock(server_tick: int) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var result: Dictionary = _server_browser.advance_clock(AUTHORITY_PEER_ID, server_tick)
	server_browser_result.emit(result.duplicate(true))
	return _remember(result)


func expire_server_directory(server_tick: int) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var result: Dictionary = _server_browser.expire_stale(AUTHORITY_PEER_ID, server_tick)
	server_browser_result.emit(result.duplicate(true))
	return _remember(result)


func query_server_directory(region_filter: StringName = &"", max_ping_ms: int = -1, include_full: bool = true) -> Array:
	return _server_browser.query(region_filter, max_ping_ms, include_full)


func query_compatible_server_directory(region_filter: StringName = &"", max_ping_ms: int = -1, include_full: bool = true) -> Dictionary:
	var compatible: Array = []
	var incompatible: Array = []
	for entry in _server_browser.query(region_filter, max_ping_ms, include_full):
		var checked := _check_directory_compatibility(entry)
		if bool(checked.get("compatible", false)):
			compatible.append(entry)
		else:
			var rejected: Dictionary = entry.duplicate(true)
			rejected["incompatible_reason"] = checked.get("reason", &"unknown_protocol")
			incompatible.append(rejected)
	return {"compatible": compatible, "incompatible": incompatible}


func _check_directory_compatibility(entry: Dictionary) -> Dictionary:
	if not entry.has("protocol_version") or not entry.has("build_version"):
		return {"compatible": false, "reason": &"unknown_protocol"}
	if int(entry.get("protocol_version", 0)) != NETWORK_PROTOCOL_VERSION:
		return {"compatible": false, "reason": &"protocol_mismatch"}
	if int(entry.get("build_version", 0)) != NETWORK_BUILD_VERSION:
		return {"compatible": false, "reason": &"build_mismatch"}
	return {"compatible": true, "reason": &"compatible"}


func detach_server_directory() -> Dictionary:
	var result: Dictionary = _server_browser.detach(AUTHORITY_PEER_ID)
	server_browser_result.emit(result.duplicate(true))
	return _remember(result)


func create_join_intent(session_id: StringName) -> Dictionary:
	var entry: Dictionary = _server_browser.get_session(session_id)
	if entry.is_empty():
		return _remember(_result(false, &"session_not_found"))
	var compatibility := _check_directory_compatibility(entry)
	if not bool(compatibility.get("compatible", false)):
		return _remember(_result(false, compatibility.get("reason", &"unknown_protocol")))
	if int(entry.get("player_count", 0)) >= int(entry.get("max_players", 0)):
		return _remember(_result(false, &"session_full"))
	var sequence := _next_join_intent_sequence
	_next_join_intent_sequence += 1
	return _remember(_result(true, &"join_intent_created", {
		"intent": {
			"session_id": session_id,
			"host_peer_id": int(entry.get("host_peer_id", 0)),
			"directory_generation": int(entry.get("directory_generation", 0)),
			"intent_sequence": sequence,
		},
	}))


func consume_join_intent(intent: Dictionary, address: String = "127.0.0.1", port: int = DEFAULT_PORT) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var session_id := StringName(intent.get("session_id", &""))
	var generation := int(intent.get("directory_generation", 0))
	var sequence := int(intent.get("intent_sequence", 0))
	if session_id.is_empty() or generation <= 0 or sequence <= 0:
		return _remember(_result(false, &"invalid_join_intent"))
	if sequence <= _last_join_intent_sequence:
		return _remember(_result(false, &"stale_join_intent"))
	var entry: Dictionary = _server_browser.get_session(session_id)
	if entry.is_empty():
		return _remember(_result(false, &"session_not_found"))
	var compatibility := _check_directory_compatibility(entry)
	if not bool(compatibility.get("compatible", false)):
		return _remember(_result(false, compatibility.get("reason", &"unknown_protocol")))
	if generation != int(entry.get("directory_generation", 0)):
		return _remember(_result(false, &"stale_join_intent_generation"))
	_last_join_intent_sequence = sequence
	return request_join_advertised_session(session_id, address, port)


func request_join_advertised_session(
	session_id: StringName,
	address: String = "127.0.0.1",
	port: int = DEFAULT_PORT
) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"client_required"))
	var entry: Dictionary = _server_browser.get_session(session_id)
	if entry.is_empty():
		return _remember(_result(false, &"session_not_found"))
	var compatibility := _check_directory_compatibility(entry)
	if not bool(compatibility.get("compatible", false)):
		return _remember(_result(false, compatibility.get("reason", &"unknown_protocol")))
	if int(entry.get("player_count", 0)) >= int(entry.get("max_players", 0)):
		return _remember(_result(false, &"session_full"))
	var started: Dictionary = join(address, port)
	started["session_id"] = session_id
	return _remember(started)


func publish_snapshot(
	server_tick: int,
	movement: Array,
	projectiles: Array,
	respawn: Array
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	# Canonical record metadata commits atomically with the envelope. A rejected
	# stale/invalid publication must not poison a later retry with an unpublished
	# revision or server tick.
	var ownership_cache_before := _ownership_authoritative_records.duplicate(true)
	var boarding_cache_before := _boarding_authoritative_records.duplicate(true)
	var projectile_cache_before := _projectile_authoritative_records.duplicate(true)
	var ownership_revision_before := _canonical_ownership_revision
	var boarding_revision_before := _canonical_boarding_revision
	var ownership_records := _canonical_ownership_records(server_tick)
	var boarding_records := _canonical_boarding_records(server_tick)
	# Standalone projectile publications are the authority admission seam. Ignore
	# caller arrays here so a client-shaped payload cannot enter the canonical
	# late-join snapshot without first passing that server-owned lifecycle.
	var projectile_records := _canonical_projectile_records(server_tick)
	var published: Dictionary = _lifecycle.publish_authority_snapshot(
		AUTHORITY_PEER_ID, server_tick, movement, projectile_records,
		_canonical_damage_respawn_records(respawn),
		_canonical_landing_records(),
		ownership_records,
		boarding_records
	)
	if not bool(published.get("accepted", false)):
		_ownership_authoritative_records = ownership_cache_before
		_boarding_authoritative_records = boarding_cache_before
		_projectile_authoritative_records = projectile_cache_before
		_canonical_ownership_revision = ownership_revision_before
		_canonical_boarding_revision = boarding_revision_before
		return _remember(published)
	var packet := (published.get("snapshot", {}) as Dictionary).duplicate(true)
	_latest_snapshot_revision = int(packet.get("revision", 0))
	var encoded_snapshot: Dictionary = _snapshot_delta_encoder.encode(packet)
	for fragment in _snapshot_fragmenter.fragment(encoded_snapshot, 1, int(packet.get("revision", 0))):
		for peer_id: int in multiplayer.get_peers():
			if _native_recipient_is_connected(peer_id):
				_broadcast_snapshot_fragment.rpc_id(peer_id, fragment)
	snapshot_published.emit(packet.duplicate(true))
	return _remember(_result(true, &"snapshot_published", {
		"revision": int(packet.get("revision", 0)),
		"packet": packet,
	}))


func _canonical_landing_records() -> Array:
	var records: Array = []
	for entity_id_variant in _landing_authoritative_records.keys():
		records.append(
			(_landing_authoritative_records[entity_id_variant] as Dictionary).duplicate(true)
		)
	records.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("entity_id", "")) < str(right.get("entity_id", ""))
	)
	return records


func _canonical_damage_respawn_records(fallback_records: Array) -> Array:
	var records_by_entity: Dictionary = {}
	for record_variant in fallback_records:
		if not record_variant is Dictionary:
			continue
		var record := record_variant as Dictionary
		records_by_entity[StringName(record.get("entity_id", &""))] = record.duplicate(true)
	for entity_id_variant in _damage_authoritative_records.keys():
		records_by_entity[StringName(entity_id_variant)] = (
			_damage_authoritative_records[entity_id_variant] as Dictionary
		).duplicate(true)
	var records: Array = records_by_entity.values()
	records.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("entity_id", "")) < str(right.get("entity_id", ""))
	)
	return records


func _canonical_ownership_records(server_tick: int) -> Array:
	var current_ids: Dictionary = {}
	for ship_variant in (_ship_ownership.get_snapshot().get("ships", []) as Array):
		var source := (ship_variant as Dictionary).duplicate(true)
		var ship_id := StringName(source.get("ship_id", &""))
		var owner_peer_id := int(source.get("owner_peer_id", 0))
		current_ids[ship_id] = true
		source["owner_peer_generation"] = int(_peer_generations.get(owner_peer_id, 0)) \
			if owner_peer_id > 0 else 0
		source["state"] = _ownership_transition_states.get(
			ship_id, &"owned" if owner_peer_id > 0 else &"released"
		)
		var cached := _ownership_authoritative_records.get(ship_id, {}) as Dictionary
		if cached.is_empty() or not _same_without_canonical_meta(
			source, cached, [&"ownership_revision", &"ownership_server_tick"]
		):
			_canonical_ownership_revision += 1
			source["ownership_revision"] = _canonical_ownership_revision
			source["ownership_server_tick"] = maxi(0, server_tick)
			_ownership_authoritative_records[ship_id] = source.duplicate(true)
	for ship_id_variant in _ownership_authoritative_records.keys():
		if not current_ids.has(ship_id_variant):
			_ownership_authoritative_records.erase(ship_id_variant)
	var records: Array = _ownership_authoritative_records.values()
	records.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("ship_id", "")) < str(right.get("ship_id", ""))
	)
	return records.duplicate(true)


func _canonical_boarding_records(server_tick: int) -> Array:
	var seat_snapshot: Dictionary = _seat_authority.get_snapshot()
	var assignments_by_seat: Dictionary = {}
	for assignment_variant in seat_snapshot.get("assignments", []) as Array:
		var assignment := assignment_variant as Dictionary
		assignments_by_seat[StringName(assignment.get("seat_id", &""))] = assignment
	var current_ids: Dictionary = {}
	for seat_variant in seat_snapshot.get("seats", []) as Array:
		var seat := seat_variant as Dictionary
		var seat_id := StringName(seat.get("seat_id", &""))
		var vessel_id := StringName(seat.get("vessel_id", &""))
		var assignment := assignments_by_seat.get(seat_id, {}) as Dictionary
		var occupant_peer_id := int(assignment.get("occupant_peer_id", 0))
		var ship: Dictionary = _ship_ownership.get_ship_snapshot(vessel_id)
		var source := {
			"seat_id": seat_id,
			"seat_generation": int(seat.get("seat_generation", 0)),
			"occupant_peer_id": occupant_peer_id,
			"occupant_peer_generation": int(_peer_generations.get(occupant_peer_id, 0)) \
				if occupant_peer_id > 0 else 0,
			"avatar_id": StringName(assignment.get("avatar_id", &"")),
			"vessel_id": vessel_id,
			"ship_generation": int(ship.get("ship_generation", 0)),
			"role": StringName(seat.get("role", &"")),
			"state": _boarding_transition_states.get(
				seat_id, &"boarded" if occupant_peer_id > 0 else &"released"
			),
		}
		current_ids[seat_id] = true
		var cached := _boarding_authoritative_records.get(seat_id, {}) as Dictionary
		if cached.is_empty() or not _same_without_canonical_meta(
			source, cached, [&"boarding_revision", &"boarding_server_tick"]
		):
			_canonical_boarding_revision += 1
			source["boarding_revision"] = _canonical_boarding_revision
			source["boarding_server_tick"] = maxi(0, server_tick)
			_boarding_authoritative_records[seat_id] = source.duplicate(true)
	for seat_id_variant in _boarding_authoritative_records.keys():
		if not current_ids.has(seat_id_variant):
			_boarding_authoritative_records.erase(seat_id_variant)
	var records: Array = _boarding_authoritative_records.values()
	records.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("seat_id", "")) < str(right.get("seat_id", ""))
	)
	return records.duplicate(true)


func _same_without_canonical_meta(
	left: Dictionary, right: Dictionary, metadata_fields: Array
) -> bool:
	var clean_left := left.duplicate(true)
	var clean_right := right.duplicate(true)
	for field_variant in metadata_fields:
		clean_left.erase(field_variant)
		clean_right.erase(field_variant)
	return clean_left == clean_right


func _valid_damage_component_summary(summary: Dictionary, health: float) -> bool:
	for field_variant in summary.keys():
		var field := StringName(field_variant)
		var value: Variant = summary[field_variant]
		if field in DAMAGE_COMPONENT_FLOAT_FIELDS:
			if not (value is float or value is int) or not is_finite(float(value)):
				return false
			if field == &"maximum_health":
				if float(value) <= 0.0 or health > float(value):
					return false
			elif float(value) < 0.0 or float(value) > 1.0:
				return false
		elif field in DAMAGE_COMPONENT_BOOL_FIELDS:
			if not value is bool:
				return false
		else:
			return false
	return true


func _canonical_damage_state(state: StringName) -> StringName:
	match state:
		&"active_wave": return &"active"
		&"critical": return &"damaged"
		_: return state


func publish_cargo_manifest_snapshot(
	manifest: Dictionary, recipients: Array = []
) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	if not _valid_cargo_manifest(manifest):
		return _remember(_result(false, &"invalid_cargo_manifest"))
	var target_peers: Array = recipients.duplicate()
	if target_peers.is_empty():
		target_peers = _peer_generations.keys()
	for peer_variant in target_peers:
		if not _peer_generations.has(int(peer_variant)):
			return _remember(_result(false, &"peer_not_admitted"))
	_cargo_manifest_revision += 1
	var packet := {
		"revision": _cargo_manifest_revision,
		"migration_generation": int(_migration.get_snapshot().get("migration_generation", 1)),
		"manifest": manifest.duplicate(true),
	}
	for peer_variant in target_peers:
		_send_cargo_manifest_snapshot.rpc_id(int(peer_variant), packet)
	return _remember(_result(true, &"cargo_manifest_published", {
		"revision": _cargo_manifest_revision, "recipients": target_peers.size()
	}))


func _valid_cargo_manifest(manifest: Dictionary) -> bool:
	for key in [&"manifest_generation", &"terminal_generation", &"quantity"]:
		if not manifest.get(key) is int or int(manifest.get(key, 0)) <= 0:
			return false
	for key in [&"source_id", &"destination_id", &"berth_id", &"state"]:
		if not manifest.get(key) is String and not manifest.get(key) is StringName:
			return false
	if int(manifest.get("quantity", 0)) > 100000:
		return false
	return not StringName(manifest.get("source_id", &"")).is_empty() \
		and not StringName(manifest.get("destination_id", &"")).is_empty() \
		and not StringName(manifest.get("berth_id", &"")).is_empty()


@rpc("authority", "call_remote", "reliable")
func _send_cargo_manifest_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	var revision := int(packet.get("revision", 0))
	var generation := int(packet.get("migration_generation", 0))
	var manifest := packet.get("manifest", {}) as Dictionary
	if revision <= _cargo_manifest_replica_revision or generation <= 0 \
		or not _valid_cargo_manifest(manifest):
		cargo_manifest_result.emit(_result(false, &"stale_or_invalid_cargo_manifest"))
		return
	if _cargo_manifest_replica_generation > 0 and generation != _cargo_manifest_replica_generation:
		cargo_manifest_result.emit(_result(false, &"stale_cargo_manifest_generation"))
		return
	var manifest_state := StringName(manifest.get("state", &""))
	var terminal_generation := int(manifest.get("terminal_generation", 0))
	if manifest_state == &"completed" and terminal_generation <= _cargo_manifest_terminal_generation:
		cargo_manifest_result.emit(_result(false, &"stale_cargo_terminal"))
		return
	_cargo_manifest_replica_revision = revision
	_cargo_manifest_replica_generation = generation
	if manifest_state == &"completed":
		_cargo_manifest_terminal_generation = terminal_generation
	cargo_manifest_result.emit(_result(true, &"cargo_manifest_presented", {
		"revision": revision, "manifest": manifest.duplicate(true), "presentation_only": true
	}))


func publish_crew_snapshot(command_receipts: Array = []) -> Dictionary:
	if not is_server():
		return _remember(_result(false, &"authority_required"))
	var encoded: Dictionary = _crew_snapshot_codec.encode(
		_crew_roles.get_snapshot(), _crew_commands.get_snapshot(), command_receipts
	)
	if not bool(encoded.get("accepted", false)):
		return _remember(encoded)
	_crew_snapshot_revision += 1
	var generation := int(_migration.get_snapshot().get("migration_generation", 1))
	var role_snapshot: Dictionary = _crew_roles.get_snapshot()
	var command_snapshot: Dictionary = _crew_commands.get_snapshot()
	for peer_variant in _peer_generations.keys():
		var recipient := int(peer_variant)
		var filtered := _crew_snapshot_for_peer(recipient, role_snapshot, command_receipts)
		var filtered_encoded: Dictionary = _crew_snapshot_codec.encode(
			filtered.roles, command_snapshot, filtered.receipts
		)
		if not bool(filtered_encoded.get("accepted", false)):
			continue
		var wire := {"crew_snapshot": (filtered_encoded.bytes as PackedByteArray).get_string_from_utf8()}
		for fragment in _crew_snapshot_fragmenter.fragment(wire, generation, _crew_snapshot_revision):
			_broadcast_crew_snapshot_fragment.rpc_id(recipient, fragment)
	var snapshot := {"revision": _crew_snapshot_revision, "generation": generation, "entry_count": encoded.get("entry_count", 0)}
	crew_snapshot_published.emit(snapshot.duplicate(true))
	return _remember(_result(true, &"crew_snapshot_published", snapshot))


func get_crew_replica_snapshot() -> Dictionary:
	return _crew_replica_snapshot.duplicate(true)


func _crew_snapshot_for_peer(recipient_peer_id: int, role_snapshot: Dictionary, receipts: Array) -> Dictionary:
	var ship_ids: Dictionary = {}
	var roles: Dictionary = {}
	for key_variant in (role_snapshot.get("roles", {}) as Dictionary).keys():
		var role := (role_snapshot.roles[key_variant] as Dictionary).duplicate(true)
		if int(role.get("peer_id", 0)) == recipient_peer_id:
			ship_ids[StringName(role.get("ship_id", &""))] = true
	for key_variant in (role_snapshot.get("roles", {}) as Dictionary).keys():
		var role := (role_snapshot.roles[key_variant] as Dictionary).duplicate(true)
		if ship_ids.has(StringName(role.get("ship_id", &""))):
			roles[key_variant] = role
	var filtered_receipts: Array = []
	for receipt_variant in receipts:
		var receipt := receipt_variant as Dictionary
		var command := receipt.get("receipt", receipt) as Dictionary
		if int(command.get("peer_id", 0)) == recipient_peer_id \
			or ship_ids.has(StringName(command.get("ship_id", &""))):
			filtered_receipts.append(receipt.duplicate(true))
	var filtered_roles := role_snapshot.duplicate(true)
	filtered_roles["roles"] = roles
	return {"roles": filtered_roles, "receipts": filtered_receipts}


@rpc("any_peer", "reliable")
func _receive_movement_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	# Protocol/build compatibility is negotiated by hello before the transport
	# registers this peer. Movement uses the same authenticated exact envelope
	# as every other intent stream; it has no top-level handshake fields.
	var payload := _accept_secure_rpc(source_peer_id, wire, &"movement")
	if payload.is_empty():
		return
	# One RPC, two ledgers. A packet naming a craft a remote pilot is registered
	# against is a helm command; anything else is an on-foot intent for a body
	# the server simulates. Routing by the entity rather than by "is anyone
	# piloting" is what lets a crewmate walk the cabin of a craft somebody else
	# is flying.
	if _remote_ship_commands.is_registered_pilot_ship(StringName(payload.get("entity_id", &""))):
		var remote_result: Dictionary = _remote_ship_commands.accept_command(source_peer_id, payload)
		movement_intent_result.emit(remote_result.duplicate(true))
		return
	var result: Dictionary = _movement.accept_intent(source_peer_id, payload)
	movement_intent_result.emit(result.duplicate(true))
	_reply_movement_opening(source_peer_id, payload, result)
	_reply_movement_clock_refusal(source_peer_id, payload, result)


func _reply_movement_clock_refusal(peer_id: int, payload: Dictionary, result: Dictionary) -> void:
	if bool(result.get("accepted", false)) or result.get("status") != &"client_tick_too_far_ahead":
		return
	var intent = MovementIntent.from_dictionary(payload)
	if not intent.is_valid() or intent.get_sequence() <= 0 or intent.get_peer_id() != peer_id \
			or peer_id not in get_admitted_peer_ids():
		return
	var body: Dictionary = _movement.get_avatar_snapshot(intent.get_entity_id())
	if body.is_empty() or int(body.owner_peer_id) != peer_id \
			or int(body.entity_generation) != intent.get_entity_generation() \
			or int(body.stream_id) != intent.get_stream_id() or int(body.last_sequence) < 0 \
			or int(body.last_sequence) >= intent.get_sequence() or int(body.last_client_tick) < 0:
		return
	_broadcast_movement_opening.rpc_id(peer_id, {
		"recipient_peer_id": peer_id, "peer_generation": int(_peer_generations.get(peer_id, 0)),
		"session_generation": int(_transport.get_snapshot().session_generation),
		"migration_generation": int(_migration.get_snapshot().migration_generation),
		"entity_id": intent.get_entity_id(), "entity_generation": intent.get_entity_generation(),
		"stream_id": intent.get_stream_id(), "sequence": intent.get_sequence(),
		"client_tick": intent.get_client_tick(), "server_tick": _movement.get_server_tick(),
		"accepted": false, "status": &"client_tick_too_far_ahead",
		"accepted_sequence": int(body.last_sequence), "accepted_client_tick": int(body.last_client_tick),
	})


func _reply_movement_opening(peer_id: int, payload: Dictionary, result: Dictionary) -> void:
	var intent = MovementIntent.from_dictionary(payload)
	if not intent.is_valid() or intent.get_sequence() != 0 or intent.get_peer_id() != peer_id \
			or peer_id not in get_admitted_peer_ids():
		return
	var body: Dictionary = _movement.get_avatar_snapshot(intent.get_entity_id())
	if body.is_empty() or int(body.owner_peer_id) != peer_id \
			or int(body.entity_generation) != intent.get_entity_generation():
		return
	# Only this body ledger answers. Pilot commands returned above, and an
	# unrelated/stale identity is never given an opening acknowledgement.
	_broadcast_movement_opening.rpc_id(peer_id, {
		"recipient_peer_id": peer_id, "peer_generation": int(_peer_generations.get(peer_id, 0)),
		"session_generation": int(_transport.get_snapshot().session_generation),
		"migration_generation": int(_migration.get_snapshot().migration_generation),
		"entity_id": intent.get_entity_id(), "entity_generation": intent.get_entity_generation(),
		"stream_id": intent.get_stream_id(), "sequence": 0,
		"client_tick": intent.get_client_tick(), "server_tick": _movement.get_server_tick(),
		"accepted": bool(result.get("accepted", false)), "status": result.get("status", &"invalid_intent"),
	})


@rpc("authority", "call_remote", "reliable", 0)
func _broadcast_movement_opening(packet: Dictionary) -> void:
	var clock_refusal := packet.get("sequence") is int and int(packet.sequence) > 0
	if is_server() or not is_session_active() or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID \
			or packet.size() != (14 if clock_refusal else 12):
		return
	for field in ["recipient_peer_id", "peer_generation", "session_generation", "migration_generation", "entity_generation", "stream_id", "sequence", "client_tick", "server_tick"]:
		if not packet.get(field) is int or int(packet[field]) < 0 or int(packet[field]) > 9007199254740991:
			return
	if not packet.get("accepted") is bool or not (packet.get("status") is String or packet.get("status") is StringName) \
			or not (packet.get("entity_id") is String or packet.get("entity_id") is StringName) \
			or str(packet.entity_id).is_empty() or str(packet.entity_id).length() > MovementIntent.MAX_ID_LENGTH:
		return
	if int(packet.recipient_peer_id) != multiplayer.get_unique_id() \
			or int(packet.peer_generation) != _next_peer_generation - 1 \
			or int(packet.session_generation) != int(_transport.get_snapshot().session_generation) \
			or int(packet.migration_generation) != int(_migration.get_snapshot().migration_generation) \
			or int(packet.entity_generation) <= 0:
		return
	if clock_refusal:
		for field in ["accepted_sequence", "accepted_client_tick"]:
			if not packet.get(field) is int or int(packet[field]) < 0 or int(packet[field]) > 9007199254740991:
				return
		if packet.accepted or packet.status != &"client_tick_too_far_ahead" \
				or int(packet.accepted_sequence) >= int(packet.sequence) \
				or int(packet.accepted_client_tick) >= int(packet.client_tick):
			return
	movement_intent_result.emit(packet.duplicate(true))


@rpc("any_peer", "reliable")
func _receive_boarding_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(source_peer_id, wire, &"boarding")
	if payload.is_empty():
		return
	process_authenticated_boarding_intent(source_peer_id, payload)


## Trusted host entry: the caller derives all actor/seat fields after an
## authenticated explicit landed-crew request. Ordinary ledger/finalizer apply.
func process_authenticated_boarding_intent(source_peer_id: int, payload: Dictionary, refusal: StringName = &"") -> void:
	if not is_server() or not get_admitted_peer_ids().has(source_peer_id):
		return
	var departure_status: StringName = refusal
	if departure_status.is_empty() and _boarding_departure_guard.is_valid():
		departure_status = _boarding_departure_guard.call(source_peer_id, payload)
	var result: Dictionary = _boarding.accept_intent(source_peer_id, payload) \
		if departure_status.is_empty() else _result(false, departure_status)
	if bool(result.get("accepted", false)) and result.get("status") == &"boarded" \
			and _boarding_result_finalizer.is_valid():
		var finalized: Variant = _boarding_result_finalizer.call(result.duplicate(true), payload.duplicate(true))
		if finalized is Dictionary:
			result = (finalized as Dictionary).duplicate(true)
		else:
			release_exact_server_boarding_occupancy(result.get("occupancy", {}) as Dictionary)
			result = _result(false, &"boarding_finalization_refused")
	_remember(result.duplicate(true))
	boarding_intent_result.emit(result.duplicate(true))
	# Every answered request is answered *to the peer that asked*. A boarding
	# claim is the one intent stream whose sender has to know the verdict before
	# it may present anything: the ledger alone knows whether a berth was free,
	# and a client that never hears back must stay exactly where it stood. A
	# rejected secure envelope returns above and is therefore deliberately never
	# answered -- that silence is what the requester's own timeout is for.
	if _peer != null and _peer_generations.has(source_peer_id):
		_send_boarding_intent_result.rpc_id(
			source_peer_id, _boarding_intent_answer_packet(result, payload)
		)


@rpc("any_peer", "reliable")
func _receive_projectile_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(source_peer_id, wire, &"projectile")
	if payload.is_empty():
		return
	var result: Dictionary = _projectile.accept_fire(source_peer_id, payload)
	projectile_intent_result.emit(result.duplicate(true))


@rpc("any_peer", "reliable")
func _receive_landing_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(source_peer_id, wire, &"landing")
	if payload.is_empty():
		return
	var result: Dictionary = _landing.accept_intent(source_peer_id, payload)
	landing_intent_result.emit(result.duplicate(true))


@rpc("any_peer", "reliable")
func _receive_crew_role_intent(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(source_peer_id, wire, &"crew_role")
	if payload.is_empty():
		return
	var peer_generation := int(_peer_generations.get(source_peer_id, 0))
	var result: Dictionary = _crew_roles.accept_role_intent(
		AUTHORITY_PEER_ID,
		source_peer_id,
		peer_generation,
		StringName(payload.get("avatar_id", &"")),
		StringName(payload.get("requested_role", &"")),
		int(payload.get("request_sequence", 0)),
		StringName(payload.get("ship_id", &"")),
		int(payload.get("ship_generation", 0))
	)
	crew_role_result.emit(result.duplicate(true))


@rpc("any_peer", "reliable")
func _receive_crew_command(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	var payload := _accept_secure_rpc(source_peer_id, wire, &"crew_command")
	if payload.is_empty():
		return
	var command_payload: Dictionary = payload.get("payload", {}) as Dictionary
	var result: Dictionary = _crew_commands.accept_command(
		AUTHORITY_PEER_ID,
		source_peer_id,
		int(_peer_generations.get(source_peer_id, 0)),
		StringName(payload.get("avatar_id", &"")),
		StringName(payload.get("action", &"")),
		int(payload.get("request_sequence", 0)),
		int(payload.get("server_tick", -1)),
		command_payload,
		StringName(payload.get("ship_id", &"")),
		int(payload.get("ship_generation", 0))
	)
	crew_command_result.emit(result.duplicate(true))


@rpc("any_peer", "reliable")
func _receive_hello(wire: Dictionary) -> void:
	if not is_server():
		return
	var source_peer_id := multiplayer.get_remote_sender_id()
	if _peer_generations.has(source_peer_id):
		var prior: Dictionary = _migration.get_peer(source_peer_id)
		if bool(prior.get("active", false)) or not bool(prior.get("rebind_required", false)) \
				or not wire.get("peer_generation") is int \
				or int(wire.peer_generation) <= int(_peer_generations[source_peer_id]):
			# A duplicate/late hello cannot tear down a successful admission.
			transport_rejected.emit(&"stale_peer_generation")
			return
		if not _has_current_migration_attachment(source_peer_id):
			transport_rejected.emit(&"attachment_unavailable")
			return
	if not _peer_generations.has(source_peer_id) and _peer_generations.size() >= _session_max_clients:
		_refuse_hello(source_peer_id, &"session_full")
		return
	var admitted: Dictionary = _lifecycle.admit_peer(source_peer_id, wire)
	if not bool(admitted.get("accepted", false)):
		_refuse_hello(source_peer_id, StringName(admitted.get("status", &"admission_rejected")))
		return
	var peer: Dictionary = admitted.get("peer", {}) as Dictionary
	var peer_id := int(peer.get("peer_id", 0))
	var peer_generation := int(peer.get("peer_generation", 0))
	var registered: Dictionary = _transport.register_peer(
		AUTHORITY_PEER_ID, peer_id, peer_generation
	)
	if not bool(registered.get("accepted", false)):
		_lifecycle.disconnect_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
		_refuse_hello(source_peer_id, StringName(registered.get("status", &"transport_rejected")))
		return
	_peer_generations[peer_id] = peer_generation
	_peer_admission_epoch += 1
	_peer_keepalive_deadlines[peer_id] = Time.get_ticks_msec() + _keepalive_timeout_milliseconds
	_crew_roles.admit_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
	var migration_registered: Dictionary = _migration.register_peer(
		AUTHORITY_PEER_ID, peer_id, peer_generation
	)
	if not bool(migration_registered.get("accepted", false)) \
		and migration_registered.get("status") == &"peer_already_registered":
		migration_registered = _migration.rebind_peer(
			peer_id, _migration.make_packet(peer_id, peer_generation, 0, &"rebind")
		)
	if not bool(migration_registered.get("accepted", false)):
		_lifecycle.disconnect_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
		_peer_generations.erase(peer_id)
		_peer_admission_epoch += 1
		_refuse_hello(source_peer_id, StringName(migration_registered.get("status", &"migration_rejected")))
		return
	var offer := {
		"admission": admitted,
		"migration": migration_registered,
		"transport": {
			"peer_id": peer_id,
			"peer_generation": peer_generation,
			"auth_token": registered.get("auth_token", ""),
		},
		"capacity": get_session_capacity_snapshot(),
		# The boarding ledger's clock, so this peer's first boarding request is
		# stamped inside the authority's window instead of at 0.
		"boarding_server_tick": _boarding.get_server_tick(),
	}
	_send_server_offer.rpc_id(source_peer_id, offer)
	# The shared encoder already advanced before a late peer connected. Seed
	# only this recipient with the current full packet, without changing the
	# encoder baseline used by existing peers' next delta.
	var snapshot: Dictionary = _lifecycle.get_authoritative_snapshot()
	if int(snapshot.get("revision", 0)) > 0:
		var bootstrap: Dictionary = SnapshotDeltaCodec.new().encode(snapshot, true)
		for fragment in _snapshot_fragmenter.fragment(bootstrap, 1, int(snapshot.revision)):
			_broadcast_snapshot_fragment.rpc_id(source_peer_id, fragment)
	peer_admitted.emit(peer_id, offer.duplicate(true))
	_refresh_hosted_directory()


## A refused hello is answered, not ignored: the peer is told why and its ENet
## link is closed once that answer has gone out. Left connected, a refused peer
## sat on a host slot forever and its player watched "Contacting the session
## host." with nothing ever coming back.
func _refuse_hello(source_peer_id: int, status: StringName) -> void:
	transport_rejected.emit(status)
	if _peer == null or source_peer_id <= AUTHORITY_PEER_ID \
			or not multiplayer.get_peers().has(source_peer_id):
		return
	_send_admission_refused.rpc_id(source_peer_id, String(status))
	var link := _peer.get_peer(source_peer_id)
	if link != null:
		link.peer_disconnect_later()


@rpc("authority", "call_remote", "reliable")
func _send_admission_refused(status: String) -> void:
	if is_server() or not _configured:
		return
	shutdown(StringName(status) if not status.is_empty() else &"admission_rejected")


@rpc("authority", "call_remote", "reliable")
func _send_server_offer(offer: Dictionary) -> void:
	if is_server() or not _configured or multiplayer.get_remote_sender_id() != AUTHORITY_PEER_ID:
		return
	for field in ["admission", "migration", "transport"]:
		if not offer.get(field) is Dictionary:
			return
	var admission: Dictionary = offer.admission
	var migration: Dictionary = offer.migration
	var transport: Dictionary = offer.transport
	if admission.get("accepted") != true or migration.get("accepted") != true \
			or not admission.get("peer") is Dictionary or not migration.get("epoch") is Dictionary:
		return
	var identity: Dictionary = admission.peer
	var epoch: Dictionary = migration.epoch
	for field in ["schema_version", "protocol_version", "package_generation", "peer_id", "peer_generation"]:
		if not identity.get(field) is int or int(identity[field]) <= 0 or int(identity[field]) > SessionMigration.MAX_SAFE_INTEGER:
			return
	if identity.schema_version != SessionHandshake.SCHEMA_VERSION \
			or identity.get("protocol_id") != SessionHandshake.PROTOCOL_ID \
			or identity.protocol_version != _handshake_protocol_version \
			or identity.package_generation != _handshake_package_generation \
			or identity.peer_id != multiplayer.get_unique_id() or identity.peer_generation != _next_peer_generation - 1:
		return
	for field in ["peer_id", "peer_generation"]:
		if not transport.get(field) is int or transport[field] != identity[field] \
				or not migration.get(field) is int or migration[field] != identity[field]:
			return
	if epoch.size() != 3:
		return
	for field in ["package_generation", "session_generation", "migration_generation"]:
		if not epoch.get(field) is int or int(epoch[field]) <= 0 or int(epoch[field]) > SessionMigration.MAX_SAFE_INTEGER:
			return
	var current_epoch: Dictionary = _migration.get_snapshot()
	if epoch.package_generation != _handshake_package_generation \
			or int(epoch.session_generation) < int(current_epoch.session_generation) \
			or int(epoch.migration_generation) < int(current_epoch.migration_generation) \
			or int(epoch.session_generation) - int(current_epoch.session_generation) != int(epoch.migration_generation) - int(current_epoch.migration_generation):
		return
	var current_identity: Dictionary = (_server_offer.get("admission", {}) as Dictionary).get("peer", {})
	if int(current_identity.get("peer_generation", 0)) >= int(identity.peer_generation):
		return
	# Multiplayer polling can deliver this offer before our first process frame
	# after a stall. Check wall time before adopting any host-supplied authority.
	if _expire_pending_join_if_due():
		return
	_retire_pending_join()
	# A new peer can join after several host rotations without receiving their
	# earlier notices. Adopt that authenticated epoch before publishing admission.
	if epoch.session_generation != current_epoch.session_generation or epoch.migration_generation != current_epoch.migration_generation:
		_adopt_client_migration_epoch(int(identity.protocol_version), epoch)
	_server_offer = offer.duplicate(true)
	if offer.get("boarding_server_tick") is int and int(offer.get("boarding_server_tick")) >= 0:
		_note_boarding_server_tick_heard(int(offer.get("boarding_server_tick")))
	_transport.register_peer(
		AUTHORITY_PEER_ID, int(transport.peer_id), int(identity.peer_generation)
	)
	peer_admitted.emit(
		int((offer.get("admission", {}) as Dictionary).get("peer", {}).get("peer_id", 0)),
		offer.duplicate(true)
	)


@rpc("authority", "call_remote", "reliable")
func _broadcast_snapshot_fragment(fragment: Dictionary) -> void:
	if is_server():
		return
	var reassembled: Dictionary = _snapshot_fragmenter.accept(fragment, Time.get_ticks_msec())
	if not bool(reassembled.get("accepted", false)) or reassembled.get("status") != &"reassembled":
		return
	var packet: Dictionary = reassembled.get("packet", {}) as Dictionary
	var decoded: Dictionary = _snapshot_delta_decoder.decode(packet)
	if not bool(decoded.get("accepted", false)):
		_last_result = decoded.duplicate(true)
		return
	var decoded_packet: Dictionary = decoded.get("packet", {}) as Dictionary
	var ordering: Dictionary = _snapshot_jitter.get_snapshot()
	if decoded.get("status") == &"full_snapshot" and int(ordering.last_released_revision) == 0:
		# Validate authority, schema, identities and lifecycle ordering before
		# adopting a first full baseline whose earlier revisions cannot arrive.
		var baseline: Dictionary = _lifecycle.apply_replica_snapshot(AUTHORITY_PEER_ID, decoded_packet)
		if bool(baseline.get("accepted", false)):
			_snapshot_jitter.reset(int(ordering.migration_generation), int(decoded_packet.revision))
			_snapshot_jitter.push(decoded_packet)
			_snapshot_jitter.pop_ready()
		snapshot_applied.emit(baseline.duplicate(true))
		_last_result = baseline.duplicate(true)
		return
	var buffered: Dictionary = _snapshot_jitter.push(decoded_packet)
	if not bool(buffered.get("accepted", false)):
		# The stream is reliable and ordered, so a tick gap past the window (the
		# host skipped publishing through a long stall or a surface visit) or a
		# full window means the missing revisions are never coming. Without
		# this the buffer waited for them forever and every later snapshot --
		# movement, ownership, projectiles, craft poses -- was dropped for the
		# rest of the session. The decoded packet is complete, so it is
		# validated as a fresh baseline and the window restarts behind it.
		var status := StringName(buffered.get("status", &""))
		if status == &"snapshot_gap_too_large" or status == &"buffer_full":
			var rebased: Dictionary = _lifecycle.apply_replica_snapshot(AUTHORITY_PEER_ID, decoded_packet)
			if bool(rebased.get("accepted", false)):
				_snapshot_jitter.reset(int(ordering.migration_generation), int(decoded_packet.revision))
				_snapshot_jitter.push(decoded_packet)
				_snapshot_jitter.pop_ready()
				_snapshot_rebaselines += 1
				snapshot_applied.emit(rebased.duplicate(true))
				_last_result = rebased.duplicate(true)
				return
		_last_result = buffered.duplicate(true)
		return
	while true:
		var ready: Dictionary = _snapshot_jitter.pop_ready()
		if ready.is_empty():
			break
		var applied: Dictionary = _lifecycle.apply_replica_snapshot(AUTHORITY_PEER_ID, ready)
		snapshot_applied.emit(applied.duplicate(true))
		_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _broadcast_moving_interior_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("relationship") or not packet.has("migration_generation"):
		moving_interior_result.emit(_result(false, &"invalid_moving_interior_snapshot"))
		return
	var generation := int(packet.get("migration_generation", 0))
	var current_generation := int(_moving_relationship_stream.get_snapshot().get("migration_generation", 1))
	if generation != current_generation:
		moving_interior_result.emit(_result(false, &"stale_migration_generation"))
		return
	var applied := consume_moving_interior_snapshot(packet)
	moving_interior_result.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _broadcast_moving_interior_release(packet: Dictionary) -> void:
	if is_server():
		return
	var entity_id := StringName(packet.get("entity_id", &""))
	if entity_id.is_empty() or int(packet.get("entity_generation", 0)) <= 0:
		return
	_moving_replica.detach_entity(entity_id)
	_moving_replica_samples.erase(entity_id)
	_moving_replica_binding.detach(entity_id)
	_moving_replica_binding_ids.erase(entity_id)
	moving_interior_result.emit(_result(true, &"moving_interior_release_applied", {"entity_id": entity_id}))


@rpc("authority", "call_remote", "reliable")
func _send_projectile_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	var applied := _apply_projectile_replica_snapshot(packet)
	projectile_replica_result.emit(applied.duplicate(true))
	projectile_replica_packet.emit(packet.duplicate(true), applied.duplicate(true))


func _apply_projectile_replica_snapshot(packet: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"authority_required"))
	if not packet.has("revision") or not packet.has("server_tick") \
			or not packet.has("migration_generation") \
			or not packet.has("projectile") or not packet.has("terminal"):
		return _remember(_result(false, &"invalid_projectile_snapshot"))
	if Marshalls.variant_to_base64(packet).to_utf8_buffer().size() > MAX_PROJECTILE_REPLICATION_PACKET_BYTES:
		return _remember(_result(false, &"projectile_packet_too_large"))
	var packet_revision_variant: Variant = packet.get("revision")
	var packet_tick_variant: Variant = packet.get("server_tick")
	var migration_variant: Variant = packet.get("migration_generation")
	var terminal_variant: Variant = packet.get("terminal")
	if not packet_revision_variant is int or int(packet_revision_variant) <= 0 \
			or not packet_tick_variant is int or int(packet_tick_variant) < 0 \
			or not migration_variant is int or int(migration_variant) <= 0 \
			or not terminal_variant is bool:
		return _remember(_result(false, &"invalid_projectile_snapshot"))
	var projectile: Dictionary = packet.get("projectile", {}) as Dictionary
	var validation := _validate_projectile_replica_snapshot(projectile)
	if not bool(validation.get("accepted", false)):
		return _remember(validation)
	var migration_generation := int(packet.get("migration_generation", 0))
	if migration_generation < _projectile_replica_migration_generation:
		return _remember(_result(false, &"stale_migration_generation"))
	if migration_generation > _projectile_replica_migration_generation:
		_reset_projectile_replica_state(migration_generation)
	var projectile_id := StringName(projectile.get("projectile_id", &""))
	var generation := int(projectile.get("projectile_generation", 0))
	var prior_generation := int(_projectile_replica_generations.get(projectile_id, 0))
	if generation < prior_generation:
		return _remember(_result(false, &"stale_projectile_generation"))
	var packet_revision := int(packet_revision_variant)
	if packet_revision <= int(_projectile_replica_packet_revisions.get(projectile_id, 0)):
		return _remember(_result(false, &"stale_projectile_revision"))
	var server_tick := int(projectile.get("last_update_tick", 0))
	if server_tick <= int(_projectile_replica_ticks.get(projectile_id, -1)):
		return _remember(_result(false, &"stale_projectile_tick"))
	if generation <= int(_projectile_replica_terminal_generations.get(projectile_id, 0)):
		return _remember(_result(false, &"projectile_generation_terminal"))
	if generation > prior_generation:
		_projectile_replica_samples.erase(projectile_id)
		_projectile_replica_generations[projectile_id] = generation
		_projectile_replica_terminal_generations.erase(projectile_id)
		_projectile_replica_tombstones.erase(projectile_id)
	_projectile_replica_packet_revisions[projectile_id] = packet_revision
	_projectile_replica_ticks[projectile_id] = server_tick
	if bool(packet.get("terminal", false)) or StringName(projectile.get("state", &"")) != &"flying":
		_projectile_replica_samples.erase(projectile_id)
		_projectile_replica_terminal_generations[projectile_id] = generation
		_retire_projectile_replica_id(projectile_id)
		return _remember(_result(true, &"projectile_terminal_applied", {
			"projectile_id": projectile_id,
			"state": StringName(projectile.get("state", &"")),
		}))
	var local_packet := packet.duplicate(true)
	_projectile_replica_revision += 1
	local_packet["revision"] = _projectile_replica_revision
	var applied := consume_projectile_snapshot(local_packet)
	var status := StringName(applied.get("status", &""))
	if status == &"snapshot_gap_too_large" or status == &"buffer_full":
		# The channel is reliable and ordered and local revisions are
		# contiguous, so a server-tick gap here is ticks spent on terminals or
		# other peers' packets, never a packet still to come. Without this the
		# refused revision was never released and every later flying update
		# was held until the window filled, then dropped for the session.
		_projectile_jitter.reset(_projectile_replica_migration_generation, _projectile_replica_revision)
		applied = consume_projectile_snapshot(local_packet)
	# Consumers use the existing generation fence to distinguish a launch
	# from later updates, independently of the visual pool lifetime.
	applied["first_admission"] = generation > prior_generation
	return _remember(applied)


## A retired id keeps its fences (generation, revision and tick cursors, and
## the lifecycle receipt GameFlow checks) until more than
## `PROJECTILE_REPLICA_TOMBSTONE_LIMIT` ids have retired after it.
func _retire_projectile_replica_id(projectile_id: StringName) -> void:
	_projectile_replica_tombstones.erase(projectile_id)
	_projectile_replica_tombstones[projectile_id] = true
	while _projectile_replica_tombstones.size() > PROJECTILE_REPLICA_TOMBSTONE_LIMIT:
		var oldest := StringName(_projectile_replica_tombstones.keys()[0])
		_projectile_replica_tombstones.erase(oldest)
		_projectile_replica_generations.erase(oldest)
		_projectile_replica_terminal_generations.erase(oldest)
		_projectile_replica_samples.erase(oldest)
		_projectile_replica_ticks.erase(oldest)
		_projectile_replica_packet_revisions.erase(oldest)


func _reset_projectile_replica_state(migration_generation: int) -> void:
	_projectile_replica_tombstones.clear()
	_projectile_replica_samples.clear()
	_projectile_replica_generations.clear()
	_projectile_replica_ticks.clear()
	_projectile_replica_packet_revisions.clear()
	_projectile_replica_terminal_generations.clear()
	_projectile_replica_revision = 0
	_projectile_replica_migration_generation = maxi(1, migration_generation)
	_projectile_jitter.reset(_projectile_replica_migration_generation)


@rpc("authority", "call_remote", "reliable")
func _send_damage_respawn_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	var applied := consume_damage_respawn_snapshot(packet)
	damage_respawn_result.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _send_landing_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	var applied := consume_landing_snapshot(packet)
	landing_intent_result.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _send_boarding_intent_result(packet: Dictionary) -> void:
	if is_server():
		return
	var applied := consume_boarding_intent_result(packet)
	var status := StringName(applied.get("status", &""))
	if status == &"invalid_boarding_result" or status == &"stale_boarding_result" \
			or status == &"stale_server_tick":
		return
	boarding_intent_result.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _send_boarding_snapshot(packet: Dictionary) -> void:
	if is_server():
		return
	var applied := consume_boarding_ownership_snapshot(packet)
	seat_occupancy_result.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _send_remote_ship_pilot_resync(packet: Dictionary) -> void:
	if is_server():
		return
	var generation := int(packet.get("migration_generation", 0))
	if generation <= 0 or not packet.get("pilot", {}) is Dictionary:
		return
	var current := int(_remote_pilot_replica.get("migration_generation", 0))
	if generation < current:
		return
	_remote_pilot_replica = {
		"migration_generation": generation,
		"pilot": (packet.get("pilot", {}) as Dictionary).duplicate(true),
		"presentation_only": true,
	}


@rpc("authority", "call_remote", "reliable")
func _send_moving_interior_resync(packet: Dictionary) -> void:
	_apply_moving_interior_resync(packet)


func _apply_moving_interior_resync(packet: Dictionary) -> Dictionary:
	if is_server():
		return _remember(_result(false, &"authority_required"))
	if not packet.has("authority_peer_id") or not packet.has("recipient_peer_id") \
			or not packet.has("migration_generation") or not packet.has("revision") \
			or not packet.has("relationships"):
		return _remember(_result(false, &"invalid_moving_interior_resync"))
	if int(packet.get("authority_peer_id", 0)) != AUTHORITY_PEER_ID:
		return _remember(_result(false, &"foreign_moving_interior_resync"))
	if _configured and multiplayer.get_unique_id() != int(packet.get("recipient_peer_id", 0)):
		return _remember(_result(false, &"foreign_moving_interior_resync"))
	if Marshalls.variant_to_base64(packet).to_utf8_buffer().size() > MAX_MOVING_INTERIOR_PACKET_BYTES:
		return _remember(_result(false, &"moving_interior_packet_too_large"))
	var resync_revision := int(packet.get("revision", 0))
	var relationships_variant: Variant = packet.get("relationships")
	if not relationships_variant is Array or (relationships_variant as Array).size() > 128:
		return _remember(_result(false, &"invalid_moving_interior_resync"))
	var released_list_variant: Variant = packet.get("released_entities", [])
	if not released_list_variant is Array or (released_list_variant as Array).size() > 128:
		return _remember(_result(false, &"invalid_moving_interior_resync"))
	var generation := int(packet.get("migration_generation", 0))
	var current_generation := int(_moving_relationship_stream.get_snapshot().get("migration_generation", 1))
	if generation < current_generation:
		return _remember(_result(false, &"stale_migration_generation"))
	if generation == current_generation and resync_revision < _moving_resync_revision:
		return _remember(_result(false, &"stale_moving_interior_resync"))
	if generation > current_generation:
		var reset_result := _reset_moving_interior_jitter(generation)
		if not bool(reset_result.get("accepted", false)):
			return _remember(reset_result)
	var snapshot_revision := int(packet.get("snapshot_revision", packet.get("revision", 0)))
	if snapshot_revision < int(_moving_jitter.get_snapshot().next_revision) - 1:
		return _remember(_result(false, &"stale_moving_interior_resync"))
	var applied_count := 0
	for relationship_variant in relationships_variant as Array:
		if not relationship_variant is Dictionary:
			return _remember(_result(false, &"invalid_moving_interior_relationship"))
		var relationship := relationship_variant as Dictionary
		var applied := _present_moving_interior_relationship({
			"revision": snapshot_revision,
			"server_tick": int(relationship.get("server_tick", -1)),
			"relationship": relationship,
		}, Transform3D.IDENTITY, 1.0)
		if not bool(applied.get("accepted", false)):
			return _remember(_result(false, applied.get("status", &"moving_interior_resync_rejected")))
		applied_count += 1
	for released_item in released_list_variant as Array:
		if not released_item is String and not released_item is StringName:
			return _remember(_result(false, &"invalid_moving_interior_resync"))
		var released_id := StringName(released_item)
		_moving_replica.detach_entity(released_id)
		_moving_replica_samples.erase(released_id)
		_moving_replica_binding.detach(released_id)
		_moving_replica_binding_ids.erase(released_id)
	_moving_jitter.reset(generation, snapshot_revision + 1)
	_moving_resync_revision = resync_revision
	return _remember(_result(true, &"moving_interior_resync_applied", {
		"generation": generation,
		"relationship_count": applied_count,
		"released_count": (released_list_variant as Array).size(),
	}))


@rpc("authority", "call_remote", "reliable")
func _broadcast_crew_snapshot_fragment(fragment: Dictionary) -> void:
	if is_server():
		return
	var reassembled: Dictionary = _crew_snapshot_fragmenter.accept(fragment, Time.get_ticks_msec())
	if not bool(reassembled.get("accepted", false)) or reassembled.get("status") != &"reassembled":
		return
	var generation := int(fragment.get("generation", 0))
	var revision := int(fragment.get("revision", 0))
	var current_generation := int(_migration.get_snapshot().get("migration_generation", 1))
	if generation != current_generation or revision <= _crew_snapshot_revision:
		crew_snapshot_applied.emit(_result(false, &"stale_crew_snapshot"))
		return
	var packet: Dictionary = reassembled.get("packet", {}) as Dictionary
	var encoded_text := String(packet.get("crew_snapshot", ""))
	var decoded: Dictionary = _crew_snapshot_codec.decode(encoded_text.to_utf8_buffer())
	if not bool(decoded.get("accepted", false)):
		crew_snapshot_applied.emit(decoded.duplicate(true))
		return
	var snapshot: Dictionary = decoded.get("snapshot", {}) as Dictionary
	if int(snapshot.get("migration_generation", 0)) != generation:
		crew_snapshot_applied.emit(_result(false, &"stale_crew_snapshot"))
		return
	_crew_snapshot_revision = revision
	_crew_replica_snapshot = snapshot.duplicate(true)
	var applied := _result(true, &"crew_snapshot_applied", {"revision": revision, "snapshot": _crew_replica_snapshot})
	crew_snapshot_applied.emit(applied.duplicate(true))
	_last_result = applied.duplicate(true)


@rpc("authority", "call_remote", "reliable")
func _broadcast_prediction_correction(packet: Dictionary) -> void:
	if is_server():
		return
	# The replica applies the packet explicitly through apply_prediction_correction.
	# Transport delivery alone never mutates prediction or gameplay state.


## ENet's packet throttle also sizes a peer's reliable window. Every stream
## here is reliable and already rate-limited by its own per-recipient budget,
## but ENet read round-trip spikes from a host frame stall as congestion and
## stepped the throttle down, to 0 for some peers: one MTU in flight per round
## trip. That peer's snapshot and moving-interior streams then fell tens of
## ticks behind the others, and every intent it stamped from that stale clock
## was either refused as too old or reconciled against a pose tens of ticks old.
## The throttle is kept at full scale (no deceleration); the interval and the
## acceleration are ENet's defaults. Configured on both ends of the link.
const PEER_THROTTLE_INTERVAL_MSEC := 5000
const PEER_THROTTLE_ACCELERATION := 2
const PEER_THROTTLE_DECELERATION := 0


func _hold_peer_packet_throttle(peer_id: int) -> void:
	var enet := _peer as ENetMultiplayerPeer
	if enet == null:
		return
	# A client's only direct ENet link is the server; `peer_connected` also
	# announces relayed crewmates, which `get_peer()` would log as missing.
	if enet.get_unique_id() != MultiplayerPeer.TARGET_PEER_SERVER \
			and peer_id != MultiplayerPeer.TARGET_PEER_SERVER:
		return
	var link := enet.get_peer(peer_id)
	if link == null:
		return
	_native_peer_links[peer_id] = link
	link.throttle_configure(
		PEER_THROTTLE_INTERVAL_MSEC, PEER_THROTTLE_ACCELERATION, PEER_THROTTLE_DECELERATION
	)


func _configure_multiplayer() -> void:
	if _configured:
		return
	_configured = true
	# All gameplay and roster messages are admitted and sent by this host.
	# Engine peer relays would advertise unadmitted clients to each other, and
	# can send to a second reset ENet link during simultaneous disconnects
	# before our peer_disconnected callback removes its admission.
	if _is_server and multiplayer is SceneMultiplayer:
		(multiplayer as SceneMultiplayer).server_relay = false
	if not multiplayer.peer_connected.is_connected(_on_peer_connected):
		multiplayer.peer_connected.connect(_on_peer_connected)
	if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	if not multiplayer.server_disconnected.is_connected(_on_server_disconnected):
		multiplayer.server_disconnected.connect(_on_server_disconnected)
	if not multiplayer.connection_failed.is_connected(_on_connection_failed):
		multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.multiplayer_peer = _peer


func _on_peer_connected(peer_id: int) -> void:
	_hold_peer_packet_throttle(peer_id)
	if is_server() or peer_id != AUTHORITY_PEER_ID:
		return
	_send_peer_hello()


func _send_peer_hello() -> void:
	var hello := LifecycleAdapter.create_hello(
		multiplayer.get_unique_id(), _next_peer_generation,
		_handshake_protocol_version, _handshake_package_generation, 1
	)
	_next_peer_generation += 1
	_receive_hello.rpc_id(AUTHORITY_PEER_ID, hello)


func _on_peer_disconnected(peer_id: int, reason: StringName = &"disconnect") -> void:
	_native_peer_links.erase(peer_id)
	if not is_server():
		return
	var peer_generation := int(_peer_generations.get(peer_id, 0))
	if peer_generation <= 0:
		return
	var receipt: Dictionary = _lifecycle.disconnect_peer(
		AUTHORITY_PEER_ID, peer_id, peer_generation
	)
	_migration.disconnect_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
	_security_strikes.erase(peer_id)
	_secure_window_counts.erase(peer_id)
	_boarding.release_peer(AUTHORITY_PEER_ID, peer_id)
	var disconnected_ship_ids: Array = []
	for ship_variant in (_ship_ownership.get_snapshot().get("ships", []) as Array):
		var ship := ship_variant as Dictionary
		if int(ship.get("owner_peer_id", 0)) == peer_id:
			disconnected_ship_ids.append(StringName(ship.get("ship_id", &"")))
	var disconnected_seat_ids: Array = []
	for assignment_variant in (_seat_authority.get_snapshot().get("assignments", []) as Array):
		var assignment := assignment_variant as Dictionary
		if int(assignment.get("occupant_peer_id", 0)) == peer_id:
			disconnected_seat_ids.append(StringName(assignment.get("seat_id", &"")))
	_crew_roles.release_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
	_crew_commands.release_peer(AUTHORITY_PEER_ID, peer_id, peer_generation)
	_seat_authority.release_peer(AUTHORITY_PEER_ID, peer_id)
	_ship_ownership.release_peer(AUTHORITY_PEER_ID, peer_id)
	_movement.release_peer(AUTHORITY_PEER_ID, peer_id)
	for ship_id_variant in disconnected_ship_ids:
		_ownership_transition_states[StringName(ship_id_variant)] = &"disconnected"
	for seat_id_variant in disconnected_seat_ids:
		_boarding_transition_states[StringName(seat_id_variant)] = &"disconnected"
	var dropped_moving_entities: Dictionary = {}
	for relationship_key_variant in _seat_moving_relationships.keys():
		var relationship_key := String(relationship_key_variant)
		if relationship_key.begins_with("%d:" % peer_id):
			var dropped_relationship := _seat_moving_relationships[relationship_key_variant] as Dictionary
			var dropped_entity_id := StringName(dropped_relationship.get("entity_id", &""))
			if not dropped_entity_id.is_empty():
				dropped_moving_entities[dropped_entity_id] = maxi(
					1, int(dropped_relationship.get("entity_generation", 1))
				)
			_seat_moving_relationships.erase(relationship_key_variant)
	for prediction_id_variant in _prediction_entities.keys():
		var prediction_id := StringName(prediction_id_variant)
		var prediction_entity := _prediction_entities[prediction_id] as Dictionary
		if int(prediction_entity.get("owner_peer_id", 0)) == peer_id:
			_prediction.retire_entity(
				AUTHORITY_PEER_ID, prediction_id, int(prediction_entity.get("entity_generation", 0))
			)
			_prediction_entities.erase(prediction_id)
	_peer_generations.erase(peer_id)
	_peer_admission_epoch += 1
	_peer_keepalive_deadlines.erase(peer_id)
	_moving_recipient_budgets.erase(peer_id)
	_moving_recipient_entities.erase(peer_id)
	_moving_recipient_pending.erase(peer_id)
	_moving_recipient_revisions.erase(peer_id)
	_projectile_recipient_budgets.erase(peer_id)
	_projectile_recipient_pending.erase(peer_id)
	_projectile_published_generations.erase(peer_id)
	_reset_projectile_replica_state(_projectile_replica_migration_generation)
	_refresh_hosted_directory()
	for source_id_variant in _projectile_sources.keys():
		var source_id := StringName(source_id_variant)
		var source := _projectile_sources[source_id] as Dictionary
		if int(source.get("owner_peer_id", 0)) == peer_id:
			var projectile_retirement: Dictionary = _projectile.retire_source(
				AUTHORITY_PEER_ID, source_id, int(source.get("source_generation", 0))
			)
			if bool(projectile_retirement.get("accepted", false)):
				_abort_canonical_projectiles_for_source(
					source_id, int(source.get("source_generation", 0))
				)
				_projectile_sources.erase(source_id)
	for entity_id_variant in _landing_entities.keys():
		var entity_id := StringName(entity_id_variant)
		var entity := _landing_entities[entity_id] as Dictionary
		if int(entity.get("owner_peer_id", 0)) == peer_id:
			_landing.retire_entity(
				AUTHORITY_PEER_ID, entity_id, int(entity.get("entity_generation", 0))
			)
			_landing_entities.erase(entity_id)
			_landing_authoritative_records.erase(entity_id)
	for damage_id_variant in _damage_entities.keys():
		var damage_id := StringName(damage_id_variant)
		var damage_entity := _damage_entities[damage_id] as Dictionary
		if int(damage_entity.get("owner_peer_id", 0)) == peer_id:
			_damage_respawn.retire_entity(
				AUTHORITY_PEER_ID, damage_id, int(damage_entity.get("entity_generation", 0))
			)
			_damage_entities.erase(damage_id)
			_damage_authoritative_records.erase(damage_id)
	if _moving_occupants.has(peer_id):
		var peer_release: Dictionary = _moving_interior.release_peer(AUTHORITY_PEER_ID, peer_id)
		for occupancy_variant in (peer_release.get("occupancies", []) as Array):
			var occupancy := occupancy_variant as Dictionary
			var occupancy_entity_id := StringName(occupancy.get("entity_id", &""))
			if not occupancy_entity_id.is_empty():
				dropped_moving_entities[occupancy_entity_id] = maxi(
					1, int(occupancy.get("entity_generation", 1))
				)
		_moving_occupants.erase(peer_id)
	# The server stops publishing a dropped peer's relationships, but silence is
	# not a release: without an explicit one every remaining client keeps the
	# last pose it received and draws the crew member who left as a motionless
	# body standing in the moving cabin for the rest of the session.
	_release_moving_interior_entities_for_remaining_peers(dropped_moving_entities)
	receipt["reason"] = reason
	peer_disconnected.emit(peer_id, receipt.duplicate(true))
	if reason == &"timeout":
		peer_keepalive_timeout.emit(peer_id, receipt.duplicate(true))


func _on_server_disconnected() -> void:
	if not is_server():
		shutdown(&"server_disconnected")


## ENet gave up reaching the host. The client was never connected, so this is
## not `server_disconnected`; without it the join stayed "connecting" forever
## and every later join answered `already_started`.
func _on_connection_failed() -> void:
	if _configured and not is_server():
		shutdown(&"connection_failed")


func _release_moving_interior_entities_for_remaining_peers(entities: Dictionary) -> void:
	if entities.is_empty():
		return
	for entity_variant in entities.keys():
		var entity_id := StringName(entity_variant)
		var entity_generation := maxi(1, int(entities[entity_variant]))
		for remaining_variant in _peer_generations.keys():
			var remaining_peer := int(remaining_variant)
			var recipient_entities: Dictionary = _moving_recipient_entities.get(remaining_peer, {}) as Dictionary
			recipient_entities.erase(entity_id)
			_moving_recipient_entities[remaining_peer] = recipient_entities
			var recipient_pending: Dictionary = _moving_recipient_pending.get(remaining_peer, {}) as Dictionary
			recipient_pending.erase(entity_id)
			_moving_recipient_pending[remaining_peer] = recipient_pending
			if _moving_recipient_budgets.has(remaining_peer):
				_moving_recipient_budgets[remaining_peer]["pending_count"] = recipient_pending.size()
			if _peer != null:
				_send_moving_interior_release_packet(remaining_peer, {
					"entity_id": entity_id,
					"entity_generation": entity_generation,
				})


func _seat_relationship_key(peer_id: int, avatar_id: StringName) -> String:
	return "%d:%s" % [peer_id, String(avatar_id)]


func _validate_seat_moving_frame(seat_record: Dictionary) -> StringName:
	var frame_id := StringName(seat_record.get("frame_id", &""))
	if frame_id.is_empty():
		return &""
	var requested_generation := int(seat_record.get("seat_generation", 0))
	for frame_variant in _moving_interior.get_snapshot().get("frames", []) as Array:
		var frame := frame_variant as Dictionary
		if StringName(frame.get("frame_id", &"")) == frame_id:
			if int(frame.get("frame_generation", 0)) != requested_generation:
				return &"moving_interior_frame_generation_mismatch"
			return &""
	return &"moving_interior_frame_unavailable"


func _relationship_for_seat_assignment(assignment: Dictionary) -> RefCounted:
	var frame_id := StringName(assignment.get("frame_id", &""))
	var frame_generation := 0
	if not frame_id.is_empty():
		for frame_variant in _moving_interior.get_snapshot().get("frames", []) as Array:
			var frame := frame_variant as Dictionary
			if StringName(frame.get("frame_id", &"")) == frame_id:
				frame_generation = int(frame.get("frame_generation", 0))
				break
	var server_tick := int(_moving_interior.get_snapshot().get("server_tick", 0))
	return MovingInteriorRelationship.create(
		server_tick,
		StringName(assignment.get("avatar_id", &"")),
		int(assignment.get("seat_generation", 0)),
		frame_id,
		frame_generation,
		Transform3D.IDENTITY,
		Vector3.ZERO,
		Vector3.ZERO,
		int(assignment.get("claim_sequence", 0)),
		MovingInteriorRelationship.STATE_SEATED
	)


func _make_secure_rpc_packet(stream_id: StringName, payload: Dictionary) -> Dictionary:
	var sequence := int(_secure_sequences.get(stream_id, -1)) + 1
	_secure_sequences[stream_id] = sequence
	return _transport.make_packet(
		multiplayer.get_unique_id(), _next_peer_generation - 1, stream_id, sequence, payload
	)


func _accept_secure_rpc(source_peer_id: int, packet: Dictionary, stream_id: StringName) -> Dictionary:
	var now := Time.get_ticks_msec()
	if now - _secure_window_started >= SECURE_WINDOW_MILLISECONDS:
		_secure_window_started = now
		_secure_window_counts.clear()
	var count := int(_secure_window_counts.get(source_peer_id, 0))
	if count >= MAX_SECURE_PACKETS_PER_WINDOW:
		_security_strikes[source_peer_id] = int(_security_strikes.get(source_peer_id, 0)) + 1
		return {}
	_secure_window_counts[source_peer_id] = count + 1
	var checked: Dictionary = _transport.accept_packet(source_peer_id, packet)
	if not bool(checked.get("accepted", false)):
		_security_strikes[source_peer_id] = int(_security_strikes.get(source_peer_id, 0)) + 1
		return {}
	if StringName(checked.get("stream_id", &"")) != stream_id:
		_security_strikes[source_peer_id] = int(_security_strikes.get(source_peer_id, 0)) + 1
		return {}
	return checked.get("payload", {}) as Dictionary




func _result(accepted: bool, status: StringName, payload: Dictionary = {}) -> Dictionary:
	var result := {"accepted": accepted, "status": status}
	for key in payload:
		result[key] = payload[key]
	return result


func _remember(result: Dictionary) -> Dictionary:
	_last_result = result.duplicate(true)
	return _last_result.duplicate(true)
