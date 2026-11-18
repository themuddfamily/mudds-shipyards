extends Node

## Read-only exported-game telemetry. No input, actor writes, gameplay actions,
## timing overrides, or process shutdown: the external OS-input driver owns those.
var _station_flash: bool = false
var _station_flash_sequence: int = 0
var _station_flash_support: Dictionary = {}
var _game: GameFlow
var _guided := false
var _guided_sequence := 0
var _guided_last_gameplay: Dictionary = {}
const LIFE_ROUTES := {
	"life-tow": {"ship": ^"TorrentInterceptor",
		"activity": ^"OperationalLattice/Activities/CentralTowServiceActivity",
		"movers": ["_gantry_carriage", "_gantry_tool", "_service_arm_shoulder", "_service_arm_elbow", "_service_arm_tool"],
		"drones": true, "bounded": false},
	"life-gantry": {"ship": ^"JovianLightFreighter",
		"activity": ^"OperationalLattice/Activities/FreightApproachGantry",
		"movers": ["_gantry_carriage", "_gantry_tool"], "drones": false, "bounded": true},
	"life-arm": {"ship": ^"ZenithInterceptor",
		"activity": ^"OperationalLattice/Activities/AftOperationsActivity",
		"movers": ["_service_arm_shoulder", "_service_arm_elbow", "_service_arm_tool"],
		"drones": false, "bounded": true},
	"life-patrol": {"ship": ^"TorrentInterceptor",
		"activity": ^"OperationalLattice/Activities/HabitatServicePatrol",
		"movers": [], "drones": true, "bounded": true,
		"door": ^"HabitatSpine/MainAccess"},
}
var _cinder_supply := false
var _hauler_supply := false
var _supply_sequence := 0
var _zenith_reuse := false
var _zenith_handback := false
var _handback_torrent: HeroShip
var _handback_sequence := 0
const AURORA_VISIT_TYPE := preload("res://scripts/game/planetary_surface_visit_expedition.gd")
var _aurora_outbound := false
var _aurora_support: Dictionary = {}
var _aurora_support_frame := -1
var _aurora_departure_geometry: Dictionary = {}
var _arrow := false
var _torrent_reuse := false
var _torrent_damaged := false
var _torrent_handoff := false
var _handoff_arrow: HeroShip
var _handoff_initial: Dictionary = {}
var _handoff_interacts: Dictionary = {}
var _torrent_damage_authority: Node
var _torrent_incoming: Dictionary = {}
var _torrent_incoming_count := 0
var _torrent_incoming_last: Dictionary = {}
var _torrent_incoming_damage := 0.0
var _torrent_incoming_violation := false
var _torrent_repair_first: Dictionary = {}
var _torrent_repair_last: Dictionary = {}
var _torrent_repair_count := 0
var _torrent_repair_violation := false
var _heavy_breach := false
var _arrow_sequence := 0
var _race_home := false
var _patrol_relay_home := false
var _beacon_entry := false
var _beacon_mode := "beacon-entry"
var _beacon_sequence := 0
var _life_mode := ""
var _life_config: Dictionary = {}
var _habitat_loop := false
var _crew_recovery := false
var _crew_sequence := 0
var _habitat_restart := false
var _restart_sequence: int = 0
var _ember := false
var _ember_started := false
var _player: PlayerController
var _ship: HeroShip
var _opponent: RangeOpponent
var _courier_mode := false
var _courier_escape_mode := false
var _courier_escorted_mode := false
var _courier_arming_maximum := 0.0
var _courier_dispatch: Dictionary = {}
var _courier_distress: Dictionary = {}
var _courier_escort_dispatch: Dictionary = {}
var _courier_withdraw_phase_mode := false
var _courier_withdraw_distance_mode := false
var _courier_distance_pending: Dictionary = {}
var _courier_distance_violation := ""
var _courier_withdraw_authority: Node
var _courier_defender_kill: Dictionary = {}
var _courier_withdraw_maximum_radius := 0.0
var _courier_dispatched: Dictionary = {}
var _courier_dispatched_generation := -1
var _courier_terminal: Dictionary = {}
var _courier_standdown_violation := ""
var _courier: CourierRunnerOpponent
var _courier_director: EncounterScenarioDirector
var _courier_generation := -1
var _courier_seen_alive := false
var _courier_last_sequence := -1
var _courier_hit: Dictionary = {}
var _courier_kill: Dictionary = {}
var _spawn := Vector3.ZERO
var _parked := Transform3D.IDENTITY
var _tuning := {}
var _elapsed := 0.0
var _sandbox := false
var _full_sandbox := false
var _hulk_arrival := false
var _hulk_breaker := false
var _hulk_home := false
var _fleet_initial := {}
var _crash_surface := {}
var _fleet_details := {}


func on_startup_completed(main: Node) -> void:
	if _ember:
		if main is GameFlow and get_parent().call("get_main") == main:
			_game = main as GameFlow
			_ember_started = true
		return
	if _game != null or not main is GameFlow or get_parent().call("get_main") != main:
		return
	_game = main as GameFlow
	_guided = "--native-sortie-observer" in OS.get_cmdline_args()
	if _guided:
		process_mode = Node.PROCESS_MODE_ALWAYS
	_player = _game.get_node("Player") as PlayerController
	_spawn = _player.global_position
	_aurora_outbound = "--native-sortie-observer=aurora-outbound" in OS.get_cmdline_args()
	if _aurora_outbound:
		_ship = _game.get_node(^"HalyardCrewTransport") as HeroShip
		_parked = _ship.global_transform
		_tuning = _craft_tuning(_ship)
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_station_flash = "--native-sortie-observer=station-flash" in OS.get_cmdline_args()
	if _station_flash:
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_crew_recovery = "--native-sortie-observer=crew-recovery" in OS.get_cmdline_args()
	if _crew_recovery:
		_life_mode = "life-gantry"
		_life_config = LIFE_ROUTES[_life_mode]
		_ship = _game.get_node(^"JovianLightFreighter") as HeroShip
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_hauler_supply = "--native-sortie-observer=hauler-supply" in OS.get_cmdline_args()
	_cinder_supply = "--native-sortie-observer=cinder-supply" in OS.get_cmdline_args() or _hauler_supply
	if _cinder_supply:
		if _hauler_supply:
			for craft: HeroShip in _game.get_flyable_ships():
				if craft is CinderCargoHauler and craft.get_ship_id() == &"cinder_cargo_hauler":
					_ship = craft
		else:
			_ship = _game.get_node(^"JovianLightFreighter") as HeroShip
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_heavy_breach = "--native-sortie-observer=heavy-breach" in OS.get_cmdline_args()
	if _heavy_breach:
		_ship = _game.get_node(^"ArrowReconShip") as HeroShip
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_zenith_handback = "--native-sortie-observer=zenith-torrent-handback" in OS.get_cmdline_args()
	if _zenith_handback:
		_life_mode = "life-arm"
		_life_config = LIFE_ROUTES[_life_mode]
		_ship = _game.get_node(^"ZenithInterceptor") as HeroShip
		_handback_torrent = _game.get_node(^"TorrentInterceptor") as HeroShip
		_opponent = _game.get_node(^"RangeOpponent") as RangeOpponent
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		_connect_handoff([_ship, _handback_torrent])
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_zenith_reuse = "--native-sortie-observer=zenith-return-reuse" in OS.get_cmdline_args()
	if _zenith_reuse:
		_life_mode = "life-arm"
		_life_config = LIFE_ROUTES[_life_mode]
		_ship = _game.get_node(^"ZenithInterceptor") as HeroShip
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_arrow = "--native-sortie-observer=arrow-return-reuse" in OS.get_cmdline_args()
	if _arrow:
		_ship = _game.get_node(^"ArrowReconShip") as HeroShip
		_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		process_mode = Node.PROCESS_MODE_ALWAYS
		return
	_torrent_handoff = "--native-sortie-observer=torrent-arrow-handoff" in OS.get_cmdline_args()
	_torrent_damaged = "--native-sortie-observer=torrent-damaged-return" in OS.get_cmdline_args() or _torrent_handoff
	_torrent_reuse = "--native-sortie-observer=torrent-return-reuse" in OS.get_cmdline_args() or _torrent_damaged
	if _torrent_reuse:
		process_mode = Node.PROCESS_MODE_ALWAYS
	_race_home = "--native-sortie-observer=race-home" in OS.get_cmdline_args()
	_patrol_relay_home = "--native-sortie-observer=patrol-relay-home" in OS.get_cmdline_args()
	_beacon_mode = "beacon-home" if "--native-sortie-observer=beacon-home" in OS.get_cmdline_args() else ("beacon-settlement" if "--native-sortie-observer=beacon-settlement" in OS.get_cmdline_args() else "beacon-entry")
	_beacon_entry = "--native-sortie-observer=" + _beacon_mode in OS.get_cmdline_args()
	_beacon_entry = _beacon_entry or _race_home or _patrol_relay_home
	if _beacon_entry:
		process_mode = Node.PROCESS_MODE_ALWAYS
	_habitat_restart = "--native-sortie-observer=habitat-restart" in OS.get_cmdline_args()
	_habitat_loop = "--native-sortie-observer=habitat-loop" in OS.get_cmdline_args()
	if _habitat_restart:
		# Only this diagnostic node remains readable while the production tree pauses.
		process_mode = Node.PROCESS_MODE_ALWAYS
	if _habitat_loop or _habitat_restart:
		return
	for mode: String in LIFE_ROUTES:
		if "--native-sortie-observer=" + mode in OS.get_cmdline_args():
			_life_mode = mode
			_life_config = LIFE_ROUTES[mode]
	_ship = _game.get_node(_life_config.get("ship", ^"TorrentInterceptor")) as HeroShip
	if not _life_config.is_empty():
		if bool(_life_config.bounded):
			_parked = _ship.global_transform
		_tuning = _sortie_tuning()
		return
	_opponent = _game.get_node("RangeOpponent") as RangeOpponent
	if _torrent_handoff:
		_handoff_arrow = _game.get_node(^"ArrowReconShip") as HeroShip
		_connect_handoff([_ship, _handoff_arrow])
	if _torrent_damaged:
		_torrent_damage_authority = _game.combat_authority
		_torrent_damage_authority.connect(&"authoritative_shot_submitted", _capture_torrent_incoming)
		_ship.component_repair_progressed.connect(_capture_torrent_repair)
		_game.tree_exiting.connect(_disconnect_torrent_damage)
	_courier_escape_mode = "--native-sortie-observer=courier-escape" in OS.get_cmdline_args()
	_courier_escorted_mode = "--native-sortie-observer=courier-escorted-withdrawal" in OS.get_cmdline_args()
	_courier_withdraw_phase_mode = "--native-sortie-observer=courier-withdraw-phase" in OS.get_cmdline_args() or _courier_escorted_mode
	_courier_withdraw_distance_mode = "--native-sortie-observer=courier-withdraw-distance" in OS.get_cmdline_args()
	_courier_mode = "--native-sortie-observer=courier-intercept" in OS.get_cmdline_args() or _courier_escape_mode or _courier_withdraw_phase_mode or _courier_withdraw_distance_mode
	if _courier_mode:
		_courier = _game.get_node("CourierRunner") as CourierRunnerOpponent
		_courier_director = _game.get_node("EncounterScenarios") as EncounterScenarioDirector
		if _courier_withdraw_phase_mode or _courier_withdraw_distance_mode:
			_courier_withdraw_authority = _game.combat_authority
			_courier_withdraw_authority.connect(&"authoritative_shot_submitted", _capture_courier_defender_kill)
			_game.tree_exiting.connect(_disconnect_courier_withdraw)
	_spawn = _player.global_position
	_parked = _ship.global_transform
	_tuning = _sortie_tuning()
	_hulk_home = "--native-sortie-observer=hulk-home" in OS.get_cmdline_args()
	_hulk_breaker = "--native-sortie-observer=hulk-breaker" in OS.get_cmdline_args() or _hulk_home
	_hulk_arrival = "--native-sortie-observer=hulk-arrival" in OS.get_cmdline_args() or _hulk_breaker
	_full_sandbox = "--native-sortie-observer=sandbox" in OS.get_cmdline_args()
	_sandbox = "--native-sortie-observer=sandbox-walk" in OS.get_cmdline_args() or "--native-sortie-observer=sandbox" in OS.get_cmdline_args()
	if _sandbox:
		for craft: HeroShip in _game.get_flyable_ships():
			_fleet_initial[str(craft.get_ship_id())] = {
				"pose": craft.global_transform, "tuning": _craft_tuning(craft)}


## Observe the existing authority's completed resolver call. The defender's
## destroyed signal has already taken GameFlow to RETURN_TO_YARD, while the
## director has not yet processed that phase change. No gameplay writes occur.
func _capture_courier_defender_kill(request: ShotRequest, result: Dictionary) -> void:
	if not _courier_defender_kill.is_empty() or not is_instance_valid(_game) \
			or not _game.is_inside_tree() or get_parent().call("get_main") != _game \
			or not is_instance_valid(_courier_withdraw_authority) \
			or _game.combat_authority != _courier_withdraw_authority \
			or _game.get_active_ship() != _ship or request.source_entity != _ship \
			or result.get("request") != request \
			or result.get("source_entity") != _ship or result.get("target_entity") != _opponent \
			or not bool(result.get("accepted", false)) or not bool(result.get("resolved", false)) \
			or not bool(result.get("destroyed", false)):
		return
	var command := _ship.get_last_ship_command()
	_courier_defender_kill = _courier_shot_observation(result)
	_courier_defender_kill.merge({"frame": Engine.get_physics_frames(),
		"main_id": _game.get_instance_id(), "authority_id": _courier_withdraw_authority.get_instance_id(),
		"director_id": _courier_director.get_instance_id(), "actor_id": _courier.get_instance_id(),
		"generation": _courier_director.get_scenario_generation(),
		"last_sequence": int(result.get("last_sequence", -1)),
		"remaining_health": float(result.get("remaining_health", -1.0)),
		"command_fire": command.fire if command != null else false,
		"phase": GameFlow.Phase.keys()[_game.phase],
		"state": str(_courier_director.get_state()), "outcome": str(_courier_director.get_outcome()),
		"courier_active": _courier.is_active(), "courier_health": _courier.get_health(),
		"courier_maximum_health": _courier.maximum_health,
		"escape_progress": _courier_director.get_escape_progress(),
		"scenario_origin": _v(_courier_director.get("_scenario_origin")),
		"ship_position": _v(_ship.global_position)})


func _disconnect_courier_withdraw() -> void:
	if is_instance_valid(_courier_withdraw_authority) \
			and _courier_withdraw_authority.is_connected(&"authoritative_shot_submitted", _capture_courier_defender_kill):
		_courier_withdraw_authority.disconnect(&"authoritative_shot_submitted", _capture_courier_defender_kill)
	if is_instance_valid(_game) and _game.tree_exiting.is_connected(_disconnect_courier_withdraw):
		_game.tree_exiting.disconnect(_disconnect_courier_withdraw)
	_courier_withdraw_authority = null


func _exit_tree() -> void:
	_disconnect_courier_withdraw()
	_disconnect_torrent_damage()
	_disconnect_handoff()


## Retain only scalar production receipts, before the output cadence gate.
## A generation reset cannot re-admit the previous generation's last shot.
func _capture_courier_receipt() -> void:
	if not is_instance_valid(_courier_director) or not is_instance_valid(_courier):
		return
	var generation := _courier_director.get_scenario_generation()
	if generation != _courier_generation:
		_courier_generation = generation
		_courier_seen_alive = false
		_courier_hit = {}
		_courier_kill = {}
	if _courier_director.get_active_scenario() != EncounterScenarioDirector.SCENARIO_COURIER_INTERCEPT:
		return
	_courier_seen_alive = _courier_seen_alive or (_courier.is_active() and _courier.get_health() > 0.0)
	var shot := _game.get_last_player_shot_result()
	var sequence := int(shot.get("last_sequence", -1))
	if not bool(shot.get("accepted", false)) or not bool(shot.get("resolved", false)) \
			or shot.get("source_entity") != _ship or shot.get("target_entity") != _courier \
			or float(shot.get("applied_damage", 0.0)) <= 0.0 or sequence < 0 \
			or sequence <= _courier_last_sequence:
		return
	_courier_last_sequence = sequence
	var receipt := {
		"source_entity_id": _ship.get_instance_id(), "target_id": _courier.get_instance_id(),
		"sequence": sequence, "applied_damage": float(shot.get("applied_damage", 0.0)),
		"remaining_health": float(shot.get("remaining_health", -1.0)),
		"destroyed": bool(shot.get("destroyed", false)), "accepted": true, "resolved": true,
		"scenario_generation": generation, "frame": Engine.get_physics_frames(),
		"escape_progress": _courier_director.get_escape_progress(),
	}
	_courier_hit = receipt
	if bool(receipt.destroyed) and float(receipt.remaining_health) <= 0.0:
		_courier_kill = receipt.duplicate(true)


func _courier_observation() -> Dictionary:
	if not is_instance_valid(_courier_director) or not is_instance_valid(_courier):
		return {}
	var weapon_status := _ship.get_weapon_fire_status()
	var result := {
		"weapon_ready": bool(weapon_status.get("ready", false)),
		"director_id": _courier_director.get_instance_id(),
		"scenario": str(_courier_director.get_active_scenario()),
		"generation": _courier_director.get_scenario_generation(),
		"state": str(_courier_director.get_state()), "outcome": str(_courier_director.get_outcome()),
		"elapsed_seconds": _courier_director.get_elapsed(),
		"escape_progress": _courier_director.get_escape_progress(),
		"escape_distance": _courier_director.escape_distance,
		"dispatch_delay": _courier_director.start_delay,
		"distress_threshold": _courier_director.distress_hull_ratio,
		"escort_delay": _courier_director.escort_response_delay,
		"disengage_distance": _courier_director.disengage_radius,
		"disengage_seconds": _courier_director.disengage_grace,
		"backstop_seconds": _courier_director.scenario_time_limit,
		"actor_id": _courier.get_instance_id(), "active": _courier.is_active(),
		"position": _v(_courier.global_position), "velocity": _v(_courier.velocity),
		"health": _courier.get_health(), "maximum_health": _courier.maximum_health,
		"seen_alive": _courier_seen_alive,
		"hit": _courier_hit.duplicate(true), "kill": _courier_kill.duplicate(true),
	}
	if _courier_escape_mode or _courier_withdraw_phase_mode or _courier_withdraw_distance_mode:
		var roster_ids: Array = []
		for member: Node3D in _courier_director.get_roster():
			roster_ids.append(member.get_instance_id())
		result.merge({"escape_origin": _v(_courier.get_escape_origin()),
			"scenario_origin": _v(_courier_director.get("_scenario_origin")),
			"weapon_status": weapon_status.duplicate(true),
			"prep_shot": _courier_prep_shot_observation(),
			"actors": _courier_dispatched_observation(), "roster_ids": roster_ids,
			"terminal": _courier_terminal.duplicate(true),
			"standdown_violation": _courier_standdown_violation})
	if _courier_withdraw_phase_mode or _courier_withdraw_distance_mode:
		result.merge({"main_id": _game.get_instance_id(),
			"authority_id": _courier_withdraw_authority.get_instance_id() if is_instance_valid(_courier_withdraw_authority) else 0,
			"defender_kill": _courier_defender_kill.duplicate(true),
			"maximum_withdraw_radius": _courier_withdraw_maximum_radius})
	if _courier_escorted_mode:
		result.merge({"completed_runs": _courier_director.get_completed_run_count(),
			"outcome_counts": _courier_director.get_outcome_counts(),
			"dispatch": _courier_dispatch.duplicate(true),
			"distress": _courier_distress.duplicate(true),
			"escort_dispatch": _courier_escort_dispatch.duplicate(true),
			"distress_broadcast": _courier_director.is_distress_broadcast(),
			"escort_launched": _courier_director.is_escort_launched()})
		result.merge(_courier_coordinator_observation())
	if _courier_withdraw_distance_mode:
		result.merge({"escape_heading": _v(_courier.get_escape_heading()),
			"disengaged_elapsed": float(_courier_director.get("_disengaged_elapsed")),
			"distance_pending": _courier_distance_pending.duplicate(true),
			"distance_violation": _courier_distance_violation})
	return result


## Detached facts from the retained authoritative result, including misses.
## Reading this does not submit a shot or advance the resolver sequence.
func _courier_prep_shot_observation() -> Dictionary:
	return _courier_shot_observation(_game.get_last_player_shot_result())


## Mode-fenced passive observers retain bounded scalar copies. No authority is
## invoked here: damage, repair, targeting and presentation remain production-owned.
func _torrent_damage_snapshot() -> Dictionary:
	var model := _ship.get_component_damage()
	var report := _ship.get_component_damage_report()
	var rows: Array[Dictionary] = []
	for row: Dictionary in report.get("components", []):
		rows.append({"id": str(row.get("id", &"")), "integrity": float(row.get("integrity", -1.0)),
			"state_id": str(row.get("state_id", &""))})
	var adapter := _ship.get_node_or_null(^"AuthoritativeDamageable") as LifecycleDamageableAdapter
	var presentation := _ship.get("_damage_presentation") as HeroDamagePresentation
	var effects := presentation.get_component_recovery_report(model.get_ledger_generation()) if is_instance_valid(presentation) and is_instance_valid(model) else {}
	var modifiers := _ship.get_operational_modifiers()
	var channels: Dictionary = {}
	for channel: String in ["mobility", "fire", "targeting"]:
		channels[channel + "_multiplier"] = float(modifiers.get(channel + "_multiplier", -1.0))
		channels[channel + "_disabled"] = bool(modifiers.get(channel + "_disabled", true))
	return {"model_id": model.get_instance_id() if is_instance_valid(model) else 0,
		"generation": int(report.get("ledger_generation", 0)), "revision": int(report.get("revision", 0)),
		"authority_id": _torrent_damage_authority.get_instance_id() if is_instance_valid(_torrent_damage_authority) else 0,
		"damageable_id": adapter.get_instance_id() if is_instance_valid(adapter) else 0,
		"hull": float(_ship.get("_hull")), "maximum_hull": _ship.maximum_hull,
		"landed": bool(_ship.get("_landed")), "landing_active": _ship.is_landing_active(),
		"repair_rate": float(report.get("repair_rate_per_second", -1.0)), "components": rows, "modifiers": channels,
		"effects": {"localized": int(effects.get("localized_component_effects", -1)),
			"repair_cues": int(effects.get("component_repair_cues", -1)), "pending": int(effects.get("pending_presentations", -1)),
			"impacts": int(effects.get("impact_effects", -1))},
		"opponent_tuning": {"maximum_health": _opponent.maximum_health, "cruise_speed": _opponent.cruise_speed,
			"chase_speed": _opponent.chase_speed, "acceleration": _opponent.acceleration,
			"turn_speed_degrees": _opponent.turn_speed_degrees, "preferred_range": _opponent.preferred_range,
			"retreat_range": _opponent.retreat_range, "engagement_range": _opponent.engagement_range,
			"telegraph_time": _opponent.telegraph_time, "weapon_cooldown": _opponent.weapon_cooldown,
			"projectile_speed": _opponent.projectile_speed}}


func _capture_torrent_incoming(request: ShotRequest, result: Dictionary) -> void:
	if not _torrent_damaged or not is_instance_valid(_game) or not _game.is_inside_tree() \
			or get_parent().call("get_main") != _game or _game.combat_authority != _torrent_damage_authority \
			or not bool(result.get("damaged", false)) or result.get("target_entity") != _ship:
		return
	_torrent_incoming_count += 1
	var adapter := result.get("damageable") as LifecycleDamageableAdapter
	var context := adapter.get_last_hit_context() if is_instance_valid(adapter) else {}
	var source_context := context.get("source", {}) as Dictionary
	var context_source := source_context.get("source_entity") as Node
	var point: Vector3 = result.get("position", Vector3.INF)
	var context_point: Vector3 = context.get("position", Vector3.INF)
	var command := _ship.get_last_ship_command()
	var event := _courier_shot_observation(result)
	event.merge({"frame": Engine.get_physics_frames(), "request_matches": result.get("request") == request,
		"phase": GameFlow.Phase.keys()[_game.phase], "remaining_health": float(result.get("remaining_health", -1.0)),
		"opponent_active": _opponent.is_active(), "opponent_health": _opponent.get_health(),
		"contact_finite": point.is_finite(), "position": _v(point) if point.is_finite() else [],
		"native_fire": Input.is_action_pressed("fire"), "command_fire": command.fire if command != null else false,
		"snapshot": _torrent_damage_snapshot(),
		"context": {"source_id": int(source_context.get("source_id", 0)),
			"source_entity_id": context_source.get_instance_id() if is_instance_valid(context_source) else 0,
			"weapon_id": str(source_context.get("weapon_id", &"")), "sequence": int(source_context.get("sequence", -1)),
			"target_id": adapter.get_target_entity().get_instance_id() if is_instance_valid(adapter) and is_instance_valid(adapter.get_target_entity()) else 0,
			"contact_finite": context_point.is_finite(), "position": _v(context_point) if context_point.is_finite() else []}})
	event.request["damage"] = request.damage
	var expected_adapter := _ship.get_node_or_null(^"AuthoritativeDamageable") as LifecycleDamageableAdapter
	var genuine: bool = request.source_entity == _opponent and request.source_id == 2101 \
		and request.weapon_id == &"defence_pulse_cannon" and request.damage == 11.0 \
		and result.get("request") == request and result.get("source_entity") == _opponent \
		and int(result.get("source_id", 0)) == 2101 and adapter == expected_adapter \
		and is_instance_valid(adapter) and adapter.get_target_entity() == _ship \
		and bool(result.get("accepted", false)) and bool(result.get("resolved", false)) \
		and bool(result.get("hit", false)) and float(result.get("applied_damage", 0.0)) == 11.0 \
		and point.is_finite() and context_point.is_finite() and point == context_point \
		and context_source == _opponent and int(source_context.get("source_id", 0)) == 2101 \
		and source_context.get("weapon_id") == &"defence_pulse_cannon" \
		and int(source_context.get("sequence", -1)) == request.sequence \
		and _game.phase == GameFlow.Phase.INTERCEPTOR_ENGAGEMENT and _opponent.is_active()
	_torrent_incoming_violation = _torrent_incoming_violation or not genuine
	_torrent_incoming_damage += float(result.get("applied_damage", 0.0))
	event["cumulative_damage"] = _torrent_incoming_damage
	if _torrent_incoming.is_empty():
		_torrent_incoming = event.duplicate(true)
	_torrent_incoming_last = event


func _capture_torrent_repair(progress: Dictionary) -> void:
	if not _torrent_damaged or not is_instance_valid(_game) or not _game.is_inside_tree():
		return
	var berth := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
	var contract := _ship.get("_landing_contract") as Dictionary
	var token := StringName(berth.get("_reservation_token"))
	var strict: bool = bool(_ship.get("_landed")) and not _ship.is_destroyed() and not _ship.is_landing_active() \
		and bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) \
		and contract.get("berth_id", &"") == _ship.get_home_berth_id() and _ship.global_transform.is_equal_approx(_parked) \
		and berth.get_occupant() == _ship and berth.get_reservation_owner() == _ship \
		and token != &"" and token == StringName(_ship.get("_landing_reservation_token")) \
		and StringName(berth.get("_reserved_ship_id")) == _ship.get_ship_id() \
		and StringName(_ship.get("_landing_reserved_ship_id")) == _ship.get_ship_id()
	_torrent_repair_count += 1
	_torrent_repair_violation = _torrent_repair_violation or not strict or progress.get("presentation_origin") != &"passive_berth"
	# This signal precedes HeroShip's presentation synchronization. Completion
	# and zero-effect assertions use subsequent full physics observations.
	var event := {"frame": Engine.get_physics_frames(), "origin": str(progress.get("presentation_origin", &"")),
		"generation": int(progress.get("generation", 0)), "revision": int(progress.get("revision", 0)),
		"strict_home": strict, "lease_token": str(token), "snapshot": _torrent_damage_snapshot()}
	if _torrent_repair_first.is_empty():
		_torrent_repair_first = event.duplicate(true)
	_torrent_repair_last = event


func _disconnect_torrent_damage() -> void:
	if is_instance_valid(_torrent_damage_authority) and _torrent_damage_authority.is_connected(&"authoritative_shot_submitted", _capture_torrent_incoming):
		_torrent_damage_authority.disconnect(&"authoritative_shot_submitted", _capture_torrent_incoming)
	if is_instance_valid(_ship) and _ship.component_repair_progressed.is_connected(_capture_torrent_repair):
		_ship.component_repair_progressed.disconnect(_capture_torrent_repair)
	if is_instance_valid(_game) and _game.tree_exiting.is_connected(_disconnect_torrent_damage):
		_game.tree_exiting.disconnect(_disconnect_torrent_damage)
	_torrent_damage_authority = null


func _courier_shot_observation(shot: Dictionary) -> Dictionary:
	var request := shot.get("request") as ShotRequest
	var source := shot.get("source_entity") as Node
	var target := shot.get("target_entity") as Node
	var damageable := shot.get("damageable") as Node
	var collider := shot.get("collider") as Node
	var result := {"present": request != null,
		"accepted": bool(shot.get("accepted", false)), "resolved": bool(shot.get("resolved", false)),
		"hit": bool(shot.get("hit", false)), "damaged": bool(shot.get("damaged", false)),
		"destroyed": bool(shot.get("destroyed", false)), "status": str(shot.get("status", &"")),
		"source_id": int(shot.get("source_id", 0)),
		"source_entity_id": source.get_instance_id() if is_instance_valid(source) else 0,
		"target_entity_id": target.get_instance_id() if is_instance_valid(target) else 0,
		"damageable_id": damageable.get_instance_id() if is_instance_valid(damageable) else 0,
		"collider_id": collider.get_instance_id() if is_instance_valid(collider) else 0,
		"collider_path": str(collider.get_path()) if is_instance_valid(collider) and collider.is_inside_tree() else "",
		"applied_damage": float(shot.get("applied_damage", 0.0)), "request": {}}
	if request != null:
		result.request = {"source_id": request.source_id,
			"source_entity_id": request.source_entity.get_instance_id() if is_instance_valid(request.source_entity) else 0,
			"weapon_id": str(request.weapon_id), "sequence": request.sequence,
			"origin": _v(request.origin), "direction": _v(request.direction), "range": request.range}
	return result


## Retain the actual dispatched objects before production clears its roster.
## Read every physics frame, including between printed observations, so a brief
## post-terminal reactivation or shot cannot disappear in a sampling gap.
func _capture_courier_escape() -> void:
	var generation := _courier_director.get_scenario_generation()
	if generation != _courier_dispatched_generation:
		_courier_dispatched_generation = generation
		_courier_dispatched.clear()
		_courier_terminal.clear()
		_courier_distance_pending.clear()
		_courier_distance_violation = ""
		_courier_standdown_violation = ""
		_courier_withdraw_maximum_radius = 0.0
		_courier_dispatch.clear()
		_courier_distress.clear()
		_courier_escort_dispatch.clear()
	if _courier_withdraw_phase_mode and generation > 0:
		_courier_withdraw_maximum_radius = maxf(_courier_withdraw_maximum_radius,
			_ship.global_position.distance_to(_courier_director.get("_scenario_origin") as Vector3))
	for member: Node3D in _courier_director.get_roster():
		_courier_dispatched[member.get_instance_id()] = member
	var actors := _courier_dispatched_observation()
	if _courier_escorted_mode:
		_capture_courier_escort_chronology(actors)
	if _courier_withdraw_distance_mode and _courier_director.get_state() == EncounterScenarioDirector.STATE_RUNNING:
		var roster_ids: Array = []
		for member: Node3D in _courier_director.get_roster():
			roster_ids.append(member.get_instance_id())
		_courier_distance_pending = {"frame": Engine.get_physics_frames(),
			"phase": GameFlow.Phase.keys()[_game.phase],
			"state": str(_courier_director.get_state()), "outcome": str(_courier_director.get_outcome()),
			"ship_position": _v(_ship.global_position),
			"scenario_origin": _v(_courier_director.get("_scenario_origin")),
			"disengaged_elapsed": float(_courier_director.get("_disengaged_elapsed")),
			"courier_active": _courier.is_active(), "courier_health": _courier.get_health(),
			"defender_active": _opponent.is_active(), "defender_health": _opponent.get_health(),
			"escape_progress": _courier_director.get_escape_progress(),
			"roster_ids": roster_ids, "actors": actors.duplicate(true)}
		if float(_courier_distance_pending.disengaged_elapsed) > 0.0:
			if _game.phase != GameFlow.Phase.INTERCEPTOR_ENGAGEMENT or not _opponent.is_active() \
					or not is_equal_approx(_opponent.get_health(), 17.0) \
					or _ship.global_position.distance_to(_courier_director.get("_scenario_origin") as Vector3) <= _courier_director.disengage_radius:
				_courier_distance_violation = "grace observed without authorized live defender and origin clearance"
			for actor: Dictionary in actors:
				if actor.id in roster_ids and (not bool(actor.present) or (bool(actor.active) \
						and _ship.global_position.distance_to(Vector3(actor.position[0], actor.position[1], actor.position[2])) <= _courier_director.disengage_radius)):
					_courier_distance_violation = "grace observed without clearance from every active roster craft"
	if _courier_director.get_state() == EncounterScenarioDirector.STATE_CONCLUDED and _courier_terminal.is_empty():
		_courier_terminal = {"frame": Engine.get_physics_frames(),
			"actor_id": _courier.get_instance_id(), "generation": generation,
			"director_id": _courier_director.get_instance_id(),
			"position": _v(_courier.global_position), "escape_origin": _v(_courier.get_escape_origin()),
			"health": _courier.get_health(), "escape_progress": _courier_director.get_escape_progress(),
			"actors": actors.duplicate(true)}
		if _courier_withdraw_phase_mode or _courier_withdraw_distance_mode:
			_courier_terminal.merge({"phase": GameFlow.Phase.keys()[_game.phase],
				"outcome": str(_courier_director.get_outcome()),
				"scenario_origin": _v(_courier_director.get("_scenario_origin")),
				"ship_position": _v(_ship.global_position)})
		if _courier_escorted_mode:
			_courier_terminal.merge(_courier_coordinator_observation())
		if _courier_withdraw_distance_mode:
			_courier_terminal.merge({"disengaged_elapsed": float(_courier_director.get("_disengaged_elapsed")),
				"pending": _courier_distance_pending.duplicate(true),
				"defender_active": _opponent.is_active(), "defender_health": _opponent.get_health()})
	if _courier_terminal.is_empty():
		return
	if _courier_escorted_mode:
		var coordinator := _courier_coordinator_observation()
		if int(coordinator.coordinator_member_count) != 0 or int(coordinator.coordinator_target_id) != 0:
			_courier_standdown_violation = "wing coordinator retained members or target after terminal"
	for actor: Dictionary in actors:
		if _courier_escorted_mode and bool(actor.registered):
			_courier_standdown_violation = "dispatched actor registered after terminal"
		if not bool(actor.present) or bool(actor.active) or bool(actor.fire_authorized) or int(actor.pending_receipts) != 0:
			_courier_standdown_violation = "dispatched actor absent, active, authorized or retaining shots after terminal"
		for baseline: Dictionary in _courier_terminal.actors:
			if actor.id == baseline.id and actor.shots_fired != baseline.shots_fired:
				_courier_standdown_violation = "dispatched actor fired after terminal"


func _courier_dispatched_observation() -> Array:
	var actors: Array = []
	for id: int in _courier_dispatched:
		var member := _courier_dispatched[id] as Node3D
		var present := is_instance_valid(member) and member.is_inside_tree() and not member.is_queued_for_deletion()
		actors.append({"id": id, "present": present,
			"position": _v(member.global_position) if present else [],
			"active": bool(member.call(&"is_active")) if present else false,
			"health": float(member.call(&"get_health")) if present else -1.0,
			"fire_authorized": _courier_director.is_fire_authorized(member) if present else false,
			"shots_fired": int(member.call(&"get_shots_fired")) if present else -1,
			"pending_receipts": int(member.call(&"get_pending_shot_receipt_count")) if present else -1})
	if _courier_escorted_mode:
		for actor: Dictionary in actors:
			var member := _courier_dispatched[int(actor.id)] as Node3D
			actor.merge({"name": str(member.name) if bool(actor.present) else "",
				"generation": _courier_dispatched_generation,
				"registered": bool(member.call(&"is_combat_source_registered")) if bool(actor.present) else false})
	return actors


func _courier_coordinator_observation() -> Dictionary:
	var coordinator := _courier_director.get_node(_courier_director.wing_coordinator_path) as WingCoordinator
	var target := coordinator.get_target()
	return {"coordinator_member_count": coordinator.get_member_count(),
		"coordinator_target_id": target.get_instance_id() if is_instance_valid(target) else 0}


## Read the original production clocks and admitted objects; never advance them.
func _capture_courier_escort_chronology(actors: Array) -> void:
	var generation := _courier_director.get_scenario_generation()
	if generation == 0:
		_courier_arming_maximum = maxf(_courier_arming_maximum, float(_courier_director.get("_arming_elapsed")))
		return
	if _courier_dispatch.is_empty() and _courier.is_active():
		_courier_dispatch = {"frame": Engine.get_physics_frames(), "generation": generation,
			"arming_maximum_seconds": _courier_arming_maximum}
	if _courier_distress.is_empty() and _courier_director.is_distress_broadcast():
		_courier_distress = {"frame": Engine.get_physics_frames(), "generation": generation,
			"elapsed_seconds": _courier_director.get_elapsed(), "health": _courier.get_health(),
			"defender_active": _opponent.is_active(), "defender_health": _opponent.get_health()}
	if _courier_escort_dispatch.is_empty() and _courier_director.is_escort_launched():
		var escorts: Array = []
		var roster_ids: Array = []
		for member: Node3D in _courier_director.get_roster():
			roster_ids.append(member.get_instance_id())
		for actor: Dictionary in actors:
			if actor.name in ["WingSkirmisherLead", "WingSkirmisherWing"] and actor.id in roster_ids:
				escorts.append(actor.duplicate(true))
		_courier_escort_dispatch = {"frame": Engine.get_physics_frames(), "generation": generation,
			"elapsed_seconds": _courier_director.get_elapsed(),
			"escort_elapsed_seconds": float(_courier_director.get("_escort_elapsed")),
			"actors": escorts, "roster_ids": roster_ids,
			"defender_active": _opponent.is_active(), "defender_health": _opponent.get_health()}


func _v(value: Vector3) -> Array:
	return [value.x, value.y, value.z]


## All poses below are live common-world coordinates from this one sample.
## Never use the legacy Torrent reference, retained startup poses, or a Host's
## retained actor pose as a substitute for the actual active craft.
func _ember_observation() -> Dictionary:
	var result := {"mode": "ember", "frame": Engine.get_physics_frames(),
		"main_current": false, "world_available": false, "actors_available": false, "menu_ready": false,
		"coordinate_space": "common_world", "main_id": 0,
		"world_origin_transaction_count": -1, "player": {}, "ship": {},
		"ember": {"loaded": false, "loaded_instance_id": 0, "host": {}, "abandon": {}},
		"home": {}, "return": {}}
	var owner := get_parent()
	if not is_instance_valid(_game) or not _game.is_inside_tree() \
			or _game.is_queued_for_deletion() or not is_instance_valid(owner) \
			or not owner.has_method("get_main") or owner.call("get_main") != _game:
		return result
	result.main_current = true
	result.main_id = _game.get_instance_id()
	result.menu_ready = StartupLoader.is_title_menu_ready(_game) and owner.has_method("get_loading_screen") \
		and not is_instance_valid(owner.call("get_loading_screen"))
	result["phase"] = GameFlow.Phase.keys()[_game.phase]
	if not _ember_node_current(_game.world):
		return result
	result.world_available = true
	var origin := _game.common_world_origin_rebase_owner
	if _ember_node_current(origin):
		result.world_origin_transaction_count = int(origin.get_snapshot().get("transaction_count", 0))
	var bootstrap := _game.ember_streaming_bootstrap
	var loaded: Node3D
	if _ember_node_current(bootstrap) and bool(bootstrap.get("_configured")):
		# The bootstrap's loaded-instance and generation getters reconcile the
		# coordinator. Inspect its existing records without advancing streaming.
		var coordinator := bootstrap.get("_coordinator") as WorldStreamingCoordinator
		if _ember_node_current(coordinator):
			var records := coordinator.get("_loaded") as Dictionary
			var generations := coordinator.get("_generation_by_id") as Dictionary
			var record := records.get(EmberMoonStreamingBootstrap.LOCATION_ID, {}) as Dictionary
			var generation := int(generations.get(EmberMoonStreamingBootstrap.LOCATION_ID, -1))
			result.ember["location_generation"] = generation
			var candidate: Variant = record.get("instance")
			if is_instance_valid(candidate) and candidate is Node3D \
					and candidate.get_parent() == coordinator and int(record.get("generation", -1)) == generation:
				loaded = candidate as Node3D
		var frame := bootstrap.get_coordinate_frame_for_session()
		result.ember["coordinate_frame_generation"] = frame.get_generation() if frame != null else -1
	if _ember_node_current(loaded):
		result.ember.loaded = true
		result.ember.loaded_instance_id = loaded.get_instance_id()
	var host := _game.ember_surface_loop_host
	if _ember_node_current(host):
		# This lightweight production snapshot avoids the full Host audit's
		# bootstrap, telemetry and physics calculations on every observer tick.
		var status := host.get_return_status_snapshot()
		result.ember.host = {"instance_id": host.get_instance_id(),
			"attached": status.get("attached", false), "phase_id": str(status.get("phase_id", &"")),
			"generation": status.get("generation", -1),
			"attachment_generation": status.get("attachment_generation", -1),
			"terminal_reason": str(status.get("terminal_reason", &"")),
			"identities": (status.get("identities", {}) as Dictionary).duplicate(true)}
		result.ember.abandon = host.get_abandon_snapshot()
	result["return"] = {
		"approach_active": bool(_game.get("_mudds_return_approach_active")),
		"approach_result": (_game.get("_last_mudds_return_approach_result") as Dictionary).duplicate(true),
		"physical_arrival_required": bool(_game.get("_planetary_return_physical_arrival_required")),
		"physical_arrival_armed": bool(_game.get("_planetary_return_physical_arrival_armed")),
		"physical_arrival_result": (_game.get("_last_planetary_return_physical_arrival_result") as Dictionary).duplicate(true),
		"receipt_consumed": bool(_game.get("_planetary_return_receipt_consumed")),
	}
	var craft := _game.get_active_ship()
	var pilot := _game.player as PlayerController
	if not _ember_node_current(craft) or not _ember_node_current(pilot):
		return result
	result.actors_available = true
	# Exactly one telemetry sample for the current craft. Read the retained
	# landing acceptance directly: the full contract getter cleans stale leases.
	var telemetry := craft.get_telemetry()
	var contract := craft.get("_landing_contract") as Dictionary
	# These existing fields avoid getters that lazily build seats/input owners.
	var source := craft.get("_default_local_command_source") as LocalShipInputSource
	var boarding := craft.get_node_or_null(^"ShipBoardingArea") as ShipBoardingArea
	var seat := craft.get("_pilot_seat_anchor") as Node3D
	var support: Dictionary = {}
	if not pilot.is_seated():
		var ray := PhysicsRayQueryParameters3D.create(pilot.global_position + Vector3.UP * 0.2,
			pilot.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [pilot.get_rid(), craft.get_rid()])
		support = pilot.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported_home := _ember_node_current(collider) and _game.world.is_ancestor_of(collider)
	var supported_ember := _ember_node_current(collider) and _ember_node_current(loaded) and loaded.is_ancestor_of(collider)
	result.player = {"instance_id": pilot.get_instance_id(), "path": str(pilot.get_path()),
		"position": _v(pilot.global_position), "right": _v(pilot.global_basis.x),
		"up": _v(pilot.global_basis.y), "back": _v(pilot.global_basis.z), "velocity": _v(pilot.velocity),
		"seated": pilot.is_seated(), "seated_at_active_craft": is_instance_valid(seat) and pilot.is_seated_at(seat),
		"seat_instance_id": seat.get_instance_id() if is_instance_valid(seat) else 0,
		"boarding_reserved": is_instance_valid(boarding) and bool(boarding.get("_has_reservation"))
			and boarding.get("_reservation_token") == pilot,
		"control_enabled": pilot.is_control_enabled(), "grounded": pilot.is_on_floor(),
		"support_collider_id": collider.get_instance_id() if is_instance_valid(collider) else 0,
		"support_collider": str(collider.get_path()) if _ember_node_current(collider) else "",
		"supported_home": supported_home, "supported_ember": supported_ember}
	result.ship = {"instance_id": craft.get_instance_id(), "definition_id": str(craft.get_ship_id()),
		"path": str(craft.get_path()), "position": _v(craft.global_position),
		"right": _v(craft.global_basis.x), "up": _v(craft.global_basis.y), "back": _v(craft.global_basis.z),
		"velocity": _v(craft.velocity), "piloted": craft.is_piloted(), "destroyed": craft.is_destroyed(),
		"landed": bool(telemetry.get("landed", false)), "engine": str(telemetry.get("engine_state", &"")),
		"landing_active": craft.is_landing_active(), "boarding": _v(craft.get_boarding_position()),
		"exit": _v(craft.get_exit_transform().origin), "candidate": _game.boarding_candidate == craft,
		"default_sampler": is_instance_valid(source) and craft.get("_command_source") == source and source.get_input_provider() == null}
	var home: ShipBerth
	if _game.world.has_method("get_berth_node") and _game.world.has_method("get_landing_assist_report"):
		home = _game.world.call("get_berth_node", craft.get_home_berth_id()) as ShipBerth
	if _ember_node_current(home):
		var capture := _game.world.call("get_landing_assist_report", craft, craft.get_home_berth_id()) as Dictionary
		var occupant := home.get_occupant()
		var reservation_owner := home.get_reservation_owner()
		# The public token/ship-id getters reconcile stale claims. Observing a
		# stale lease must leave its owner, token and weak references untouched.
		var token := StringName(home.get("_reservation_token"))
		var reserved_ship_id := StringName(home.get("_reserved_ship_id"))
		var token_bound := reservation_owner == craft and (occupant == null or occupant == craft) and not token.is_empty() \
			and token == StringName(craft.get("_landing_reservation_token")) \
			and reserved_ship_id == StringName(craft.get("_landing_reserved_ship_id"))
		result.home = {"berth_id": str(home.get_berth_id()), "berth_instance_id": home.get_instance_id(),
			"dock": _v(home.get_dock_transform().origin), "dock_forward": _v(-home.get_dock_transform().basis.z),
			"capture_position": _v(home.get_assist_capture_transform().origin),
			"selected_berth_id": str(capture.get("selected_berth_id", &"")),
			"capture": bool(capture.get("assist_capture_accepted", false)),
			"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false))
				and token_bound and StringName(craft.get("_landing_berth_id")) == home.get_berth_id()
				and int(craft.get("_landing_berth_instance_id")) == home.get_instance_id(),
			"landing_abort_reason": str(craft.get("_landing_last_abort_reason")),
			"lease": occupant == craft and reservation_owner == craft and not token.is_empty() and reserved_ship_id == craft.get_ship_id(),
			"lease_free": occupant == null and reservation_owner == null and token.is_empty() and reserved_ship_id == &"",
			"occupant_id": occupant.get_instance_id() if is_instance_valid(occupant) else 0,
			"reservation_owner_id": reservation_owner.get_instance_id() if is_instance_valid(reservation_owner) else 0,
			"reservation_token": str(token),
			"reserved_ship_id": str(reserved_ship_id),
			"parked_exact": craft.global_transform.is_equal_approx(home.get_dock_transform()),
			"grounded": pilot.is_on_floor(), "supported": supported_home}
	return result


func _ember_node_current(node: Node) -> bool:
	return is_instance_valid(node) and node.is_inside_tree() and not node.is_queued_for_deletion() \
		and _game.is_ancestor_of(node)


func _sortie_tuning() -> Dictionary:
	return _craft_tuning(_ship)


func _craft_tuning(craft: HeroShip) -> Dictionary:
	return {"canopy": _game.canopy_motion_time, "boarding": _game.boarding_motion_time,
		"exit": _game.disembarking_motion_time, "cooldown": craft.weapon_cooldown,
		"maximum_speed": craft.maximum_speed, "thrust": craft.thrust_acceleration,
		"brake": craft.brake_acceleration, "drag": craft.passive_drag,
		"response": craft.throttle_response, "yaw": craft.yaw_speed_degrees,
		"assist": craft.flight_assist_strength, "mouse": craft.mouse_sensitivity,
		"boost_speed": craft.boost_speed, "boost_multiplier": craft.boost_multiplier,
		"maximum_hull": craft.maximum_hull, "impact_threshold": craft.impact_damage_threshold,
		"impact_scale": craft.impact_damage_scale, "impact_cooldown": craft.impact_damage_cooldown}


func _physics_process(delta: float) -> void:
	if _aurora_outbound and _game != null:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_aurora_outbound_observation(), "", true, true))
		return
	if _station_flash and _game != null:
		_station_flash_sequence += 1
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_station_flash_observation(), "", true, true))
		return
	if _crew_recovery and _game != null:
		_crew_sequence += 1
		var crew_sample: Dictionary = _habitat_restart_pause_observation() if get_tree().paused else _crew_recovery_observation()
		crew_sample.merge({"mode": "crew-recovery", "sequence": _crew_sequence, "pid": OS.get_process_id()}, true)
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(crew_sample, "", true, true))
		return
	if _heavy_breach and _game != null:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_heavy_breach_observation(), "", true, true))
		return
	if _ember:
		if not _ember_started:
			return
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_ember_observation()))
		return
	if _game == null:
		return
	if _guided and get_tree().paused:
		# Keep the last gameplay frame explicitly stale. Only UI/identity/retained
		# home facts refresh while production Player and ship physics are paused.
		var paused_guided := _guided_last_gameplay.duplicate(true)
		_guided_sequence += 1
		paused_guided.merge(_guided_exit_observation(), true)
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(paused_guided))
		return
	if _cinder_supply:
		_supply_sequence += 1
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_cinder_supply_observation(), "", true, true))
		return
	if _zenith_handback:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_zenith_handback_observation()))
		return
	if _zenith_reuse:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_zenith_observation()))
		return
	if _arrow:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_arrow_observation()))
		return
	if _beacon_entry:
		_beacon_sequence += 1
		if get_tree().paused:
			var paused_sample := _race_observation() if _race_home or _patrol_relay_home else _beacon_entry_observation()
			paused_sample["frame"] = Engine.get_physics_frames()
			paused_sample["player_id"] = _player.get_instance_id()
			paused_sample["ship_id"] = _ship.get_instance_id()
			if _beacon_mode in ["beacon-settlement", "beacon-home"]:
				paused_sample["settlement"] = _beacon_settlement_observation()
			if _beacon_mode == "beacon-home":
				paused_sample["home"] = _beacon_home_observation()
			print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(paused_sample))
			return
	if _habitat_restart:
		_restart_sequence += 1
		var sample: Dictionary = _habitat_restart_pause_observation() if get_tree().paused else _habitat_restart_observation()
		sample["sequence"] = _restart_sequence
		sample["pid"] = OS.get_process_id()
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(sample))
		return
	if not _life_config.is_empty():
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_life_observation()))
		return
	if _habitat_loop:
		print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(_habitat_loop_observation()))
		return
	if _courier_mode:
		_capture_courier_receipt()
		if _courier_escape_mode or _courier_withdraw_phase_mode or _courier_withdraw_distance_mode:
			_capture_courier_escape()
	_elapsed += delta
	if _elapsed < 1.0 / (20.0 if _full_sandbox else 60.0):
		return
	_elapsed = 0.0
	var observation := _basic_sortie_observation(_ship, _parked, _tuning)
	if _courier_mode:
		observation["courier"] = _courier_observation()
	if _race_home or _patrol_relay_home:
		observation.merge(_race_observation())
		observation["home"] = _beacon_home_observation(_game.world.get_landing_assist_report(_ship, _ship.get_home_berth_id()))
	elif _beacon_entry:
		observation.merge(_beacon_entry_observation())
		if _beacon_mode in ["beacon-settlement", "beacon-home"]:
			observation["settlement"] = _beacon_settlement_observation()
		if _beacon_mode == "beacon-home":
			observation["home"] = _beacon_home_observation(_game.world.get_landing_assist_report(_ship, _ship.get_home_berth_id()))
	if _hulk_arrival:
		observation["hulk"] = _hulk_arrival_observation()
	if _hulk_home:
		observation["hulk_home"] = _hulk_home_observation(_game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth)
	if _sandbox:
		observation["sandbox"] = _sandbox_observation()
		if _full_sandbox:
			observation["bomber_rearm"] = _bomber_rearm_observation()
	if _torrent_reuse:
		var reuse := _arrow_observation(true)
		reuse["player_velocity"] = reuse.get("velocity", [])
		reuse.erase("velocity")
		observation.merge(reuse, true)
		observation["guided_return_authorized"] = bool(_game.get("_guided_return_ready_for_completion"))
		if _torrent_damaged:
			var damage := _torrent_damage_snapshot()
			damage.merge({"incoming": _torrent_incoming.duplicate(true), "incoming_count": _torrent_incoming_count,
				"incoming_last": _torrent_incoming_last.duplicate(true), "incoming_damage": _torrent_incoming_damage,
				"incoming_violation": _torrent_incoming_violation,
				"repair_first": _torrent_repair_first.duplicate(true), "repair_last": _torrent_repair_last.duplicate(true),
				"repair_count": _torrent_repair_count, "repair_violation": _torrent_repair_violation})
			observation["damage"] = damage
		if _torrent_handoff:
			observation["handoff"] = _handoff_observation()
	if _guided:
		_guided_sequence += 1
		# Preserve every original unpaused Guided field and predicate verbatim.
		observation.merge(_guided_exit_observation())
		_guided_last_gameplay = observation.duplicate(true)
	print("NATIVE_SORTIE_OBSERVATION: " + JSON.stringify(observation))


## Shared original Guided facts, with explicit immutable craft ownership.
func _basic_sortie_observation(craft: HeroShip, parked: Transform3D, tuning: Dictionary) -> Dictionary:
	var targets: Array = []
	for target: Node in get_tree().get_nodes_in_group("shipyard_targets"):
		if target is Node3D and not bool(target.get_meta("destroyed", false)):
			targets.append({"name": str(target.name), "position": _v((target as Node3D).global_position)})
	var source := (craft.get("_default_local_command_source") as LocalShipInputSource) if _beacon_entry or _torrent_reuse or _zenith_handback else craft.get_local_input_source()
	var berth := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
	var camera_yaw := _player.get_node("%CameraYaw") as Node3D
	var command := craft.get_last_ship_command()
	var shot := _game.get_last_player_shot_result()
	var capture: Dictionary = {} if _beacon_entry and _beacon_mode != "beacon-home" and not _race_home and not _patrol_relay_home else _game.world.get_landing_assist_report(craft, craft.get_home_berth_id())
	var contract := (craft.get("_landing_contract") as Dictionary).duplicate(true) if _beacon_entry or _torrent_reuse or _zenith_handback else craft.get_landing_contract_report()
	if _beacon_entry or _torrent_reuse or _zenith_handback:
		contract["berth_id"] = craft.get("_landing_berth_id")
	var reserved_ship_id: StringName = berth.get("_reserved_ship_id") if _beacon_entry or _torrent_reuse or _zenith_handback else berth.get_reserved_ship_id()
	var telemetry: Dictionary = {"engine_state": craft.get("_engine_state"), "hull": craft.get("_hull"), "landed": craft.get("_landed")} if _beacon_entry or _zenith_handback else craft.get_telemetry()
	var observation := {
		"frame": Engine.get_physics_frames(), "phase": GameFlow.Phase.keys()[_game.phase],
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(get_parent().call("get_loading_screen")),
		"player_id": _player.get_instance_id(), "ship_id": craft.get_instance_id(),
		"player": _v(_player.global_position), "spawn": _v(_spawn),
		"walk_offset": _v(craft.get_boarding_position() - _player.get_interaction_origin()),
		"walk_forward": _v(-camera_yaw.global_basis.z), "walk_right": _v(camera_yaw.global_basis.x),
		"candidate": _game.boarding_candidate == craft, "seated": _player.is_seated(),
		"control_enabled": _player.is_control_enabled(), "piloted": craft.is_piloted(),
		"active_ship": _game.get_active_ship() == craft, "position": _v(craft.global_position),
		"parked": _v(parked.origin), "velocity": _v(craft.velocity),
		"right": _v(craft.global_basis.x), "up": _v(craft.global_basis.y), "back": _v(craft.global_basis.z),
		"camera": _v(craft.get_camera().global_position), "targets": targets,
		"opponent_active": _opponent.is_active(), "opponent": _v(_opponent.global_position),
		"opponent_id": _opponent.get_instance_id(), "opponent_health": _opponent.get_health(), "opponent_velocity": _v(_opponent.velocity),
		"destroyed_targets": _game.world.get_destroyed_target_count(), "destroyed": craft.is_destroyed(),
		"telemetry": {"engine": telemetry.get("engine_state"), "hull": telemetry.get("hull")},
		"default_sampler": source != null and craft.get("_command_source") == source and source.get_input_provider() == null,
		"tuning_unchanged": _craft_tuning(craft) == tuning, "tuning": tuning,
		"landed": telemetry.get("landed"), "landing_active": craft.is_landing_active(),
		"capture": bool(capture.get("assist_capture_accepted", false)),
		"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) and contract.get("berth_id", &"") == craft.get_home_berth_id(),
		"lease": berth.get_occupant() == craft and berth.get_reservation_owner() == craft and reserved_ship_id == craft.get_ship_definition().ship_id,
		"lease_free": berth.get_occupant() == null and berth.get_reservation_owner() == null,
		"parked_exact": craft.global_transform.is_equal_approx(parked),
		"exit_error": _player.global_position.distance_to(craft.get_exit_transform().origin),
		"guided_complete": _game.is_guided_activity_complete(), "upright": craft.global_basis.y.dot(Vector3.UP),
		"shot_accepted": bool(shot.get("accepted", false)) and bool(shot.get("resolved", false)) and shot.get("source_entity") == craft,
		"command_fire": command.fire if command != null else false,
		"command_interact": command.interact if command != null else false,
		"native_interact": Input.is_action_pressed("interact"),
		"source_enabled": source.is_enabled_owner() if source != null else false,
		"application_focused": source.get("_application_focused") if source != null else false,
		"transition_busy": _game.get("_transition_busy"),
	}
	return observation

## Default Guided's actual UI consumer needs no support queries or completed
## Player-motion receipt while paused. All fields below read retained owners.
func _guided_exit_observation() -> Dictionary:
	var source := _ship.get("_default_local_command_source") as LocalShipInputSource
	var berth := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
	var focus := get_viewport().gui_get_focus_owner()
	var page := _game.hud.get("_pause_main_page") as Control
	var exit_button := page.find_child("ExitButton", true, false) as Button if is_instance_valid(page) else null
	var contract := _ship.get("_landing_contract") as Dictionary
	return {"mode": "guided", "sequence": _guided_sequence, "pid": OS.get_process_id(),
		"paused": get_tree().paused, "gameplay_snapshot_fresh": not get_tree().paused,
		"main_id": _game.get_instance_id(), "world_id": _game.world.get_instance_id(),
		"player_id": _player.get_instance_id(), "ship_id": _ship.get_instance_id(),
		"source_id": source.get_instance_id() if source != null else 0,
		"berth_id": berth.get_instance_id(), "opponent_id": _opponent.get_instance_id(),
		"home_lease_token": str(berth.get("_reservation_token")),
		"window_focused": _game.get_window().has_focus(),
		"phase": GameFlow.Phase.keys()[_game.phase], "guided_complete": _game.is_guided_activity_complete(),
		"piloted": _ship.is_piloted(), "seated": _player.is_seated(),
		"control_enabled": _player.is_control_enabled(), "active_ship": _game.get_active_ship() == _ship,
		"player": _v(_player.global_position), "position": _v(_ship.global_position),
		"exit_error": _player.global_position.distance_to(_ship.get_exit_transform().origin),
		"parked_exact": _ship.global_transform.is_equal_approx(_parked),
		"lease": berth.get_occupant() == _ship and berth.get_reservation_owner() == _ship
			and berth.get("_reserved_ship_id") == _ship.get_ship_id(),
		"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false))
			and _ship.get("_landing_berth_id") == _ship.get_home_berth_id(),
		"landed": bool(_ship.get("_landed")),
		"telemetry": {"engine": str(_ship.get("_engine_state")), "hull": float(_ship.get("_hull"))},
		"destroyed": _ship.is_destroyed(),
		"default_sampler": source != null and _ship.get("_command_source") == source and source.get_input_provider() == null,
		"tuning_unchanged": _sortie_tuning() == _tuning,
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE),
			"tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": is_instance_valid(page) and page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_is_exit": is_instance_valid(exit_button) and focus == exit_button,
			"exit_path": str(exit_button.get_path()) if is_instance_valid(exit_button) else "",
			"exit_visible": is_instance_valid(exit_button) and exit_button.is_visible_in_tree(),
			"exit_enabled": is_instance_valid(exit_button) and not exit_button.disabled,
			"exit_text": exit_button.text if is_instance_valid(exit_button) else ""}}


## Observe Main's race or patrol owner, never a streamed activity fixture.
## All getters here copy retained state; no UI presentation or persistence writes.
func _race_tutorial_approach_observation() -> Dictionary:
	var binding := _game.cinder_streaming_binding
	var cluster := _game._get_resident_nearby_sector_cluster()
	var markers: Array = []
	if _ember_node_current(cluster):
		var families := cluster.get_named_destination_marker_positions()
		for spec: Array in [
			[&"nearby_hulk_dock", GameFlow.NEARBY_HULK_DOCK_SITE_ID],
			[&"nearby_belt_bore", GameFlow.NEARBY_BELT_BORE_SITE_ID],
		]:
			var positions := families.get(spec[0], []) as Array
			if not positions.is_empty():
				markers.append({"family": str(spec[0]),
					"prompt_id": str(_game.activity_tutorial_prompt_id(GameFlow.NEARBY_SECTOR_SITE_BRIEFING_IDS[spec[1]])),
					"position": _v(positions[0] as Vector3)})
	var current := _ember_node_current(binding)
	return {"binding_id": binding.get_instance_id() if current else 0,
		"activated": bool(binding.get("_activated")) if current else false,
		"caller_mode": bool(binding.get("_caller_sample_mode")) if current else false,
		"tick": int(binding.get("_physics_tick_count")) if current else -1,
		"accepted": bool((binding.get("_last_tick_result") as Dictionary).get("accepted", false)) if current else false,
		"sample_reason": str(binding.get("_last_sample_reason")) if current else "unavailable",
		"actor_id": int(binding.get("_last_actor_instance_id")) if current else 0,
		"position": _v(binding.get("_last_position") as Vector3) if current else [],
		"piloting": bool(_game.get("_piloting")),
		"enabled": _game.runtime_settings == null or _game.runtime_settings.show_tutorials,
		"range": GameFlow.NEARBY_SECTOR_SITE_BRIEFING_RANGE_METERS,
		"cluster_id": cluster.get_instance_id() if _ember_node_current(cluster) else 0,
		"markers": markers}


func _race_observation() -> Dictionary:
	var session = _game.patrol_activity if _patrol_relay_home else _game.cinder_race_session
	var director := _game.activity_director
	var clock: RefCounted = session.get("_race") as RefCounted if session != null and not _patrol_relay_home else null
	var route: ActivityDefinition = session.definition if _patrol_relay_home and session != null else CinderTimedRaceSession.ROUTE
	var points: Array = []
	for point: Vector3 in route.checkpoint_positions:
		points.append(_v(_game._cinder_authored_frame_to_world(point)))
	var hud := _game.hud as GameHUD
	var page := hud.get("_pause_main_page") as Control
	var focus := get_viewport().gui_get_focus_owner()
	var exit_button := page.find_child("ExitButton", true, false) as Button if is_instance_valid(page) else null
	var activity_page := hud.get("_activity_selection_page") as Control
	var relay_button := activity_page.find_child("RelaySweepPatrolBranchButton", true, false) as Button if is_instance_valid(activity_page) else null
	var settlement := _beacon_settlement_observation()
	var store := _game.get("_runtime_settings_user_data_store") as UserDataStore
	var slot := "cinder_patrol_session" if _patrol_relay_home else "cinder_timed_race_session"
	settlement["terminal"] = (store.get_snapshot().get(slot, {}) as Dictionary).duplicate(true) if store != null else {}
	settlement["handoff"] = (_game.get("_last_game_flow_reward_result") as Dictionary).duplicate(true)
	return {"mode": "patrol-relay-home" if _patrol_relay_home else "race-home", "sequence": _beacon_sequence,
		"pid": OS.get_process_id(), "main_id": _game.get_instance_id(),
		"paused": get_tree().paused, "physics_ticks": Engine.physics_ticks_per_second,
		"time_scale": Engine.time_scale, "flight_demand": _ship.has_manual_flight_intent(),
		"boarding": _v(_ship.get_boarding_position()),
		"boarding_distance": _player.get_interaction_origin().distance_to(_ship.get_boarding_position()),
		"boarding_reach": GameFlow.BOARDING_FALLBACK_REACH,
		"reboard_blocked": _game.get("_reboard_blocked_ship") == _ship,
		("patrol" if _patrol_relay_home else "race"): {"owner_id": session.get_instance_id() if session != null else 0,
			"clock_id": clock.get_instance_id() if clock != null else 0,
			"director_id": director.get_instance_id() if director != null else 0,
			"selected_kind": str(_game.get("_selected_activity_kind")),
			"active_id": str(_game.get("_active_activity_id")),
			"active_generation": int(_game.get("_active_activity_generation")),
			"snapshot": session.get_presentation_snapshot() if session != null else {},
			"capture": session.capture_persistence_state() if session != null else {},
			"director": director.get_activity_snapshot(route.activity_id) if director != null else {},
			"route_path": route.resource_path, "points": points, "radius": route.checkpoint_radius},
		"settlement": settlement, "tutorial_approach": _race_tutorial_approach_observation(),
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE),
			"tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": is_instance_valid(page) and page.is_visible_in_tree(),
			"activity_visible": is_instance_valid(activity_page) and activity_page.is_visible_in_tree(),
			"patrol_branch": str(hud.get("_patrol_branch_id")),
			"relay_visible": is_instance_valid(relay_button) and relay_button.is_visible_in_tree(),
			"relay_enabled": is_instance_valid(relay_button) and not relay_button.disabled,
			"focus_name": str(focus.name) if is_instance_valid(focus) else "",
			"focus_visible": is_instance_valid(focus) and focus.is_visible_in_tree(),
			"focus_enabled": is_instance_valid(focus) and focus is Button and not (focus as Button).disabled,
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_is_exit": is_instance_valid(exit_button) and focus == exit_button,
			"exit_path": str(exit_button.get_path()) if is_instance_valid(exit_button) else "",
			"exit_visible": is_instance_valid(exit_button) and exit_button.is_visible_in_tree(),
			"exit_enabled": is_instance_valid(exit_button) and not exit_button.disabled,
			"exit_text": exit_button.text if is_instance_valid(exit_button) else ""}}


## Inspect retained coordinator records and the pure activity snapshot. The
## binding presentation getter reconciles feedback and must not run in telemetry.
## The paused branch deliberately avoids the base ship physics/landing getters.
func _beacon_entry_observation() -> Dictionary:
	var hud := _game.hud as GameHUD
	var focus := get_viewport().gui_get_focus_owner()
	var row := focus.get_parent() if is_instance_valid(focus) else null
	var main_page := hud.get("_pause_main_page") as Control
	var activity_page := hud.get("_activity_selection_page") as Control
	var nearby_page := hud.get("_nearby_activity_page") as Control
	var feedback := hud.get("_nearby_activity_feedback") as Label
	var presenter := hud.get("_nearby_activity_presenter") as RefCounted
	var selected := presenter.call(&"get_snapshot") as Dictionary if is_instance_valid(presenter) else {}
	var first: Vector3 = CinderBeaconTraversalActivity.BEACONS[0]
	var authored: Vector3 = _game._cinder_authored_frame_position(_ship.global_position)
	var beacon := {"available": false, "binding_id": 0, "owner_id": 0,
		"activity_id": str(CinderBeaconTraversalActivity.ACTIVITY_ID),
		"state": -1, "generation": -1, "next_beacon_index": -1,
		"beacon_count": 4, "reward_requested": false,
		"first_world": _v(_game._cinder_authored_frame_to_world(first)),
		"authored_position": _v(authored), "distance_m": authored.distance_to(first),
		"selected_id": str(selected.get("selected_activity", &"")),
		"feedback": feedback.text if is_instance_valid(feedback) else ""}
	var bootstrap := _game.cinder_streaming_bootstrap
	if _ember_node_current(bootstrap) and bool(bootstrap.get("_configured")):
		var coordinator := bootstrap.get("_coordinator") as WorldStreamingCoordinator
		if _ember_node_current(coordinator):
			var records := coordinator.get("_loaded") as Dictionary
			var generations := coordinator.get("_generation_by_id") as Dictionary
			var record := records.get(CinderStreamingBootstrap.LOCATION_ID, {}) as Dictionary
			var cluster: Node = record.get("instance") as Node
			if _ember_node_current(cluster) and cluster.get_parent() == coordinator \
					and int(record.get("generation", -1)) == int(generations.get(CinderStreamingBootstrap.LOCATION_ID, -2)):
				var binding := cluster.get_node_or_null(^"ActivityBinding")
				var activity: RefCounted = binding.get("_beacon_activity") as RefCounted if _ember_node_current(binding) else null
				if is_instance_valid(activity):
					beacon.merge(activity.call(&"get_snapshot") as Dictionary, true)
					beacon.merge({"available": true, "binding_id": binding.get_instance_id(),
						"owner_id": activity.get_instance_id()}, true)
	if _beacon_mode in ["beacon-settlement", "beacon-home"]:
		var points: Array = []
		for point: Vector3 in CinderBeaconTraversalActivity.BEACONS:
			points.append(_v(_game._cinder_authored_frame_to_world(point)))
		beacon["beacons_world"] = points
	return {"mode": _beacon_mode, "sequence": _beacon_sequence,
		"pid": OS.get_process_id(), "main_id": _game.get_instance_id(),
		"paused": get_tree().paused, "beacon": beacon,
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE),
			"tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": is_instance_valid(main_page) and main_page.is_visible_in_tree(),
			"activity_visible": is_instance_valid(activity_page) and activity_page.is_visible_in_tree(),
			"nearby_visible": is_instance_valid(nearby_page) and nearby_page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_name": str(focus.name) if is_instance_valid(focus) else "",
			"focus_text": (focus as Button).text if focus is Button else "",
			"focus_activity": str(row.get_meta(&"activity_id", &"")) if is_instance_valid(row) else "",
			"focus_visible": is_instance_valid(focus) and focus.is_visible_in_tree(),
			"focus_enabled": focus is BaseButton and not (focus as BaseButton).disabled}}


## Pure live snapshots only; the external driver independently reads the real
## primary file. Telemetry neither loads nor commits a store or requests rewards.
func _beacon_settlement_observation() -> Dictionary:
	var store := _game.get("_runtime_settings_user_data_store") as UserDataStore
	var authority := _game.get("_game_flow_reward_authority") as RefCounted
	var payload := store.get_snapshot() if store != null else {}
	var snapshot: Dictionary = authority.call(&"get_snapshot") as Dictionary if is_instance_valid(authority) else {}
	return {"configured": bool(snapshot.get("configured", false)) and store != null,
		"authority_id": authority.get_instance_id() if is_instance_valid(authority) else 0,
		"store_id": store.get_instance_id() if store != null else 0,
		"store": {"path": ProjectSettings.globalize_path(str(store.get("_path"))) if store != null else "",
			"source": str(store.get_loaded_source()) if store != null else "",
			"generation": store.get_generation() if store != null else -1},
		"record": (snapshot.get("record", {}) as Dictionary).duplicate(true),
		"terminal": (payload.get("cinder_beacon_session", {}) as Dictionary).duplicate(true),
		"handoff": (_game.get("_last_cinder_beacon_traversal_reward_result") as Dictionary).duplicate(true)}


## Home identity, non-mutating capture preview, retained opaque-token binding
## and actual support. Never call has_valid_lease or the cleanup-bearing getter.
func _beacon_home_observation(capture: Dictionary = {}) -> Dictionary:
	var berth := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
	var capsule := _player.get_node(^"PlayerCollision") as CollisionShape3D
	var support: Dictionary = {}
	if not get_tree().paused and not _player.is_seated() and not bool(_game.get("_transition_busy")):
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid(), _ship.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported := _ember_node_current(collider) and _game.world.is_ancestor_of(collider)
	var token: StringName = _ship.get("_landing_reservation_token")
	var bound: bool = not token.is_empty() and token == StringName(berth.get("_reservation_token")) \
		and int(_ship.get("_landing_berth_instance_id")) == berth.get_instance_id() \
		and StringName(_ship.get("_landing_berth_id")) == berth.get_berth_id() \
		and StringName(_ship.get("_landing_reserved_ship_id")) == _ship.get_ship_id() \
		and StringName(berth.get("_reserved_ship_id")) == _ship.get_ship_id() \
		and berth.get_occupant() == _ship and berth.get_reservation_owner() == _ship
	var exit_position := _ship.get_exit_transform().origin
	return {"berth_id": str(berth.get_berth_id()), "berth_instance_id": berth.get_instance_id(),
		"berth_parent_id": berth.get_parent().get_instance_id(),
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"capsule_enabled": not capsule.disabled,
		"range_staging": _v(_game.world.to_global(Vector3(0, 8, -78))),
		"range_clearance": _v(_game.world.to_global(Vector3(0, 2.7, -150))),
		"range_clearance_exit": _v(_game.world.to_global(Vector3(0, 2.7, -100))),
		"approach": _v(_game.world.to_global(Vector3(0, 2, -18))),
		"dock": _v(berth.get_dock_transform().origin),
		"selected_berth_id": str(capture.get("selected_berth_id", &"")),
		"capture": bool(capture.get("assist_capture_accepted", false)), "token_bound": bound,
		"landing_abort_reason": str(_ship.get("_landing_last_abort_reason")),
		"grounded": _player.is_on_floor(), "supported": supported,
		"support_collider": str(collider.get_path()) if supported else "",
		"player_velocity": _v(_player.velocity),
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"acceleration": _player.ground_acceleration, "deceleration": _player.ground_deceleration,
			"mouse": _player.mouse_sensitivity},
		"exit_position": _v(exit_position),
		"walk_target": _v(exit_position - _game.world.global_basis.x.normalized()),
		"native_land": Input.is_physical_key_pressed(KEY_L),
		"native_interact": Input.is_physical_key_pressed(KEY_E)}


## Two physical actors only, sampled fresh without creating/ensuring a source
## or reusing the Sandbox inactive-detail cache. Source.enabled is not seat ownership.
func _connect_handoff(crafts: Array) -> void:
	for craft: HeroShip in crafts:
		var key := str(craft.get_ship_id())
		_handoff_initial[key] = {"pose": craft.global_transform, "tuning": _craft_tuning(craft)}
		var source := craft.get("_default_local_command_source") as LocalShipInputSource
		source.command_produced.connect(_capture_handoff_interact.bind(craft))
	_game.tree_exiting.connect(_disconnect_handoff)


func _handoff_crafts() -> Array:
	return [_ship, _handback_torrent] if _zenith_handback else [_ship, _handoff_arrow]


func _handoff_observation() -> Dictionary:
	var rows: Dictionary = {}
	for craft: HeroShip in _handoff_crafts():
		if not _ember_node_current(craft):
			return {"actors_current": false}
		var key := str(craft.get_ship_id())
		var source := craft.get("_default_local_command_source") as LocalShipInputSource
		var area := craft.get_node_or_null(^"ShipBoardingArea") as ShipBoardingArea
		var seat := craft.get("_pilot_seat_anchor") as Node3D
		var berth := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
		if not _ember_node_current(source) or not _ember_node_current(area) or not _ember_node_current(seat) or not _ember_node_current(berth):
			return {"actors_current": false}
		var initial := _handoff_initial[key] as Dictionary
		var token := StringName(berth.get("_reservation_token"))
		var reserved_id := StringName(berth.get("_reserved_ship_id"))
		var contract := craft.get("_landing_contract") as Dictionary
		var command := craft.get_last_ship_command()
		var pending := source.get("_pending_commands") as Array
		var main_tokens := _game.get("_berth_tokens") as Dictionary
		var main_berths := _game.get("_reserved_berth_ids") as Dictionary
		var collision := craft.get_landing_collision_report()
		var acceptance := berth.evaluate_landing_candidate(craft.global_transform,
			collision.get("local_bounds", AABB()) as AABB, craft.velocity, craft.landing_maximum_speed)
		var main_token := StringName(main_tokens.get(craft.get_instance_id(), &""))
		var main_berth_id := StringName(main_berths.get(craft.get_instance_id(), &""))
		var occupant := berth.get_occupant()
		var reservation_owner := berth.get_reservation_owner()
		var physical_strict: bool = bool(collision.get("valid", false)) and bool(acceptance.get("strict_dock_acceptance", false)) \
			and craft.global_transform.is_equal_approx(berth.get_dock_transform()) \
			and occupant == craft and reservation_owner == craft and token != &"" \
			and main_token == token and main_berth_id == berth.get_berth_id() and reserved_id == craft.get_ship_id()
		var token_bound := token != &"" and token == StringName(craft.get("_landing_reservation_token")) \
			and reserved_id == StringName(craft.get("_landing_reserved_ship_id")) and berth.get_reservation_owner() == craft
		rows[key] = {"ship_id": craft.get_instance_id(), "definition_id": key,
			"source_id": source.get_instance_id(), "seat_id": seat.get_instance_id(), "area_id": area.get_instance_id(),
			"combat_source": _game.combat_authority.get_source_id(craft),
			"chase_camera_id": (craft.get("_camera") as Camera3D).get_instance_id(),
			"cockpit_camera_id": (craft.get("_cockpit_camera") as Camera3D).get_instance_id(),
			"berth_id": berth.get_instance_id(), "home_id": str(craft.get_home_berth_id()),
			"actors_current": craft.get_parent() == _game and source.is_inside_tree(),
			"active": _game.get_active_ship() == craft, "piloted": craft.is_piloted(), "remote_piloted": craft.is_remote_piloted(),
			"seated": _player.is_seated_at(seat), "camera": craft.get_camera().current,
			"reserved": bool(area.get("_has_reservation")), "player_reservation": area.get("_reservation_token") == _player,
			"candidate": _game.boarding_candidate == craft, "reboard_blocked": _game.get("_reboard_blocked_ship") == craft,
			"boarding_distance": _player.get_interaction_origin().distance_to(craft.get_boarding_position()),
			"boarding": _v(craft.get_boarding_position()), "exit": _v(craft.get_exit_transform().origin),
			"parked_exact": craft.global_transform.is_equal_approx(initial.pose), "position": _v(craft.global_position),
			"velocity": _v(craft.velocity), "landed": bool(craft.get("_landed")), "landing_active": craft.is_landing_active(),
			"lease": berth.get_occupant() == craft and berth.get_reservation_owner() == craft and token != &"" and reserved_id == craft.get_ship_id(),
			"physical_strict": physical_strict, "main_lease_token": str(main_token), "main_berth_id": str(main_berth_id),
			"occupant_id": occupant.get_instance_id() if is_instance_valid(occupant) else 0,
			"reservation_owner_id": reservation_owner.get_instance_id() if is_instance_valid(reservation_owner) else 0,
			"reserved_ship_id": str(reserved_id),
			"lease_token": str(token), "contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) \
				and token_bound and StringName(craft.get("_landing_berth_id")) == berth.get_berth_id() \
				and int(craft.get("_landing_berth_instance_id")) == berth.get_instance_id(),
			"hull": float(craft.get("_hull")), "destroyed": craft.is_destroyed(), "engine": str(craft.get("_engine_state")),
			"flight_demand": craft.has_manual_flight_intent(), "default_sampler": craft.get("_command_source") == source and source.get_input_provider() == null,
			"tuning_unchanged": _craft_tuning(craft) == initial.tuning, "tuning": initial.tuning,
			"stream": source.get_stream_id(), "next_sequence": source.get_next_sequence(), "pending": pending.size(),
			"delivery_generation": source.get_delivery_generation(), "source_enabled": source.is_enabled_owner(),
			"command_valid": command != null and command.is_valid(), "command_neutral": command != null and command.is_neutral(),
			"command_stream": command.stream_id if command != null else -1,
			"command_sequence": command.sequence if command != null else -1,
			"interact": (_handoff_interacts.get(key, {}) as Dictionary).duplicate(true)}
	return {"actors_current": true, "fleet": rows,
		"active_ship_id": _game.get_active_ship().get_instance_id() if is_instance_valid(_game.get_active_ship()) else 0,
		"piloting": bool(_game.get("_piloting")),
		"consumed_ship_id": int(_game.get("_last_lifecycle_command_ship_instance_id")),
		"consumed_stream": int(_game.get("_last_lifecycle_command_stream_id")),
		"consumed_sequence": int(_game.get("_last_lifecycle_command_sequence"))}


func _capture_handoff_interact(command: ShipCommand, authority_peer_id: int, craft: HeroShip) -> void:
	if not (_torrent_handoff or _zenith_handback) or not command.interact or not is_instance_valid(_game):
		return
	var source := craft.get("_default_local_command_source") as LocalShipInputSource
	var seat := craft.get("_pilot_seat_anchor") as Node3D
	_handoff_interacts[str(craft.get_ship_id())] = {"frame": Engine.get_physics_frames(),
		"ship_id": craft.get_instance_id(), "source_id": source.get_instance_id(),
		"stream": command.stream_id, "sequence": command.sequence,
		"native": Input.is_action_pressed("interact"), "valid": command.is_valid(),
		"current": craft.get("_command_source") == source and source.is_enabled_owner() and authority_peer_id == source.get_authority_peer_id() \
			and _game.get_active_ship() == craft and craft.is_piloted() and _ember_node_current(seat) and _player.is_seated_at(seat)}


func _disconnect_handoff() -> void:
	if not (_torrent_handoff or _zenith_handback):
		return
	for craft: HeroShip in _handoff_crafts():
		if not is_instance_valid(craft):
			continue
		var source := craft.get("_default_local_command_source") as LocalShipInputSource
		var callback := _capture_handoff_interact.bind(craft)
		if is_instance_valid(source) and source.command_produced.is_connected(callback):
			source.command_produced.disconnect(callback)
	if is_instance_valid(_game) and _game.tree_exiting.is_connected(_disconnect_handoff):
		_game.tree_exiting.disconnect(_disconnect_handoff)


func _sandbox_observation() -> Dictionary:
	var fleet: Dictionary = {}
	for craft: HeroShip in _game.get_flyable_ships():
		var key := str(craft.get_ship_id())
		if not _fleet_initial.has(key):
			continue
		var initial: Dictionary = _fleet_initial[key]
		if _full_sandbox and key == "cinder_light_interceptor" and _crash_surface.is_empty():
			# Observe an existing physical crash surface over the craft's own
			# soon-vacated pad. The ray excludes only that hull and the avatar.
			var parked: Vector3 = (initial.pose as Transform3D).origin
			var ray := PhysicsRayQueryParameters3D.create(parked + Vector3.UP * 220.0,
				parked - Vector3.UP * 20.0, craft.collision_mask, [craft.get_rid(), _player.get_rid()])
			var hit := craft.get_world_3d().direct_space_state.intersect_ray(ray)
			if not hit.is_empty():
				_crash_surface = {"position": _v(hit.position), "normal": _v(hit.normal),
					"collider": str((hit.collider as Node).get_path())}
		var source := craft.get_local_input_source()
		if not _full_sandbox:
			fleet[key] = {
				"ship_id": craft.get_instance_id(), "piloted": craft.is_piloted(),
				"destroyed": craft.is_destroyed(),
				"parked_exact": craft.global_transform.is_equal_approx(initial.pose),
				"default_sampler": source != null and craft.get("_command_source") == source and source.get_input_provider() == null,
				"tuning_unchanged": _craft_tuning(craft) == initial.tuning,
			}
			continue
		if _fleet_details.has(key) and _game.get_active_ship() != craft:
			# Inactive, exactly parked hulls need no repeated expensive cockpit
			# telemetry/capture calculation. Live safety and identity are still
			# observed; an active sortie always gets a fresh full snapshot.
			fleet[key] = (_fleet_details[key] as Dictionary).duplicate()
			fleet[key].merge({"ship_id": craft.get_instance_id(), "piloted": craft.is_piloted(),
				"active_ship": false, "details_current": false, "destroyed": craft.is_destroyed(),
				"parked_exact": craft.global_transform.is_equal_approx(initial.pose),
				"candidate": _game.boarding_candidate == craft,
				"default_sampler": source != null and craft.get("_command_source") == source and source.get_input_provider() == null,
				"tuning_unchanged": _craft_tuning(craft) == initial.tuning}, true)
			continue
		var berth := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
		var capture: Dictionary = _game.world.get_landing_assist_report(craft, craft.get_home_berth_id())
		var contract := craft.get_landing_contract_report()
		var telemetry := craft.get_telemetry()
		var command := craft.get_last_ship_command()
		fleet[key] = {
			"ship_id": craft.get_instance_id(), "piloted": craft.is_piloted(),
			"destroyed": craft.is_destroyed(), "active_ship": _game.get_active_ship() == craft, "details_current": true,
			"parked_exact": craft.global_transform.is_equal_approx(initial.pose),
			"position": _v(craft.global_position), "parked": _v((initial.pose as Transform3D).origin),
			"velocity": _v(craft.velocity), "right": _v(craft.global_basis.x),
			"up": _v(craft.global_basis.y), "back": _v(craft.global_basis.z),
			"parked_forward": _v(-(initial.pose as Transform3D).basis.z),
			"camera": _v(craft.get_camera().global_position),
			"boarding": _v(craft.get_boarding_position()),
			"walk_offset": _v(craft.get_boarding_position() - _player.get_interaction_origin()),
			"exit": _v(craft.get_exit_transform().origin),
			"candidate": _game.boarding_candidate == craft,
			"landed": telemetry.get("landed"), "telemetry": {
				"engine": telemetry.get("engine_state"), "hull": telemetry.get("hull")},
			"landing_active": craft.is_landing_active(), "upright": craft.global_basis.y.dot(Vector3.UP),
			"capture": bool(capture.get("assist_capture_accepted", false)),
			"capture_position": _v(berth.get_assist_capture_transform().origin),
			"departure_lift": berth.get_departure_lift_height(),
			"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) and contract.get("berth_id", &"") == craft.get_home_berth_id(),
			"lease": berth.get_occupant() == craft and berth.get_reservation_owner() == craft and berth.get_reserved_ship_id() == craft.get_ship_definition().ship_id,
			"lease_free": berth.get_occupant() == null and berth.get_reservation_owner() == null,
			"regeneration_pending": (_game.get("_regeneration_pending") as Dictionary).has(craft.get_instance_id()),
			"command_throttle": command.throttle if command != null else 0.0,
			"command_boost": command.boost if command != null else false,
			"default_sampler": source != null and craft.get("_command_source") == source and source.get_input_provider() == null,
			"tuning_unchanged": _craft_tuning(craft) == initial.tuning, "tuning": initial.tuning,
		}
		_fleet_details[key] = fleet[key]
	var doors: Array = []
	var door := _game.world.get_node(^"HabitatSpine/MainAccess") as StationDoor
	doors.append({"position": _v(door.global_position), "open": door.is_open(),
		"candidate": _game.station_interaction_candidate == door})
	var station_candidate := {}
	if _full_sandbox and is_instance_valid(_game.station_interaction_candidate):
		station_candidate = {"position": _v(_game.station_interaction_candidate.global_position),
			"path": str(_game.station_interaction_candidate.get_path())}
	return {"fleet": fleet, "doors": doors, "station_candidate": station_candidate,
		"crash_surface": _crash_surface, "grounded": _player.is_on_floor(),
		"walk_mouse": _player.mouse_sensitivity}


## Passive policy receipts stay fresh even while the fleet-detail cache holds
## an inactive hull. No admission, reset, detach or command is performed here.
func _bomber_rearm_observation() -> Dictionary:
	var bomber: CinderLongRangeBomber
	for candidate: HeroShip in _game.get_flyable_ships():
		if candidate is CinderLongRangeBomber:
			bomber = candidate as CinderLongRangeBomber
			break
	if not is_instance_valid(bomber):
		return {}
	var source := bomber.get("_default_local_command_source") as LocalShipInputSource
	var authority := bomber.get("_payload_authority") as RefCounted
	var components := bomber.get("_component_damage") as ShipComponentDamage
	var seat := bomber.get("_pilot_seat_anchor") as Node3D
	var berth := _game.world.get_berth_node(bomber.get_home_berth_id()) as ShipBerth
	var command := bomber.get_last_ship_command()
	var support: Dictionary = {}
	if not _player.is_seated():
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid(), bomber.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var initial := _fleet_initial[str(bomber.get_ship_id())] as Dictionary
	return {"pid": OS.get_process_id(), "main_id": _game.get_instance_id(),
		"player_id": _player.get_instance_id(), "ship_id": bomber.get_instance_id(),
		"definition_id": str(bomber.get_ship_id()), "seat_id": seat.get_instance_id() if is_instance_valid(seat) else 0,
		"seated_at_pilot": is_instance_valid(seat) and _player.is_seated_at(seat),
		"authority_id": authority.get_instance_id() if is_instance_valid(authority) else 0,
		"component_id": components.get_instance_id() if is_instance_valid(components) else 0,
		"component_generation": components.get_ledger_generation() if is_instance_valid(components) else 0,
		"berth_id": str(berth.get_berth_id()), "berth_instance_id": berth.get_instance_id(),
		"berth_parent_id": berth.get_parent().get_instance_id(), "paused": get_tree().paused,
		"piloted": bomber.is_piloted(), "active_ship": _game.get_active_ship() == bomber,
		"destroyed": bomber.is_destroyed(), "landed": bool(bomber.get("_landed")),
		"regeneration_pending": (_game.get("_regeneration_pending") as Dictionary).has(bomber.get_instance_id()),
		"engine": str(bomber.get("_engine_state")), "position": _v(bomber.global_position),
		"velocity": _v(bomber.velocity), "parked_exact": bomber.global_transform.is_equal_approx(initial.pose),
		"lease": berth.get_occupant() == bomber and berth.get_reservation_owner() == bomber,
		"default_sampler": source != null and bomber.get("_command_source") == source and source.get_input_provider() == null,
		"tuning_unchanged": _craft_tuning(bomber) == initial.tuning,
		"source_enabled": source.is_enabled_owner() if source != null else false,
		"application_focused": source.get("_application_focused") if source != null else false,
		"authority": bomber.get_payload_authority_snapshot(), "loop": _game.get_bomber_payload_loop_snapshot(),
		"native_fire": Input.is_action_pressed("fire"), "command_fire": command.fire if command != null else false,
		"fire_pressed": command.fire_pressed if command != null else false,
		"native_interact": Input.is_action_pressed("interact"),
		"reboard_blocked": _game.get("_reboard_blocked_ship") == bomber,
		"boarding_distance": _player.get_interaction_origin().distance_to(bomber.get_boarding_position()),
		"boarding_reach": GameFlow.BOARDING_FALLBACK_REACH,
		"grounded": _player.is_on_floor(), "supported": _ember_node_current(collider) and _game.world.is_ancestor_of(collider),
		"support_collider": str(collider.get_path()) if _ember_node_current(collider) else ""}


func _hulk_arrival_observation() -> Dictionary:
	# Before streaming, this authored station-relative goal only guides OS
	# flight. Once resident, the live berth supplies its exact capture centre.
	var dock_local := Transform3D(Basis(Vector3.UP, PI),
		AbandonedStationHulk.BERTH_LOCAL_POSITION + Vector3.UP * AbandonedStationHulk.BERTH_DOCK_HEIGHT)
	var approach: Vector3 = _game.world.to_global(AbandonedStationHulk.HULK_ANCHOR
		+ dock_local * AbandonedStationHulk.BERTH_ASSIST_CAPTURE_CENTER)
	var result := {"available": false, "approach": _v(approach)}
	var cluster: NearbySectorCluster = _game.world.call("get_nearby_sector_cluster") as NearbySectorCluster
	if not is_instance_valid(cluster):
		return result
	var hulk: AbandonedStationHulk = cluster.get_station_hulk()
	var berth: ShipBerth = _game.get_station_hulk_berth()
	if not is_instance_valid(hulk) or not is_instance_valid(berth) or not berth.is_inside_tree():
		return result
	var capture := _game.call("_get_active_landing_assist_report") as Dictionary
	var contract := _ship.get_landing_contract_report()
	var support := {}
	if not _player.is_seated():
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD)
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var occupant := berth.get_occupant()
	result.merge({"available": true, "hulk_id": hulk.get_instance_id(),
		"berth_id": str(berth.get_berth_id()), "berth_instance_id": berth.get_instance_id(),
		"approach": _v(berth.get_assist_capture_transform().origin),
		"dock": _v(berth.get_dock_transform().origin),
		"dock_forward": _v(-berth.get_dock_transform().basis.z),
		"selected_berth_id": str(capture.get("selected_berth_id", &"")),
		"capture": bool(capture.get("assist_capture_accepted", false)) and bool(capture.get("streamed_destination", false)),
		"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false))
			and bool(contract.get("reservation_token_bound", false)) and contract.get("berth_id", &"") == berth.get_berth_id()
			and int(contract.get("berth_instance_id", 0)) == berth.get_instance_id(),
		"lease": occupant == _ship and berth.get_reservation_owner() == _ship
			and berth.get_reserved_ship_id() == _ship.get_ship_definition().ship_id,
		"lease_free": occupant == null and berth.get_reservation_owner() == null
			and berth.get_reserved_ship_id() == &"",
		"occupant_id": occupant.get_instance_id() if is_instance_valid(occupant) else 0,
		"parked_exact": _ship.global_transform.is_equal_approx(berth.get_dock_transform()),
		"landing_abort_reason": str(contract.get("last_abort_reason", &"")),
		"grounded": _player.is_on_floor(),
		"shelf_supported": is_instance_valid(collider) and collider == hulk.get_node_or_null(^"Exterior/DockShelf"),
		"support_collider": str(hulk.get_path_to(collider)) if is_instance_valid(collider) and hulk.is_ancestor_of(collider) else "",
	}, true)
	if _hulk_breaker:
		result["interior"] = _hulk_breaker_observation(hulk, collider)
	return result


func _hulk_breaker_observation(hulk: AbandonedStationHulk, support_collider: Node) -> Dictionary:
	var route: Array = []
	for point: Vector3 in hulk.get_interior_route_points():
		route.append(_v(point))
	var breaker: Area3D = hulk.get_breaker()
	var capsule: CollisionShape3D = _player.get_node(^"PlayerCollision") as CollisionShape3D
	var activity: Dictionary = _game.get_hulk_power_restoration_snapshot()
	var reward_report: Dictionary = _game.get_activity_reward_report()
	var authority: Dictionary = reward_report.get("authority", {}) as Dictionary
	var record: Dictionary = authority.get("record", {}) as Dictionary
	var counts: Dictionary = record.get("reward_counts", {}) as Dictionary
	var last_breaker_result: Dictionary = _game.get("_last_hulk_power_result") as Dictionary
	var lights: Array = []
	var restored_interiors: int = 0
	var emergency_interiors: int = 0
	var dock_lights: int = 0
	for light: OmniLight3D in hulk.get_light_nodes():
		lights.append({"name": str(light.name), "color": light.light_color.to_html(false),
			"energy": light.light_energy, "range": light.omni_range, "attenuation": light.omni_attenuation})
		if light.name == &"DockShelfPractical":
			if light.light_color.is_equal_approx(AbandonedStationHulk.DOCK_CYAN) and light.light_energy < 1.0:
				dock_lights += 1
		elif light.light_color.is_equal_approx(AbandonedStationHulk.RESTORED_BUS_COLOR) \
				and is_equal_approx(light.light_energy, AbandonedStationHulk.RESTORED_PRACTICAL_ENERGY) \
				and is_equal_approx(light.omni_range, AbandonedStationHulk.RESTORED_PRACTICAL_RANGE) \
				and is_equal_approx(light.omni_attenuation, AbandonedStationHulk.RESTORED_PRACTICAL_ATTENUATION):
			restored_interiors += 1
		elif not light.light_color.is_equal_approx(AbandonedStationHulk.RESTORED_BUS_COLOR) \
				and light.light_energy <= 1.0 and is_equal_approx(light.omni_range, AbandonedStationHulk.PRACTICAL_RANGE) \
				and is_equal_approx(light.omni_attenuation, AbandonedStationHulk.EMERGENCY_PRACTICAL_ATTENUATION):
			emergency_interiors += 1
	return {"route": route, "space_ids": AbandonedStationHulk.SPACE_IDS,
		"support_owned": is_instance_valid(support_collider) and hulk.is_ancestor_of(support_collider),
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"capsule_enabled": not capsule.disabled, "player_velocity": _v(_player.velocity),
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"deceleration": _player.ground_deceleration, "mouse": _player.mouse_sensitivity},
		"physics_ticks": Engine.physics_ticks_per_second, "time_scale": Engine.time_scale,
		"breaker_id": breaker.get_instance_id(), "breaker_position": _v(breaker.global_position),
		"breaker_candidate": _game.station_interaction_candidate == breaker,
		"breaker_engaged": bool(breaker.call("is_engaged")),
		"last_breaker_result": last_breaker_result,
		"activity": activity, "reward_count": int(counts.get("hulk_auxiliary_power_cell", 0)),
		"reward_receipt": record.get("last_receipt", {}),
		"power_restored": hulk.is_auxiliary_power_restored(), "lights": lights,
		"bus_lights_restored": restored_interiors == 7 and dock_lights == 1 and lights.size() == 8,
		"emergency_lights": emergency_interiors == 7 and dock_lights == 1 and lights.size() == 8}


## Select-only return observations survive retirement of the streamed HULK.
## Read existing owners directly: no scene loads, policy ticks, reconciliation,
## activity mutations, actor placement, or synthetic gameplay input.
func _hulk_home_observation(home_berth: ShipBerth) -> Dictionary:
	var capsule: CollisionShape3D = _player.get_node(^"PlayerCollision") as CollisionShape3D
	var activity: Dictionary = _game.get_hulk_power_restoration_snapshot()
	var reward_report: Dictionary = _game.get_activity_reward_report()
	var authority: Dictionary = reward_report.get("authority", {}) as Dictionary
	var record: Dictionary = authority.get("record", {}) as Dictionary
	var counts: Dictionary = record.get("reward_counts", {}) as Dictionary
	var bootstrap: CinderStreamingBootstrap = _game.get_node(^"CinderStreamingBootstrap") as CinderStreamingBootstrap
	var binding: CinderStreamingProductionBinding = _game.get_node(^"CinderStreamingProductionBinding") as CinderStreamingProductionBinding
	var coordinator: WorldStreamingCoordinator = bootstrap.get_node(^"WorldStreamingCoordinator") as WorldStreamingCoordinator
	var generations: Dictionary = coordinator.get("_generation_by_id") as Dictionary
	var loaded: Dictionary = coordinator.get("_loaded") as Dictionary
	var loading: Dictionary = coordinator.get("_loading") as Dictionary
	var loaded_record: Dictionary = loaded.get(CinderStreamingBootstrap.LOCATION_ID, {}) as Dictionary
	var cluster: Node3D = loaded_record.get("instance") as Node3D
	var presentation: Dictionary = binding.get("_last_presentation_result") as Dictionary
	var capture: Dictionary = _game.call("_get_active_landing_assist_report") as Dictionary
	var contract: Dictionary = _ship.get_landing_contract_report()
	var support: Dictionary = {}
	if not _player.is_seated():
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD)
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider: Node = support.get("collider") as Node
	var station_candidate: Node3D = _game.station_interaction_candidate
	var home_occupant: Node = home_berth.get_occupant()
	var anchor: Vector3 = bootstrap.to_global(CinderStreamingBootstrap.EXPECTED_NAVIGATION_ANCHOR)
	return {
		"activity": activity, "reward_count": int(counts.get("hulk_auxiliary_power_cell", 0)),
		"reward_receipt": record.get("last_receipt", {}),
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"capsule_enabled": not capsule.disabled, "player_velocity": _v(_player.velocity),
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"deceleration": _player.ground_deceleration, "mouse": _player.mouse_sensitivity},
		"physics_ticks": Engine.physics_ticks_per_second, "time_scale": Engine.time_scale,
		"boarding": _v(_ship.get_boarding_position()),
		"station_candidate": str(station_candidate.get_path()) if is_instance_valid(station_candidate) else "",
		"streaming": {
			"loaded": is_instance_valid(cluster) and cluster.is_inside_tree() and not cluster.is_queued_for_deletion(),
			"loaded_instance_id": cluster.get_instance_id() if is_instance_valid(cluster) else 0,
			"loaded_generation": int(loaded_record.get("generation", -1)),
			"generation": int(generations.get(CinderStreamingBootstrap.LOCATION_ID, -1)),
			"loading": loading.has(CinderStreamingBootstrap.LOCATION_ID),
			"load_request_count": int(coordinator.get("_load_request_count")),
			"load_failure_count": int(coordinator.get("_load_failure_count")),
			"unload_count": int(coordinator.get("_unload_count")),
			"presentation": presentation.duplicate(true),
			"distance_m": _ship.global_position.distance_to(anchor),
			"unload_radius_m": CinderStreamingBootstrap.UNLOAD_RADIUS_METERS,
		},
		"home": {
			"berth_id": str(home_berth.get_berth_id()), "berth_instance_id": home_berth.get_instance_id(),
			"approach": _v(_game.world.to_global(Vector3(0, 2, -18))),
			"dock": _v(home_berth.get_dock_transform().origin),
			"dock_forward": _v(-home_berth.get_dock_transform().basis.z),
			"selected_berth_id": str(capture.get("selected_berth_id", &"")),
			"capture": bool(capture.get("assist_capture_accepted", false)),
			"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false))
				and bool(contract.get("reservation_token_bound", false)) and contract.get("berth_id", &"") == home_berth.get_berth_id()
				and int(contract.get("berth_instance_id", 0)) == home_berth.get_instance_id(),
			"landing_abort_reason": str(contract.get("last_abort_reason", &"")),
			"lease": home_occupant == _ship and home_berth.get_reservation_owner() == _ship
				and home_berth.get_reserved_ship_id() == _ship.get_ship_definition().ship_id,
			"occupant_id": home_occupant.get_instance_id() if is_instance_valid(home_occupant) else 0,
			"parked_exact": _ship.global_transform.is_equal_approx(home_berth.get_dock_transform()),
			"grounded": _player.is_on_floor(),
			"supported": is_instance_valid(collider) and _game.world.is_ancestor_of(collider),
			"support_collider": str(_game.world.get_path_to(collider)) if is_instance_valid(collider) and _game.world.is_ancestor_of(collider) else "",
		},
	}


## This route reads only the live walking/door/bunk owners. In particular it
## never requests fleet telemetry, landing contracts or Habitat dressing audits.
func _habitat_loop_observation() -> Dictionary:
	var owner := get_parent()
	var current: bool = is_instance_valid(_game) and _game.is_inside_tree() and not _game.is_queued_for_deletion() \
		and owner.call("get_main") == _game \
		and _ember_node_current(_player) and _game.player == _player \
		and _ember_node_current(_game.world)
	var result := {"mode": "habitat-loop", "frame": Engine.get_physics_frames(), "actors_current": current}
	if not current:
		return result
	var habitat := _game.world.get_node(^"HabitatSpine") as HabitatSpine
	var door := habitat.get_node(^"MainAccess") as StationDoor
	var bunk := habitat.get_node(^"Structure/PressurizedHabitatCorridor/BunkAlcove01/StationBunkInteraction") as StationBunk
	result.actors_current = _ember_node_current(habitat) and _ember_node_current(door) and _ember_node_current(bunk)
	if not bool(result.actors_current):
		return result
	var yaw := _player.get_node(^"%CameraYaw") as Node3D
	var capsule := _player.get_node(^"PlayerCollision") as CollisionShape3D
	var support: Dictionary = {}
	if not _player.is_seated() and not bool(_game.get("_transition_busy")):
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported := _ember_node_current(collider) and _game.world.is_ancestor_of(collider)
	var occupant := bunk.get("_occupant") as Node
	var active_seat := _game.get("_active_station_seat") as StationSeat
	result.merge({
		"phase": GameFlow.Phase.keys()[_game.phase],
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(owner.call("get_loading_screen")),
		"main_id": _game.get_instance_id(), "world_id": _game.world.get_instance_id(),
		"player_id": _player.get_instance_id(), "player": _v(_player.global_position),
		"position": _v(_player.global_position), "spawn": _v(_spawn),
		"walk_forward": _v(-yaw.global_basis.z), "walk_right": _v(yaw.global_basis.x),
		"velocity": _v(_player.velocity), "interaction_origin": _v(_player.get_interaction_origin()),
		"control_enabled": _player.is_control_enabled(), "seated": _player.is_seated(),
		"sleeping": _player.is_sleeping(), "station_seated": _player.is_station_seated(),
		"game_station_seated": bool(_game.get("_station_seated")),
		"transition_busy": bool(_game.get("_transition_busy")),
		"native_interact": Input.is_action_pressed("interact"),
		"mouse_captured": Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"grounded": _player.is_on_floor(), "supported": supported,
		"support_collider": str(collider.get_path()) if supported else "",
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"capsule_enabled": not capsule.disabled,
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"deceleration": _player.ground_deceleration, "mouse": _player.mouse_sensitivity},
		"physics_ticks": Engine.physics_ticks_per_second, "time_scale": Engine.time_scale,
		"door": {"id": door.get_instance_id(), "position": _v(door.global_position),
			"state": door.get("_state"), "open": door.is_open(),
			"candidate": _game.station_interaction_candidate == door},
		"bunk": {"id": bunk.get_instance_id(), "position": _v(bunk.global_position),
			"wake": _v(bunk.get_exit_transform().origin),
			"candidate": _game.station_interaction_candidate == bunk,
			"occupant_id": occupant.get_instance_id() if is_instance_valid(occupant) else 0,
			"reserved": bunk.is_reserved_for(_player), "available": bunk.is_available(),
			"transitioning": bool(bunk.get("_transitioning")),
			"active": active_seat == bunk, "active_seat_id": active_seat.get_instance_id() if is_instance_valid(active_seat) else 0,
			"seated_at_bunk": _player.is_seated_at(bunk.get_seat_anchor())},
		"common_occupied": habitat.contains_room(&"observation-common", _player.global_position),
	}, true)
	return result


## The paused branch deliberately avoids physics/support/fleet queries. UI focus
## and held native keys remain observable without advancing any gameplay owner.
func _habitat_restart_pause_observation() -> Dictionary:
	var focus: Control = get_viewport().gui_get_focus_owner()
	var hud: GameHUD = _game.hud if is_instance_valid(_game) else null
	var page: Control = hud.get("_pause_main_page") as Control if is_instance_valid(hud) else null
	var exit_button: Button = page.find_child("ExitButton", true, false) as Button if is_instance_valid(page) else null
	var bunk: StationBunk = _game.get("_active_station_seat") as StationBunk if is_instance_valid(_game) else null
	return {"mode": "habitat-restart", "paused": true,
		"frame": Engine.get_physics_frames(),
		"main_id": _game.get_instance_id() if is_instance_valid(_game) else 0,
		"rest_retained": _ember_node_current(_player) and _player.is_sleeping()
			and _player.is_station_seated() and _ember_node_current(bunk)
			and bunk == _game.world.get_node_or_null(^"HabitatSpine/Structure/PressurizedHabitatCorridor/BunkAlcove01/StationBunkInteraction")
			and bunk.is_reserved_for(_player) and bunk.get("_occupant") == _player
			and _player.is_seated_at(bunk.get_seat_anchor()),
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE),
			"tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": is_instance_valid(page) and page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_name": str(focus.name) if is_instance_valid(focus) else "",
			"focus_is_exit": is_instance_valid(exit_button) and focus == exit_button,
			"exit_path": str(exit_button.get_path()) if is_instance_valid(exit_button) else "",
			"exit_visible": is_instance_valid(exit_button) and exit_button.is_visible_in_tree(),
			"exit_enabled": is_instance_valid(exit_button) and not exit_button.disabled,
			"exit_text": exit_button.text if is_instance_valid(exit_button) else ""}}


func _habitat_restart_observation() -> Dictionary:
	var result: Dictionary = _habitat_loop_observation()
	result["mode"] = "habitat-restart"
	result["paused"] = false
	if not bool(result.get("actors_current", false)):
		return result
	var store: UserDataStore = _game.get("_runtime_settings_user_data_store") as UserDataStore
	var camera: Camera3D = _player.get_camera()
	var tractor: TowTractor = _game.get_tow_tractor()
	var station: TowTractorDriverStation = tractor.get_driver_station() if _ember_node_current(tractor) else null
	var crew: Node = _game.get("_solo_crew_seat") as Node
	var cabin: Node = _game.get("_cabin_ship") as Node
	result.merge({
		"camera_current": _ember_node_current(camera) and camera.current and _player.get_viewport().get_camera_3d() == camera,
		"piloting": bool(_game.get("_piloting")) or (is_instance_valid(_game.active_ship) and _game.active_ship.is_piloted()), "driving": _game.is_driving_tow_tractor(),
		"crew_claim": is_instance_valid(crew) or is_instance_valid(_game.get("_solo_crew_ship")),
		"cabin_claim": is_instance_valid(cabin) or is_instance_valid(_player.get("_cabin_frame")),
		"recovery_pending": bool(_game.get("_solo_safe_recovery_pending")),
		"save": {"path": ProjectSettings.globalize_path(str(store.get("_path"))) if store != null else "",
			"generation": store.get_generation() if store != null else -1,
			"source": str(store.get_loaded_source()) if store != null else "",
			"context": (_game.get("_solo_safe_recovery_context") as Dictionary).duplicate(true),
			"context_generation": int(_game.get("_solo_safe_recovery_observed_store_generation")),
			"retry_seconds": float(_game.get("_solo_safe_recovery_retry_remaining_seconds"))},
		"tractor": {"current": _ember_node_current(tractor) and _game.is_ancestor_of(tractor)
			and _ember_node_current(station) and station.get_vehicle() == tractor,
			"id": tractor.get_instance_id() if _ember_node_current(tractor) else 0,
			"station_id": station.get_instance_id() if _ember_node_current(station) else 0,
			"station_path": str(station.get_path()) if _ember_node_current(station) else "",
			"position": _v(station.global_position) if _ember_node_current(station) else [],
			"approach": _v(tractor.get_boarding_position()) if _ember_node_current(tractor) else [],
			"candidate": _ember_node_current(station) and _game.station_interaction_candidate == station,
			"available": _ember_node_current(station) and station.is_available(),
			"driven": bool(tractor.get("_driven")) if _ember_node_current(tractor) else false,
			"seated_at_driver": _ember_node_current(tractor) and _player.is_seated_at(tractor.get_driver_seat_anchor())},
	}, true)
	return result


## Narrow live station service/walking/helm reads. No Habitat or fleet audit,
## service simulation mutator, synthetic input or actor placement is involved.
## Serialization only: retain the controller's completed epoch rather than
## assuming this observer runs after Player in the current physics frame.
func _life_completed_motion() -> Dictionary:
	var motion: Dictionary = _player.get_step_up_assist_audit().get("completed_motion", {})
	if motion.is_empty():
		return motion
	motion["start"] = _v(motion.start)
	motion["end"] = _v(motion.end)
	var event: Dictionary = motion.step_up
	if not event.is_empty():
		for key: String in ["start", "landing", "intended", "up", "tick_start", "tick_end"]:
			event[key] = _v(event[key])
		var frame: Transform3D = event.collision_transform
		event["collision_transform"] = [_v(frame.origin), _v(frame.basis.x), _v(frame.basis.y), _v(frame.basis.z)]
		event.bounds["movement_up"] = _v(event.bounds.movement_up)
	return motion


func _life_observation() -> Dictionary:
	var ship_path: NodePath = _life_config.ship
	var activity_path: NodePath = _life_config.activity
	var owner := get_parent()
	var current: bool = is_instance_valid(_game) and _game.is_inside_tree() and not _game.is_queued_for_deletion() \
		and owner.call("get_main") == _game and _ember_node_current(_player) \
		and _game.player == _player and _ember_node_current(_game.world) \
		and _ember_node_current(_ship) and _game.get_node_or_null(ship_path) == _ship
	var result := {"mode": _life_mode, "frame": Engine.get_physics_frames(), "actors_current": current}
	if not current:
		return result
	var activity := _game.world.get_node_or_null(activity_path) as StationOperationsActivity
	result.actors_current = _ember_node_current(activity)
	if not bool(result.actors_current):
		return result
	var yaw := _player.get_node(^"%CameraYaw") as Node3D
	var capsule := _player.get_node(^"PlayerCollision") as CollisionShape3D
	var shape := capsule.shape as CapsuleShape3D
	if shape == null:
		result.actors_current = false
		return result
	var support: Dictionary = {}
	if not _player.is_seated() and not bool(_game.get("_transition_busy")):
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported := _ember_node_current(collider) and _game.world.is_ancestor_of(collider)
	var source := _ship.get("_default_local_command_source") as LocalShipInputSource
	var pilot_seat := _ship.get("_pilot_seat_anchor") as Node3D
	var movers: Array = []
	# Actual transform owners, not clock-derived expected poses or summary data.
	var live_movers: Array = []
	for property_name: String in _life_config.movers:
		live_movers.append(activity.get(property_name))
	if bool(_life_config.drones):
		live_movers.append_array(activity.get("_drone_roots") as Array)
	for candidate: Variant in live_movers:
		var mover := candidate as Node3D
		if not _ember_node_current(mover) or not activity.is_ancestor_of(mover):
			result.actors_current = false
			return result
		var drawn: Array = []
		for mesh: MeshInstance3D in mover.find_children("*", "MeshInstance3D", true, false):
			if mesh.mesh != null and mesh.is_visible_in_tree():
				drawn.append(mesh.get_instance_id())
		var pose := mover.global_transform
		movers.append({"id": mover.get_instance_id(), "path": str(activity.get_path_to(mover)),
			"visible": mover.is_visible_in_tree(), "drawn_mesh_ids": drawn,
			"pose": [_v(pose.origin), _v(pose.basis.x), _v(pose.basis.y), _v(pose.basis.z)]})
	var station_candidate: Dictionary = {}
	if is_instance_valid(_game.station_interaction_candidate):
		station_candidate = {"position": _v(_game.station_interaction_candidate.global_position),
			"path": str(_game.station_interaction_candidate.get_path())}
	var default_controls := not _player.is_remote_driven()
	for action: StringName in [&"move_left", &"move_right", &"move_forward", &"move_back", &"sprint_boost", &"interact"]:
		var authored: Dictionary = ProjectSettings.get_setting("input/" + str(action), {})
		var expected: Array = []
		for event: InputEvent in authored.get("events", []):
			expected.append(event.as_text())
		var actual: Array = []
		for event: InputEvent in InputMap.action_get_events(action):
			actual.append(event.as_text())
		default_controls = default_controls and expected == actual \
			and is_equal_approx(InputMap.action_get_deadzone(action), float(authored.get("deadzone", -1.0)))
	result.merge({"phase": GameFlow.Phase.keys()[_game.phase],
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(owner.call("get_loading_screen")),
		"main_id": _game.get_instance_id(), "world_id": _game.world.get_instance_id(),
		"player_id": _player.get_instance_id(), "ship_id": _ship.get_instance_id(),
		"completed_motion": _life_completed_motion(),
		"player": _v(_player.global_position), "position": _v(_player.global_position), "spawn": _v(_spawn),
		"walk_forward": _v(-yaw.global_basis.z), "walk_right": _v(yaw.global_basis.x),
		"velocity": _v(_player.velocity), "walk_offset": _v(_ship.get_boarding_position() - _player.get_interaction_origin()),
		"candidate": _game.boarding_candidate == _ship, "station_candidate": station_candidate,
		"control_enabled": _player.is_control_enabled(), "seated": _player.is_seated(),
		"sleeping": _player.is_sleeping(), "station_seated": _player.is_station_seated(),
		"game_station_seated": bool(_game.get("_station_seated")), "transition_busy": bool(_game.get("_transition_busy")),
		"native_interact": Input.is_action_pressed("interact"), "mouse_captured": Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"grounded": _player.is_on_floor(), "supported": supported, "support_collider": str(collider.get_path()) if supported else "",
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"capsule_enabled": not capsule.disabled, "capsule_geometry": [shape.radius, shape.height],
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"acceleration": _player.ground_acceleration, "deceleration": _player.ground_deceleration,
			"air_acceleration": _player.air_acceleration, "jump": _player.jump_velocity,
			"gravity": _player.gravity_multiplier, "terminal": _player.terminal_velocity,
			"facing": _player.facing_speed, "mouse": _player.mouse_sensitivity, "invert_y": _player.invert_mouse_y},
		"default_controls": default_controls, "physics_ticks": Engine.physics_ticks_per_second, "time_scale": Engine.time_scale,
		"default_sampler": is_instance_valid(source) and _ship.get("_command_source") == source and source.get_input_provider() == null,
		"tuning_unchanged": _sortie_tuning() == _tuning, "ship_tuning": _tuning,
		"piloted": _ship.is_piloted(), "remote_piloted": _ship.is_remote_piloted(),
		"active_ship": _game.get_active_ship() == _ship, "seated_at_pilot": _ember_node_current(pilot_seat) and _player.is_seated_at(pilot_seat),
		"service": {"id": activity.get_instance_id(), "clock": activity.get_activity_time(),
			"enabled": activity.is_activity_enabled(), "advancing": activity.is_activity_advancing(),
			"processing": activity.is_processing(), "visible": activity.is_visible_in_tree(), "movers": movers}}, true)
	if bool(_life_config.bounded):
		var berth := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
		result.merge({"ship_name": str(_ship.name), "ship_definition_id": str(_ship.get_ship_definition().ship_id),
			"boarding": _v(_ship.get_boarding_position()),
			"engine": str(_ship.get("_engine_state")),
			"parked_exact": _ship.global_transform.is_equal_approx(_parked),
			"home_berth_id": str(_ship.get_home_berth_id()),
			"home_berth_instance_id": berth.get_instance_id() if _ember_node_current(berth) else 0,
			"home_lease": _ember_node_current(berth) and berth.get_occupant() == _ship
				and berth.get_reservation_owner() == _ship
				and StringName(berth.get("_reserved_ship_id")) == _ship.get_ship_definition().ship_id})
		result.service.merge({"profile": str(activity.get_activity_profile_id()),
			"path": str(activity_path), "origin": _v(activity.global_position)})
	if _life_config.has("door"):
		var door_path: NodePath = _life_config.door
		var door := _game.world.get_node_or_null(door_path) as StationDoor
		if not _ember_node_current(door):
			result.actors_current = false
			return result
		result["door"] = {"id": door.get_instance_id(), "path": str(door_path),
			"position": _v(door.global_position), "state": door.get_state(),
			"open": door.is_open(), "blocked": door.is_portal_blocked(),
			"locked": door.locked, "candidate": _game.station_interaction_candidate == door}
		result.service["seed"] = activity.variation_seed
	return result


## Independent ordinary Arrow lifecycle; every physics receipt is observational.
## In particular, never reconcile leases or ask a getter to create input/seat owners.
## Reuse the ordinary Arrow body/home/UI observation; add only this live contract.
func _heavy_breach_observation() -> Dictionary:
	if get_tree().paused:
		_arrow_sequence += 1
		var pause: Dictionary = _habitat_restart_pause_observation()
		pause.merge({"mode": "heavy-breach", "sequence": _arrow_sequence, "pid": OS.get_process_id()}, true)
		pause["recovery"] = _heavy_recovery_observation()
		return pause
	var result: Dictionary = _arrow_observation()
	result["mode"] = "heavy-breach"
	if not bool(result.get("actors_current", false)):
		return result
	result["recovery"] = _heavy_recovery_observation()
	var board: HeavyBreachActivityBoard = _game.world.get_heavy_breach_activity_board() as HeavyBreachActivityBoard
	var objective: Node3D = _game.world.get_heavy_breach_protected_objective()
	var director: EncounterScenarioDirector = _game.get_node_or_null(^"EncounterScenarios") as EncounterScenarioDirector
	var picket: StandoffPicketOpponent = _game.get_node_or_null(^"StandoffPicket") as StandoffPicketOpponent
	var shape: CollisionShape3D = picket.get_node_or_null(^"SpineCollision") as CollisionShape3D if _ember_node_current(picket) else null
	if not _ember_node_current(board) or not _ember_node_current(objective) or not _ember_node_current(director) 			or not _ember_node_current(picket) or not _ember_node_current(shape):
		result.actors_current = false
		return result
	var source: LocalShipInputSource = _ship.get("_default_local_command_source") as LocalShipInputSource
	var command: ShipCommand = _ship.get_last_ship_command()
	var store: UserDataStore = _game.get("_runtime_settings_user_data_store") as UserDataStore
	var rewards: Dictionary = _game.get_activity_reward_report()
	var authority: Dictionary = rewards.get("authority", {}) as Dictionary
	var actual_shot: Dictionary = _game.get_last_player_shot_result()
	var collider: Object = actual_shot.get("collider")
	var position: Vector3 = actual_shot.get("position", Vector3.INF)
	(result.shot as Dictionary).merge({"impact": _v(position), "collider": {
		"id": collider.get_instance_id() if is_instance_valid(collider) else 0,
		"path": str((collider as Node).get_path()) if collider is Node else ""}}, true)
	var offset: Vector3 = board.global_position - _player.get_interaction_origin()
	result.merge({"completed_motion": _life_completed_motion(),
		"station_seated": _player.is_station_seated(), "game_station_seated": bool(_game.get("_station_seated")),
		"sleeping": _player.is_sleeping(), "command_fire": command.fire if command != null else false,
		"command_thrust": command.throttle if command != null else 0.0,
		"command_stream": command.stream_id if command != null else -1,
		"command_sequence": command.sequence if command != null else -1,
		"input_stream": source.get_stream_id(), "source_enabled": source.is_enabled_owner(),
		"application_focused": bool(source.get("_application_focused")),
		"weapon": _game.combat_authority.get_weapon_profile(_ship, &"arrow_precision_recon_emitter"),
		"weapon_source": _game.combat_authority.get_source_id(_ship),
		"target": {"id": picket.get_instance_id(), "source_id": _game.combat_authority.get_source_id(picket),
			"position": _v(picket.global_position), "aim": _v(shape.global_position),
			"shape_id": shape.get_instance_id(), "health": picket.get_health(),
			"maximum_health": picket.get_maximum_health(), "active": picket.is_active(),
			"destroyed": picket.get_health() <= 0.0, "generation": int(picket.get("_activation_generation")),
			"charge_target_id": int(picket.get("_lance_charge_target_instance_id")),
			"charge_dispatch_generation": int(picket.get("_lance_charge_dispatch_generation")),
			"charge": float(picket.get("_telegraph_remaining")) > 0.0 and bool(picket.get("_lance_charge_armed"))},
		"breach": {"board_id": board.get_instance_id(), "director_id": director.get_instance_id(),
			"objective_id": objective.get_instance_id(), "objective_position": _v(objective.global_position),
			"receipt": director.get_heavy_breach_receipt(), "board": board.get_snapshot(),
			"candidate": _game.station_interaction_candidate == board,
			"position": _v(board.global_position), "distance": offset.length(),
			"facing": _player.get_interaction_direction().dot(offset.normalized()),
			"prompt": board.get_interaction_prompt(), "available": board.get_interaction_snapshot(_player),
			"last_result": board.get_last_result()},
		"settlement": {"record": (authority.get("record", {}) as Dictionary).duplicate(true),
			"store": {"path": ProjectSettings.globalize_path(str(store.get("_path"))),
				"source": str(store.get_loaded_source()), "generation": store.get_generation()}}}, true)
	result["fire_gate"] = _heavy_breach_fire_gate(picket)
	return result


## Detached reads of the production startup/repair owners and actual focused UI.
## Never inspect/prepare/commit repair or manufacture the HUD's opaque token here.
func _heavy_recovery_observation() -> Dictionary:
	var hud: GameHUD = _game.hud
	var focus: Control = get_viewport().gui_get_focus_owner()
	var main_page: Control = hud.get("_pause_main_page") as Control
	var settings_page: Control = hud.get("_settings_page") as Control
	var open_button: Button = main_page.find_child("SettingsOpenButton", true, false) as Button
	var confirm: Button = hud.get("_settings_repair_confirm_button") as Button
	var status: Label = hud.get("_settings_status_label") as Label
	var save: Button = settings_page.find_child("SettingsSaveButton", true, false) as Button
	var reset: Button = settings_page.find_child("SettingsResetButton", true, false) as Button
	var reset_confirmation: Control = hud.get("_settings_reset_confirmation") as Control
	var reset_confirm: Button = reset_confirmation.find_child("ConfirmSettingsResetButton", true, false) as Button
	var store: UserDataStore = _game.get("_runtime_settings_user_data_store") as UserDataStore
	return {"store": {"path": ProjectSettings.globalize_path(str(store.get("_path"))),
		"source": str(store.get_loaded_source()), "generation": store.get_generation(), "snapshot": store.get_snapshot()},
		"load": (_game.get("_runtime_settings_load_status") as Dictionary).duplicate(true),
		"quarantine": store.get_recovery_receipt(),
		"session": _game.get_session_diagnostics_snapshot(),
		"safe_start": _game.get_safe_start_recovery_report(),
		"repair": _game.get_runtime_settings_repair_report(),
		"persistence": _game.get_runtime_settings_persistence_report(),
		"settings": (_game.runtime_settings.to_user_data_payload().get("values", {}) as Dictionary).duplicate(true),
		"ui": {"main_visible": main_page.is_visible_in_tree(),
			"settings_visible": settings_page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_name": str(focus.name) if is_instance_valid(focus) else "",
			"focus_visible": is_instance_valid(focus) and focus.is_visible_in_tree(),
			"focus_enabled": focus is BaseButton and not (focus as BaseButton).disabled,
			"focus_is_settings_open": focus == open_button,
			"open_path": str(open_button.get_path()), "open_visible": open_button.is_visible_in_tree(),
			"open_enabled": not open_button.disabled, "open_text": open_button.text,
			"focus_is_repair_confirm": focus == confirm,
			"confirm_path": str(confirm.get_path()), "confirm_visible": confirm.is_visible_in_tree(),
			"confirm_enabled": not confirm.disabled, "confirm_text": confirm.text,
			"confirmation_available": bool(hud.get_runtime_settings_repair_presentation().get("confirmation_available", false)),
			"settings_dirty": hud.has_unsaved_settings(),
			"focus_is_save": focus == save, "save_path": str(save.get_path()),
			"save_visible": save.is_visible_in_tree(), "save_enabled": not save.disabled, "save_text": save.text,
			"focus_is_reset": focus == reset, "reset_path": str(reset.get_path()),
			"reset_visible": reset.is_visible_in_tree(), "reset_enabled": not reset.disabled, "reset_text": reset.text,
			"reset_confirmation_visible": reset_confirmation.is_visible_in_tree(),
			"focus_is_reset_confirm": focus == reset_confirm, "reset_confirm_path": str(reset_confirm.get_path()),
			"reset_confirm_visible": reset_confirm.is_visible_in_tree(), "reset_confirm_enabled": not reset_confirm.disabled,
			"reset_confirm_text": reset_confirm.text,
			"status_visible": status.is_visible_in_tree(), "status_text": status.text}}


## Actual current camera/next-muzzle first contacts, never a submitted shot.
func _heavy_breach_fire_gate(picket: StandoffPicketOpponent) -> Dictionary:
	var camera: Camera3D = _ship.get_camera()
	var muzzle: Marker3D = _ship.get("_muzzle_left") as Marker3D if bool(_ship.get("_fire_from_left")) else _ship.get("_muzzle_right") as Marker3D
	var gate: Dictionary = {"frame": Engine.get_physics_frames(), "ship_id": _ship.get_instance_id(),
		"target_id": picket.get_instance_id(), "clear": false, "weapon": _ship.get_weapon_fire_status()}
	if not _ember_node_current(camera) or not _ember_node_current(muzzle):
		return gate
	var origin: Vector3 = camera.global_position
	var direction: Vector3 = camera.project_ray_normal(camera.get_viewport().get_visible_rect().size * 0.5).normalized()
	var endpoint: Vector3 = origin + direction * float(_ship.call("_get_weapon_targeting_distance"))
	var space: PhysicsDirectSpaceState3D = _ship.get_world_3d().direct_space_state
	var camera_ray := PhysicsRayQueryParameters3D.create(origin, endpoint, HeroShip.WEAPON_AIM_MASK, [_ship.get_rid()])
	camera_ray.collide_with_areas = true
	camera_ray.hit_from_inside = false
	var camera_hit: Dictionary = space.intersect_ray(camera_ray)
	var convergence: Vector3 = camera_hit.get("position", endpoint)
	var resolver: CombatResolver = _game.combat_authority.get_resolver()
	var exclusions: Array[RID] = resolver.call("_collect_source_exclusions", _ship)
	var profile: Dictionary = _game.combat_authority.get_weapon_profile(_ship, &"arrow_precision_recon_emitter")
	var muzzle_ray := PhysicsRayQueryParameters3D.create(muzzle.global_position,
		muzzle.global_position + (convergence - muzzle.global_position).normalized() * float(profile.get("range", 0.0)),
		PhysicsLayers.HITSCAN_QUERY_MASK, exclusions)
	muzzle_ray.collide_with_areas = true
	muzzle_ray.hit_from_inside = true
	var muzzle_hit: Dictionary = space.intersect_ray(muzzle_ray)
	var camera_body: Node = camera_hit.get("collider") as Node
	var muzzle_body: Node = muzzle_hit.get("collider") as Node
	gate.merge({"clear": (camera_body == picket or (_ember_node_current(camera_body) and picket.is_ancestor_of(camera_body)))
		and (muzzle_body == picket or (_ember_node_current(muzzle_body) and picket.is_ancestor_of(muzzle_body))),
		"camera_collider": str(camera_body.get_path()) if _ember_node_current(camera_body) else "",
		"muzzle_collider": str(muzzle_body.get_path()) if _ember_node_current(muzzle_body) else ""}, true)
	return gate


## The accepted LIFE-ARM admission and this live Zenith share the same actors.
## All flight, source, target, landing and persistence fields are detached reads.
func _zenith_observation(handback: bool = false) -> Dictionary:
	var result := _arrow_observation(false, true, null, not handback)
	result["mode"] = "zenith-return-reuse"
	if not bool(result.get("actors_current", false)):
		return result
	var berth := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
	var dock := berth.get_dock_transform()
	var source := _ship.get("_default_local_command_source") as LocalShipInputSource
	var command := _ship.get_last_ship_command()
	var store := _game.get("_runtime_settings_user_data_store") as UserDataStore
	var endpoints: Dictionary = {}
	for spec: Array in [["clear", Vector3(0, 0, -20)], ["climb", Vector3(0, 20, -38)],
		["lane", Vector3(0, 20, -78)], ["wing_port", Vector3(-7.2, -1.08, 3.9)],
		["wing_clear", Vector3(-1.6, -1.08, 5.9)], ["reapproach", Vector3(-3.8, -1.08, 4.9)]]:
		endpoints[spec[0]] = _v(dock * (spec[1] as Vector3))
	result.merge({"admission": _life_observation(), "endpoints": endpoints,
		"input_stream": source.get_stream_id(), "source_enabled": source.is_enabled_owner(),
		"application_focused": bool(source.get("_application_focused")),
		"command": command.to_dictionary() if command != null else {},
		"camera_view": str(_ship.get_camera_view()),
		"chase_camera_id": (_ship.get("_camera") as Camera3D).get_instance_id(),
		"cockpit_camera_id": (_ship.get("_cockpit_camera") as Camera3D).get_instance_id(),
		"native_control": {"boost": Input.is_action_pressed("sprint_boost"),
			"roll": Input.is_action_pressed("roll_left"), "brake": Input.is_action_pressed("brake"),
			"hover": Input.is_action_pressed("hover"), "camera": Input.is_action_pressed("toggle_ship_camera_view")},
		"landing": {"active": _ship.is_landing_active(),
			"elapsed": float(_ship.get("_landing_elapsed")),
			"timeout_seconds": float(_ship.get("_landing_timeout_seconds")),
			"stall_elapsed": float(_ship.get("_landing_stall_elapsed")),
			"stall_timeout_seconds": HeroShip.LANDING_STALL_TIMEOUT_SECONDS,
			"last_abort_reason": str(_ship.get("_landing_last_abort_reason"))},
		"weapon_source": _game.combat_authority.get_source_id(_ship),
		"weapon": _game.combat_authority.get_weapon_profile(_ship, &"zenith_interceptor_repeater"),
		"save": {"path": ProjectSettings.globalize_path(str(store.get("_path"))),
			"source": str(store.get_loaded_source()), "generation": store.get_generation(),
			"payload": store.get_snapshot()}}, true)
	return result


## Detached current Zenith/Torrent facts; _ship always retains the original Zenith.
func _zenith_handback_observation() -> Dictionary:
	_handback_sequence += 1
	var result: Dictionary = _zenith_observation(true)
	result["mode"] = "zenith-torrent-handback"
	result["sequence"] = _handback_sequence
	if not bool(result.get("actors_current", false)):
		return result
	var initial: Dictionary = _handoff_initial[str(_handback_torrent.get_ship_id())]
	var torrent: Dictionary = _basic_sortie_observation(_handback_torrent,
		initial.pose as Transform3D, initial.tuning as Dictionary)
	var current: Dictionary = _arrow_observation(true, false, _handback_torrent)
	current["player_velocity"] = current.get("velocity", [])
	current.erase("velocity")
	torrent.merge(current, true)
	torrent["guided_return_authorized"] = bool(_game.get("_guided_return_ready_for_completion"))
	torrent["landing"] = {"active": _handback_torrent.is_landing_active(),
		"elapsed": float(_handback_torrent.get("_landing_elapsed")),
		"timeout_seconds": float(_handback_torrent.get("_landing_timeout_seconds")),
		"stall_elapsed": float(_handback_torrent.get("_landing_stall_elapsed")),
		"stall_timeout_seconds": HeroShip.LANDING_STALL_TIMEOUT_SECONDS,
		"last_abort_reason": str(_handback_torrent.get("_landing_last_abort_reason"))}
	result["torrent"] = torrent
	result["handoff"] = _handoff_observation()
	return result


func _arrow_observation(torrent: bool = false, zenith: bool = false,
		detached_craft: HeroShip = null, include_target: bool = true) -> Dictionary:
	var craft: HeroShip = detached_craft if detached_craft != null else _ship
	var initial: Dictionary = _handoff_initial.get(str(craft.get_ship_id()), {})
	var parked: Transform3D = initial.get("pose", _parked)
	var tuning: Dictionary = initial.get("tuning", _tuning)
	_arrow_sequence += 1
	var owner := get_parent()
	var current: bool = is_instance_valid(_game) and _game.is_inside_tree() and not _game.is_queued_for_deletion() \
		and owner.call("get_main") == _game \
		and _ember_node_current(_player) and _game.player == _player \
		and _ember_node_current(_game.world) and _ember_node_current(craft) \
		and _game.get_node_or_null(^"HalyardCrewTransport" if _aurora_outbound else (^"ZenithInterceptor" if zenith else (^"TorrentInterceptor" if torrent else ^"ArrowReconShip"))) == craft
	var result := {"mode": ("torrent-arrow-handoff" if _torrent_handoff else ("torrent-damaged-return" if _torrent_damaged else "torrent-return-reuse")) if torrent else "arrow-return-reuse", "sequence": _arrow_sequence,
		"pid": OS.get_process_id(), "frame": Engine.get_physics_frames(), "actors_current": current}
	if not current:
		return result
	if craft is ArrowReconShip:
		# Passive actual viewport-camera/root facts only. Existing journey inputs
		# and distance thresholds are unchanged; no ordinary LOD pass is inferred.
		result["whole_craft_lod"] = (craft as ArrowReconShip).get_whole_craft_lod_observation()
	var berth := (_game.world.get_berth_node(craft.get_home_berth_id()) if torrent or zenith else _game.world.get_node_or_null(^"ArrowReconBerth")) as ShipBerth
	var capsule := _player.get_node_or_null(^"PlayerCollision") as CollisionShape3D
	var shape := capsule.shape as CapsuleShape3D if is_instance_valid(capsule) else null
	var seat := craft.get("_pilot_seat_anchor") as Node3D
	var area := craft.get_node_or_null(^"ShipBoardingArea") as ShipBoardingArea
	var source := craft.get("_default_local_command_source") as LocalShipInputSource
	if not _ember_node_current(berth) or shape == null or not _ember_node_current(seat) \
			or not _ember_node_current(area) or not _ember_node_current(source):
		result.actors_current = false
		return result
	if not torrent and include_target:
		var target := _game.world.get_node_or_null(^"ExteriorTargetRange/TargetDrone01") as Node3D
		var adapter := target.get_node_or_null(^"AuthoritativeDamageable") as RangeTargetDamageableAdapter if is_instance_valid(target) else null
		var camera := craft.get_camera()
		if not _ember_node_current(target) or not _ember_node_current(adapter) or not _ember_node_current(camera):
			result.actors_current = false
			return result
		# Only detached, scalar/vector facts cross the JSON boundary. These getters
		# copy retained results; no sequence ledger or combat authority is advanced.
		var shot := _game.get_last_player_shot_result()
		var request := shot.get("request") as ShotRequest
		var shot_source := shot.get("source_entity") as Node
		var shot_target := shot.get("target_entity") as Node
		var shot_adapter := shot.get("damageable") as Node
		var context := adapter.get_last_hit_context()
		var hit_source := context.get("source", {}) as Dictionary
		var hit_entity := hit_source.get("source_entity") as Node
		var shot_facts := {"present": request != null,
			"accepted": bool(shot.get("accepted", false)), "resolved": bool(shot.get("resolved", false)),
			"hit": bool(shot.get("hit", false)), "damaged": bool(shot.get("damaged", false)),
			"status": str(shot.get("status", &"")), "destroyed": bool(shot.get("destroyed", false)),
			"source_id": int(shot.get("source_id", 0)),
			"source_entity_id": shot_source.get_instance_id() if is_instance_valid(shot_source) else 0,
			"target_entity_id": shot_target.get_instance_id() if is_instance_valid(shot_target) else 0,
			"damageable_id": shot_adapter.get_instance_id() if is_instance_valid(shot_adapter) else 0,
			"applied_damage": float(shot.get("applied_damage", 0.0)),
			"remaining_health": float(shot.get("remaining_health", -1.0)),
			"damage_result": (shot.get("damage_result", {}) as Dictionary).duplicate(true), "request": {}}
		if request != null:
			shot_facts.request = {"source_id": request.source_id,
				"source_entity_id": request.source_entity.get_instance_id() if is_instance_valid(request.source_entity) else 0,
				"weapon_id": str(request.weapon_id), "sequence": request.sequence,
				"presentation_receipt_id": request.presentation_receipt_id,
				"origin": _v(request.origin), "direction": _v(request.direction),
				"range": request.range, "damage": request.damage}
		result.merge({"target_instance_id": target.get_instance_id(), "target_adapter_id": adapter.get_instance_id(),
			"camera_id": camera.get_instance_id(), "camera": _v(camera.global_position),
			"camera_right": _v(camera.global_basis.x), "camera_up": _v(camera.global_basis.y),
			"camera_back": _v(camera.global_basis.z), "right": _v(craft.global_basis.x), "up": _v(craft.global_basis.y),
			"ship_invert_y": craft.invert_mouse_y, "shot": shot_facts,
			"target": {"name": str(target.name), "target_id": str(target.get_meta("target_id", &"")),
				"base_position": _v(target.get_meta("base_position", Vector3.INF)), "position": _v(target.global_position),
				"health": adapter.get_health(), "maximum_health": adapter.get_maximum_health(),
				"destroyed": bool(target.get_meta("destroyed", false)), "components": adapter.get_component_snapshot(),
				"hit_source": {"source_id": int(hit_source.get("source_id", 0)),
					"source_entity_id": hit_entity.get_instance_id() if is_instance_valid(hit_entity) else 0,
					"weapon_id": str(hit_source.get("weapon_id", &"")), "sequence": int(hit_source.get("sequence", -1)),
					"presentation_receipt_id": int(hit_source.get("presentation_receipt_id", -1))}}}, true)
	if not include_target:
		var camera: Camera3D = craft.get_camera()
		if not _ember_node_current(camera):
			result.actors_current = false
			return result
		result.merge({"camera_id": camera.get_instance_id(), "camera": _v(camera.global_position),
			"camera_right": _v(camera.global_basis.x), "camera_up": _v(camera.global_basis.y),
			"camera_back": _v(camera.global_basis.z), "right": _v(craft.global_basis.x),
			"up": _v(craft.global_basis.y), "ship_invert_y": craft.invert_mouse_y})
	var yaw := _player.get_node(^"%CameraYaw") as Node3D
	var support: Dictionary = {}
	if not _player.is_seated() and not bool(_game.get("_transition_busy")):
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid(), craft.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported := _ember_node_current(collider) and _game.world.is_ancestor_of(collider)
	var occupant := berth.get_occupant()
	var reservation_owner := berth.get_reservation_owner()
	var token := StringName(berth.get("_reservation_token"))
	var reserved_id := StringName(berth.get("_reserved_ship_id"))
	var contract := craft.get("_landing_contract") as Dictionary
	var token_bound := token != &"" and token == StringName(craft.get("_landing_reservation_token")) \
		and reserved_id == StringName(craft.get("_landing_reserved_ship_id")) \
		and reservation_owner == craft and (occupant == null or occupant == craft)
	# This preview is explicitly non-mutating; the contract itself is retained data.
	var capture: Dictionary = _game.world.get_landing_assist_report(craft, craft.get_home_berth_id())
	var default_controls := not _player.is_remote_driven()
	for action: StringName in [&"move_left", &"move_right", &"move_forward", &"move_back", &"sprint_boost", &"interact", &"landing_assist", &"brake", &"hover", &"fire", &"pitch_up", &"pitch_down", &"roll_left", &"roll_right"]:
		var authored: Dictionary = ProjectSettings.get_setting("input/" + str(action), {})
		var expected: Array = []
		var actual: Array = []
		for event: InputEvent in authored.get("events", []):
			expected.append(event.as_text())
		for event: InputEvent in InputMap.action_get_events(action):
			actual.append(event.as_text())
		default_controls = default_controls and expected == actual \
			and is_equal_approx(InputMap.action_get_deadzone(action), float(authored.get("deadzone", -1.0)))
	if zenith:
		var camera_action: StringName = &"toggle_ship_camera_view"
		var authored_camera: Dictionary = ProjectSettings.get_setting("input/" + str(camera_action), {})
		var expected_camera: Array = []
		var actual_camera: Array = []
		for event: InputEvent in authored_camera.get("events", []):
			expected_camera.append(event.as_text())
		for event: InputEvent in InputMap.action_get_events(camera_action):
			actual_camera.append(event.as_text())
		default_controls = default_controls and expected_camera == actual_camera \
			and is_equal_approx(InputMap.action_get_deadzone(camera_action), float(authored_camera.get("deadzone", -1.0)))
	var focus: Control = get_viewport().gui_get_focus_owner()
	var page := _game.hud.get("_pause_main_page") as Control
	var exit_button := page.find_child("ExitButton", true, false) as Button if is_instance_valid(page) else null
	result.merge({"phase": GameFlow.Phase.keys()[_game.phase], "paused": get_tree().paused,
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(owner.call("get_loading_screen")),
		"main_id": _game.get_instance_id(), "world_id": _game.world.get_instance_id(),
		"player_id": _player.get_instance_id(), "ship_id": craft.get_instance_id(),
		"berth_id": berth.get_instance_id(), "source_id": source.get_instance_id(), "seat_id": seat.get_instance_id(),
		"definition_id": str(craft.get_ship_id()), "home_id": str(craft.get_home_berth_id()),
		"capsule_id": capsule.get_instance_id(), "shape_id": shape.get_instance_id(),
		"capsule_geometry": [shape.radius, shape.height], "capsule_enabled": not capsule.disabled,
		"player": _v(_player.global_position), "spawn": _v(_spawn), "velocity": _v(_player.velocity),
		"walk_forward": _v(-yaw.global_basis.z), "walk_right": _v(yaw.global_basis.x),
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed,
			"acceleration": _player.ground_acceleration, "deceleration": _player.ground_deceleration,
			"air_acceleration": _player.air_acceleration, "jump": _player.jump_velocity,
			"gravity": _player.gravity_multiplier, "terminal": _player.terminal_velocity,
			"facing": _player.facing_speed, "mouse": _player.mouse_sensitivity, "invert_y": _player.invert_mouse_y},
		"physics_ticks": Engine.physics_ticks_per_second, "time_scale": Engine.time_scale,
		"default_controls": default_controls, "default_sampler": craft.get("_command_source") == source and source.get_input_provider() == null,
		"ship_tuning": tuning, "tuning_unchanged": _craft_tuning(craft) == tuning,
		"control_enabled": _player.is_control_enabled(), "seated": _player.is_seated(),
		"seated_at_pilot": _player.is_seated_at(seat), "player_camera": _player.get_camera().current,
		"piloted": craft.is_piloted(), "remote_piloted": craft.is_remote_piloted(),
		"active_ship": _game.get_active_ship() == craft, "ship_camera": craft.get_camera().current,
		"transition_busy": bool(_game.get("_transition_busy")), "mouse_captured": Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"grounded": _player.is_on_floor(), "supported": supported,
		"support_collider": str(collider.get_path()) if supported else "",
		"native_interact": Input.is_action_pressed("interact"), "native_landing": Input.is_action_pressed("landing_assist"),
		"native_thrust": Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back"),
		"native_fire": Input.is_action_pressed("fire"), "flight_demand": craft.has_manual_flight_intent(),
		"candidate": _game.boarding_candidate == craft, "station_candidate": is_instance_valid(_game.station_interaction_candidate),
		"boarding_distance": _player.get_interaction_origin().distance_to(craft.get_boarding_position()),
		"reboard_blocked": _game.get("_reboard_blocked_ship") == craft,
		"boarding_reserved": bool(area.get("_has_reservation")) and area.get("_reservation_token") == _player,
		"boarding_confirmation": _game.get_boarding_confirmation_presentation_report(),
		"boarding": _v(craft.get_boarding_position()), "exit": _v(craft.get_exit_transform().origin),
		"position": _v(craft.global_position), "parked": _v(parked.origin),
		"ship_velocity": _v(craft.velocity), "back": _v(craft.global_basis.z),
		"engine": str(craft.get("_engine_state")), "landed": bool(craft.get("_landed")),
		"destroyed": craft.is_destroyed(), "hull": float(craft.get("_hull")),
		"landing_active": craft.is_landing_active(), "capture": bool(capture.get("assist_capture_accepted", false)),
		"capture_position": _v(berth.get_assist_capture_transform().origin),
		"parked_exact": craft.global_transform.is_equal_approx(berth.get_dock_transform()),
		"lease": occupant == craft and reservation_owner == craft and token != &"" and reserved_id == craft.get_ship_id(),
		"lease_free": occupant == null and reservation_owner == null and token == &"" and reserved_id == &"",
		"lease_token": str(token),
		"contract": bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) \
			and token_bound and StringName(craft.get("_landing_berth_id")) == berth.get_berth_id() \
			and int(craft.get("_landing_berth_instance_id")) == berth.get_instance_id(),
		"guided_complete": _game.is_guided_activity_complete(),
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE),
			"tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": is_instance_valid(page) and page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "",
			"focus_is_exit": is_instance_valid(exit_button) and focus == exit_button,
			"exit_path": str(exit_button.get_path()) if is_instance_valid(exit_button) else "",
			"exit_visible": is_instance_valid(exit_button) and exit_button.is_visible_in_tree(),
			"exit_enabled": is_instance_valid(exit_button) and not exit_button.disabled,
			"exit_text": exit_button.text if is_instance_valid(exit_button) else ""}}, true)
	return result


## Read-only contact observation. Hauler support uses the actual capsule and
## authored floor snap, so a ramp end face cannot hide a simultaneous floor.
static func query_cinder_supply_support(player: CharacterBody3D, ship: PhysicsBody3D, hauler: bool) -> Dictionary:
	if hauler:
		var contact := KinematicCollision3D.new()
		if not player.test_move(player.global_transform, -player.up_direction * player.floor_snap_length,
			contact, player.safe_margin, true, 4):
			return {}
		for index in range(contact.get_collision_count()):
			var body := contact.get_collider(index) as PhysicsBody3D
			var normal := contact.get_normal(index)
			if is_instance_valid(body) and body.is_inside_tree() and not body.is_queued_for_deletion() \
				and (body.collision_layer & (PhysicsLayers.WORLD | PhysicsLayers.SHIP)) != 0 \
				and normal.dot(player.up_direction) >= cos(player.floor_max_angle):
				return {"collider": body, "normal": normal, "position": contact.get_position(index),
					"shape": contact.get_collider_shape_index(index), "rid": contact.get_collider_rid(index)}
		return {}
	var ray := PhysicsRayQueryParameters3D.create(player.global_position + Vector3.UP * 0.2,
		player.global_position - Vector3.UP * 0.4, PhysicsLayers.WORLD, [player.get_rid(), ship.get_rid()])
	return player.get_world_3d().direct_space_state.intersect_ray(ray)


## Current records only: streaming accessors/audits can reconcile ownership, so
## this observer reads the coordinator's retained record and pure cargo copies.
func _cinder_supply_observation() -> Dictionary:
	var source := _ship.get("_default_local_command_source") as LocalShipInputSource
	var home := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
	var yaw := _player.get_node(^"%CameraYaw") as Node3D
	var capsule := _player.get_node(^"PlayerCollision") as CollisionShape3D
	var support: Dictionary = {}
	if not _player.is_seated() and not bool(_game.get("_transition_busy")):
		support = query_cinder_supply_support(_player, _ship, _hauler_supply)
	var collider := support.get("collider") as Node
	var bootstrap := _game.cinder_streaming_bootstrap
	var cluster: NearbySectorCluster
	var generation := -1
	if _ember_node_current(bootstrap) and bool(bootstrap.get("_configured")):
		var coordinator := bootstrap.get("_coordinator") as WorldStreamingCoordinator
		if _ember_node_current(coordinator):
			var record: Dictionary = (coordinator.get("_loaded") as Dictionary).get(CinderStreamingBootstrap.LOCATION_ID, {})
			var candidate := record.get("instance") as NearbySectorCluster
			var current_generation := int((coordinator.get("_generation_by_id") as Dictionary).get(CinderStreamingBootstrap.LOCATION_ID, -2))
			if _ember_node_current(candidate) and candidate.get_parent() == coordinator and int(record.get("generation", -1)) == current_generation:
				cluster = candidate
				generation = current_generation
	var authored_capture := CinderCargoAccess.RECOMMENDED_CLUSTER_TRANSFORM * (
		(CinderCargoAccess.HAULER_DOCK_LOCAL if _hauler_supply else CinderCargoAccess.BERTH_DOCK_LOCAL) * CinderCargoAccess.ASSIST_CAPTURE_CENTER)
	var outbound_target: Vector3 = _game._cinder_authored_frame_to_world(authored_capture)
	var cargo := {"available": false}
	if cluster != null:
		var access := cluster.get("_cargo_access") as CinderCargoAccess
		var terminal := cluster.get("_cargo_destination_terminal") as CargoTransferTerminal
		var binding := cluster.get_node_or_null(^"ActivityBinding")
		if _ember_node_current(access) and _ember_node_current(terminal) and _ember_node_current(binding):
			var berth := access.get("_berth") as ShipBerth
			var activity := binding.get("_cargo_activity") as CargoDeliveryActivity
			var authority := binding.get("_cargo_authority") as CargoTransferAuthority
			if _ember_node_current(berth) and berth.get_parent() == access:
				var route: Array = []
				var local_points := access.get_route_local_points()
				if _hauler_supply:
					local_points = PackedVector3Array([
						Vector3(-21, 2.9, 0), Vector3(-21, 2.9, 10), Vector3(-24.3, 2.9, 13.75),
						Vector3(-24.3, 3.8, 17.8), Vector3(-14.15, 3.8, 18), Vector3(-4, 3.8, 18),
						Vector3(-2.4, 3.8, 16.7), Vector3(-1.6, 4.05, 16.166667),
						Vector3(-0.8, 4.30, 15.633333), Vector3(0, 4.65, 15.1)])
				var route_local: Array = []
				for point: Vector3 in local_points:
					route_local.append(_v(point))
					route.append(_v(access.to_global(point)))
				var live_dock := berth.get_dock_transform()
				var dock_local := access.global_transform.affine_inverse() * live_dock
				cargo = {"available": true, "cluster_id": cluster.get_instance_id(), "generation": generation,
					"access_id": access.get_instance_id(), "attachment": access.get_attachment_generation(),
					"berth_id": berth.get_instance_id(), "terminal_id": terminal.get_instance_id(),
					"binding_id": binding.get_instance_id(), "activity_id": activity.get_instance_id() if activity != null else 0,
					"source_entity_id": (binding.get("_cargo_source_entity") as Node).get_instance_id() if is_instance_valid(binding.get("_cargo_source_entity")) else 0,
					"activity": activity.get_snapshot() if activity != null else {},
					"inventory": authority.to_dictionary() if authority != null else {},
					"destination_handle": (binding.get("_cargo_destination_handle") as Dictionary).duplicate(true),
					"last_request": (binding.get("_last_cargo_terminal_request") as Dictionary).duplicate(true),
					"route_local": route_local, "dock_local": _v(dock_local.origin),
					"dock_yaw_pi": dock_local.basis.is_equal_approx(Basis(Vector3.UP, PI)),
					"route": route, "terminal": _v(terminal.global_position + Vector3(0.0, 0.85, 0.25)),
					"terminal_candidate": _game.station_interaction_candidate == terminal,
					"actor_authorized": (access.get("_terminal_actor") as WeakRef) != null and (access.get("_terminal_actor") as WeakRef).get_ref() == _player,
					"dock": _v(berth.get_dock_transform().origin), "capture_position": _v(berth.get_assist_capture_transform().origin),
					"clear_target": _v(access.get_supply_phase_target_position(&"clear_gate")),
					"inside_capture": berth.contains_assist_capture(_ship.global_position),
					"capture": _cinder_supply_capture(berth), "lease": _cinder_supply_lease(berth),
					"lease_free": berth.get_reservation_owner() == null and berth.get_occupant() == null,
					"contract": _cinder_supply_contract(berth)}
				# Read the current attachment's bounded region without reconciling
				# streaming or claiming that airborne stair motion is grounded.
				var walking_collision := _player.get_node_or_null(^"PlayerCollision") as CollisionShape3D
				var walking_shape := walking_collision.shape as CapsuleShape3D if _ember_node_current(walking_collision) else null
				var structure := access.get_node_or_null(^"Structure")
				cargo["walk_within_region"] = false
				if _game.get_node_or_null(^"Player") == _player and cluster.is_ancestor_of(access) \
						and _ember_node_current(structure) and structure.get_parent() == access \
						and walking_shape != null and not walking_collision.disabled:
					cargo["walk_within_region"] = access.contains_walking_recall_position(
						_player.global_position, walking_shape.radius, walking_shape.height, _player.floor_snap_length)

	var hud := _game.hud as GameHUD
	var focus := get_viewport().gui_get_focus_owner()
	var row := focus.get_parent() if is_instance_valid(focus) else null
	var main_page := hud.get("_pause_main_page") as Control
	var activity_page := hud.get("_activity_selection_page") as Control
	var nearby_page := hud.get("_nearby_activity_page") as Control
	var presenter := hud.get("_nearby_activity_presenter") as RefCounted
	var selected: Dictionary = presenter.call(&"get_snapshot") as Dictionary if presenter != null else {}
	var exit_button := main_page.find_child("ExitButton", true, false) as Button if main_page != null else null
	var store := _game.get("_runtime_settings_user_data_store") as UserDataStore
	var reward := _game.get("_game_flow_reward_authority") as RefCounted
	var payload: Dictionary = store.get_snapshot() if store != null else {}
	var area := _ship.get_node(^"ShipBoardingArea") as ShipBoardingArea
	var default_controls := not _player.is_remote_driven()
	for action: StringName in [&"move_left", &"move_right", &"move_forward", &"move_back", &"sprint_boost", &"interact"]:
		var authored: Dictionary = ProjectSettings.get_setting("input/" + str(action), {})
		var expected: Array = []
		var actual: Array = []
		for event: InputEvent in authored.get("events", []):
			expected.append(event.as_text())
		for event: InputEvent in InputMap.action_get_events(action):
			actual.append(event.as_text())
		default_controls = default_controls and expected == actual
	var command := _ship.get_last_ship_command()
	return {"mode": "hauler-supply" if _hauler_supply else "cinder-supply", "sequence": _supply_sequence, "pid": OS.get_process_id(),
		"frame": Engine.get_physics_frames(), "main_id": _game.get_instance_id(), "player_id": _player.get_instance_id(), "ship_id": _ship.get_instance_id(),
		"ship_definition_id": str(_ship.get_ship_id()),
		"production_hauler": _ship is CinderCargoHauler and _ship in _game.get_flyable_ships(),
		"source_id": source.get_instance_id() if source != null else 0, "phase": GameFlow.Phase.keys()[_game.phase], "paused": get_tree().paused,
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(get_parent().call("get_loading_screen")),
		"player": _v(_player.global_position), "spawn": _v(_spawn), "velocity": _v(_player.velocity),
		"walk_forward": _v(-yaw.global_basis.z), "walk_right": _v(yaw.global_basis.x),
		"walk_tuning": {"walk": _player.walk_speed, "sprint": _player.sprint_speed, "deceleration": _player.ground_deceleration, "mouse": _player.mouse_sensitivity},
		"grounded": _player.is_on_floor(), "supported": _ember_node_current(collider), "support_collider": str(collider.get_path()) if _ember_node_current(collider) else "",
		"support_hit_normal": _v(support.get("normal", Vector3.ZERO)), "support_hit_position": _v(support.get("position", Vector3.ZERO)),
		"support_body_id": collider.get_instance_id() if is_instance_valid(collider) else 0, "support_shape": support.get("shape", -1),
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(), "completed_motion": _life_completed_motion(),
		"capsule_geometry": [(capsule.shape as CapsuleShape3D).radius, (capsule.shape as CapsuleShape3D).height], "capsule_enabled": not capsule.disabled,
		"default_controls": default_controls, "mouse_captured": Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"station_seated": _player.is_station_seated(), "game_station_seated": bool(_game.get("_station_seated")), "sleeping": _player.is_sleeping(),
		"control_enabled": _player.is_control_enabled(), "seated": _player.is_seated(), "seated_at_pilot": _player.is_seated_at(_ship.get_pilot_seat_anchor()),
		"piloted": _ship.is_piloted(), "active_ship": _game.active_ship == _ship, "ship_camera": _ship.get_camera().current,
		"transition_busy": bool(_game.get("_transition_busy")), "boarding_reserved": bool(area.get("_has_reservation")) and area.get("_reservation_token") == _player,
		"candidate": _game.boarding_candidate == _ship, "station_candidate": is_instance_valid(_game.station_interaction_candidate),
		"reboard_blocked": _game.get("_reboard_blocked_ship") == _ship, "boarding_distance": _player.get_interaction_origin().distance_to(_ship.get_boarding_position()),
		"boarding": _v(_ship.get_boarding_position()), "exit": _v(_ship.get_exit_transform().origin), "interaction_origin": _v(_player.get_interaction_origin()),
		"position": _v(_ship.global_position), "parked": _v(_parked.origin), "ship_velocity": _v(_ship.velocity),
		"right": _v(_ship.global_basis.x), "up": _v(_ship.global_basis.y), "back": _v(_ship.global_basis.z), "camera": _v(_ship.get_camera().global_position),
		"tuning": _tuning, "tuning_unchanged": _sortie_tuning() == _tuning,
		"default_sampler": source != null and _ship.get("_command_source") == source and source.get_input_provider() == null,
		"source_enabled": source != null and source.is_enabled_owner(), "native_interact": Input.is_action_pressed("interact"),
		"native_landing": Input.is_action_pressed("landing_assist"), "native_thrust": Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back"),
		"command_throttle": command.throttle if command != null else 0.0,
		"engine": str(_ship.get("_engine_state")), "landed": bool(_ship.get("_landed")), "landing_active": _ship.is_landing_active(),
		"destroyed": _ship.is_destroyed(), "hull": float(_ship.get("_hull")),
		"home": {"id": str(_ship.get_home_berth_id()), "node_id": home.get_instance_id(), "lease": _cinder_supply_lease(home),
			"lease_free": home.get_reservation_owner() == null and home.get_occupant() == null,
			"capture": _cinder_supply_capture(home), "capture_position": _v(home.get_assist_capture_transform().origin),
			"dock": _v(home.get_dock_transform().origin), "contract": _cinder_supply_contract(home)},
		"cargo": cargo, "outbound_target": _v(outbound_target), "selected_activity": str(selected.get("selected_activity", &"")),
		"kit_state": _game.cargo_delivery_activity.get_snapshot(),
		"save": {"path": ProjectSettings.globalize_path(str(store.get("_path"))) if store != null else "", "source": str(store.get_loaded_source()) if store != null else "", "generation": store.get_generation() if store != null else -1},
		"paid_slot": (payload.get("cinder_cargo_delivery", {}) as Dictionary).duplicate(true),
		"reward_record": (reward.call(&"get_snapshot").get("record", {}) as Dictionary).duplicate(true) if reward != null else {},
		"native_keys": {"escape": Input.is_physical_key_pressed(KEY_ESCAPE), "tab": Input.is_physical_key_pressed(KEY_TAB), "return": Input.is_physical_key_pressed(KEY_ENTER)},
		"ui": {"main_visible": main_page != null and main_page.is_visible_in_tree(), "activity_visible": activity_page != null and activity_page.is_visible_in_tree(), "nearby_visible": nearby_page != null and nearby_page.is_visible_in_tree(),
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else "", "focus_name": str(focus.name) if is_instance_valid(focus) else "", "focus_text": focus.text if focus is Button else "",
			"focus_activity": str(row.get_meta(&"activity_id", &"")) if is_instance_valid(row) else "", "focus_enabled": focus is BaseButton and not focus.disabled, "focus_visible": is_instance_valid(focus) and focus.is_visible_in_tree(),
			"focus_is_exit": focus == exit_button and exit_button != null, "exit_path": str(exit_button.get_path()) if exit_button != null else "", "exit_visible": exit_button != null and exit_button.is_visible_in_tree(), "exit_enabled": exit_button != null and not exit_button.disabled, "exit_text": exit_button.text if exit_button != null else ""}}


func _cinder_supply_lease(berth: ShipBerth) -> bool:
	var tokens: Dictionary = _game.get("_berth_tokens")
	var ids: Dictionary = _game.get("_reserved_berth_ids")
	var token := StringName(berth.get("_reservation_token"))
	return not token.is_empty() and tokens.get(_ship.get_instance_id(), &"") == token \
		and ids.get(_ship.get_instance_id(), &"") == berth.get_berth_id() \
		and berth.get_reservation_owner() == _ship and berth.get_occupant() == _ship


func _cinder_supply_contract(berth: ShipBerth) -> bool:
	var contract: Dictionary = _ship.get("_landing_contract")
	return bool(contract.get("contract_accepted", false)) and bool(contract.get("strict_dock_acceptance", false)) \
		and contract.get("berth_id", &"") == berth.get_berth_id() and _ship.get("_landing_berth_instance_id") == berth.get_instance_id()


func _cinder_supply_capture(berth: ShipBerth) -> bool:
	# Geometry evaluation is pure. Availability is observed from raw lease refs;
	# can_accept/get_reservation_token would clean stale claims and are avoided.
	var owner := berth.get_reservation_owner()
	if owner != null and owner != _ship or not berth.is_compatible_with(_ship.get_ship_definition()):
		return false
	var bounds: AABB = _ship.get_landing_collision_report().get("local_bounds", AABB())
	return bool(berth.evaluate_assist_capture_candidate(_ship.global_transform, bounds,
		_ship.velocity, _ship.landing_maximum_speed).get("assist_capture_accepted", false))


## Observe only the current production Jovian owners and real recovery controls.
func _crew_recovery_observation() -> Dictionary:
	var result: Dictionary = _life_observation()
	result["paused"] = false
	if not bool(result.get("actors_current", false)):
		return result
	var craft := _ship as JovianLightFreighter
	var store: UserDataStore = _game.get("_runtime_settings_user_data_store") as UserDataStore
	var status: Dictionary = _game.get_solo_crew_seat_status()
	var assignment: Dictionary = status.get("assignment", {})
	var frame := craft.get_moving_interior_component()
	var hatch := craft.get_node(^"ShipBoardingArea") as ShipBoardingArea
	var anchor := craft.get_engineer_seat_anchor()
	var focus: Control = get_viewport().gui_get_focus_owner()
	var resume: Button = (_game.hud.get("_session_recovery_action_buttons") as Dictionary).get(&"continue") as Button
	var command := craft.get_last_ship_command()
	var support: Dictionary = {}
	if not _player.is_seated() and not bool(_game.get("_transition_busy")):
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD | PhysicsLayers.SHIP, [_player.get_rid()])
		support = _player.get_world_3d().direct_space_state.intersect_ray(ray)
	var collider := support.get("collider") as Node
	var supported := _ember_node_current(collider) and (_game.world.is_ancestor_of(collider) or craft.is_ancestor_of(collider) or collider == craft)
	var candidate := _game.station_interaction_candidate as ShipCrewSeat
	result.merge({"supported": supported, "support_collider": str(collider.get_path()) if supported else "",
		"camera_origin": _v(_player.get_camera().global_position), "camera_forward": _v(-_player.get_camera().global_basis.z),
		"destroyed": craft.is_destroyed(), "hud_mode": str(_game.hud.get_hud_mode()),
		"crew": {"seated": bool(status.get("seated", false)), "role": str(assignment.get("role", "")),
			"seat_id": str(assignment.get("seat_id", "")), "generation": int(assignment.get("seat_generation", 0)),
			"current": _game.call("_solo_crew_claim_is_current"), "assignment": assignment.duplicate(true),
			"authority_id": craft.get_crew_role_authority().get_instance_id() if craft.get_crew_role_authority() != null else 0,
			"tagged": _player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META),
			"seated_at_anchor": _player.is_seated_at(anchor),
			"candidate": is_instance_valid(candidate) and candidate.get_ship() == craft and candidate.get_seat_id() == craft.ENGINEER_SEAT_ID,
			"anchor": _v(anchor.global_position), "aim": _v(anchor.global_position + craft.global_basis.y * 1.2)},
		"cabin": {"frame_id": frame.get_instance_id(), "registered": frame.is_occupant_registered(_player),
			"contained": _player.is_cabin_containment_active(), "hatch_reserved": hatch.get_reservation_token() == _player,
			"owner_current": _game.get("_cabin_ship") == craft},
		"recovery": {"available": not _game.get_recovery_available_snapshot().is_empty(),
			"resume_visible": is_instance_valid(resume) and resume.is_visible_in_tree(),
			"resume_enabled": is_instance_valid(resume) and not resume.disabled,
			"focus_resume": is_instance_valid(resume) and focus == resume,
			"focus_path": str(focus.get_path()) if is_instance_valid(focus) else ""},
		"save": {"path": ProjectSettings.globalize_path(str(store.get("_path"))), "source": str(store.get_loaded_source()),
			"generation": store.get_generation(), "context": (_game.get("_solo_safe_recovery_context") as Dictionary).duplicate(true),
			"context_generation": int(_game.get("_solo_safe_recovery_observed_store_generation")),
			"retry_seconds": float(_game.get("_solo_safe_recovery_retry_remaining_seconds"))},
		"access": _v(craft.get_interior_access_marker().global_position), "deck": _v(craft.get_interior_deck_marker().global_position),
		"aisle_aft": _v(craft.to_global(Vector3(0, .60, 3.2))),
		"aisle_forward": _v(craft.to_global(Vector3(0, .60, -5.25))),
		"engineer_entry": _v(craft.to_global(Vector3(-1.35, .60, -5.25))),
		"helm_entry": _v(craft.to_global(Vector3(0, .60, -6.70))),
		"helm_aim": _v(craft.get_pilot_seat_anchor().global_position + craft.global_basis.y * 1.2),
		"engine_online": craft.get_telemetry().engine_state == HeroShip.ENGINE_ONLINE,
		"command_throttle": command.throttle if command != null else 0.0,
		"flight_demand": craft.has_manual_flight_intent(), "native_forward": Input.is_action_pressed("move_forward")}, true)
	return result


## Paused samples retain the last real physics support query explicitly as stale.
## No setting, focus, camera, actor, or process mutation belongs to this observer.
func _station_flash_observation() -> Dictionary:
	var hud: GameHUD = _game.hud
	var focus: Control = get_viewport().gui_get_focus_owner()
	var settings_page: Control = hud.get("_settings_page") as Control
	var main_page: Control = hud.get("_pause_main_page") as Control
	var flash: CheckButton = settings_page.find_child("ReducedFlashControl", true, false) as CheckButton
	var status: Label = hud.get("_settings_status_label") as Label
	var environment_node: WorldEnvironment = _game.world.get_node_or_null(^"ShipyardEnvironment") as WorldEnvironment
	var environment: Environment = environment_node.environment if environment_node != null else null
	var sky: Sky = environment.sky if environment != null else null
	var material: ShaderMaterial = sky.sky_material as ShaderMaterial if sky != null else null
	var support_fresh: bool = not get_tree().paused
	if support_fresh:
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			_player.global_position + Vector3.UP * 0.2,
			_player.global_position - Vector3.UP * 0.3, PhysicsLayers.WORLD, [_player.get_rid()])
		var hit: Dictionary = _player.get_world_3d().direct_space_state.intersect_ray(ray)
		var collider: Node = hit.get("collider") as Node
		_station_flash_support = {"supported": is_instance_valid(collider) and _game.world.is_ancestor_of(collider),
			"collider_id": collider.get_instance_id() if is_instance_valid(collider) else 0,
			"collider_path": str(collider.get_path()) if is_instance_valid(collider) else "",
			"frame": Engine.get_physics_frames()}
	var controls: Dictionary = {}
	for control_name: String in ["IntroBeginShiftButton", "SettingsOpenButton", "ReducedFlashControl", "SettingsSaveButton", "SettingsBackButton", "ExitButton"]:
		var control: BaseButton = hud.find_child(control_name, true, false) as BaseButton
		controls[control_name] = {"path": str(control.get_path()) if control != null else "",
			"visible": control != null and control.is_visible_in_tree(),
			"enabled": control != null and not control.disabled,
			"text": control.text if control != null else "", "focused": control == focus}
	var craft: HeroShip = _game.get_active_ship()
	var source: LocalShipInputSource = craft.get("_default_local_command_source") as LocalShipInputSource
	var command: ShipCommand = craft.get_last_ship_command()
	var cargo: Dictionary = _game.cargo_delivery_activity.get_snapshot()
	var reward: RefCounted = _game.get("_game_flow_reward_authority") as RefCounted
	var reward_snapshot: Dictionary = reward.call(&"get_snapshot") as Dictionary if reward != null else {}
	var boarding: Dictionary = _game.network_session.get_boarding_snapshot()
	var area: ShipBoardingArea = craft.get_node(^"ShipBoardingArea") as ShipBoardingArea
	var berth: ShipBerth = _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
	var reservation_owner: Node = berth.get_reservation_owner()
	var occupant: Node = berth.get_occupant()
	var local_token: Variant = area.get("_reservation_token")
	var local_token_id: int = local_token.get_instance_id() if local_token is Object and is_instance_valid(local_token) else 0
	var authority: Dictionary = {
		"craft": {"id": craft.get_instance_id(), "position": _v(craft.global_position),
			"rotation": _v(craft.global_rotation), "velocity": _v(craft.velocity),
			"engine": str(craft.get("_engine_state")), "landed": bool(craft.get("_landed")),
			"hull": float(craft.get("_hull")), "destroyed": craft.is_destroyed(),
			"landing_active": craft.is_landing_active(),
			"submitted_sequence": _game.combat_authority.get_last_submitted_sequence(craft),
			"projectile_flights": _game.combat_authority.get_active_projectile_flight_count(),
			"command": {"throttle": command.throttle if command != null else 0.0,
				"yaw": command.yaw if command != null else 0.0,
				"pitch": command.pitch if command != null else 0.0,
				"roll": command.roll if command != null else 0.0,
				"fire": command.fire if command != null else false,
				"fire_pressed": command.fire_pressed if command != null else false,
				"landing": command.landing if command != null else false,
				"interact": command.interact if command != null else false}},
		"cargo": {"inventory": _game.cargo_transfer_authority.to_dictionary(),
			"state": cargo.get("state"), "generation": cargo.get("generation"),
			"next_phase_index": cargo.get("next_phase_index"), "receipt": cargo.get("accepted_receipt")},
		"reward": reward_snapshot.get("record", {}),
		"claims": {"event_sequence": boarding.get("event_sequence"), "occupancies": boarding.get("occupancies"),
			"local_reserved": bool(area.get("_has_reservation")), "local_token_id": local_token_id,
			"home_id": berth.get_instance_id(), "lease_token": str(berth.get_reservation_token(craft)),
			"reservation_owner_id": reservation_owner.get_instance_id() if is_instance_valid(reservation_owner) else 0,
			"occupant_id": occupant.get_instance_id() if is_instance_valid(occupant) else 0}}
	return {"mode": "station-flash", "sequence": _station_flash_sequence,
		"pid": OS.get_process_id(), "frame": Engine.get_physics_frames(),
		"main_id": _game.get_instance_id(), "main_current": get_parent().call("get_main") == _game,
		"world_id": _game.world.get_instance_id(), "player_id": _player.get_instance_id(),
		"authority_id": _game.combat_authority.get_instance_id(), "source_id": source.get_instance_id(),
		"default_sampler": source != null and craft.get("_command_source") == source and source.get_input_provider() == null,
		"authority": authority, "native_begin": Input.is_physical_key_pressed(KEY_E),
		"native_gameplay": {"fire": Input.is_action_pressed("fire"),
			"movement": Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back") or Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"),
			"landing": Input.is_action_pressed("landing_assist"), "interact": Input.is_action_pressed("interact")},
		"phase": GameFlow.Phase.keys()[_game.phase], "paused": get_tree().paused,
		"menu_ready": StartupLoader.is_title_menu_ready(_game) and not is_instance_valid(get_parent().call("get_loading_screen")),
		"position": _v(_player.global_position), "rotation": _v(_player.global_rotation),
		"velocity": _v(_player.velocity), "grounded": _player.is_on_floor(),
		"support": _station_flash_support.duplicate(true), "support_fresh": support_fresh,
		"seated": _player.is_seated(), "control_enabled": _player.is_control_enabled(),
		"piloted": _game.get_active_ship().is_piloted(), "transition_busy": bool(_game.get("_transition_busy")),
		"window_focused": _game.get_window().has_focus(),
		"environment_node_id": environment_node.get_instance_id() if environment_node != null else 0,
		"environment_id": environment.get_instance_id() if environment != null else 0,
		"sky_id": sky.get_instance_id() if sky != null else 0,
		"sky_material_id": material.get_instance_id() if material != null else 0,
		"solar": _game.world.get_station_solar_readability_report(),
		"recovery": _heavy_recovery_observation(),
		"ui": {"settings_visible": settings_page.is_visible_in_tree(), "main_visible": main_page.is_visible_in_tree(),
			"focus_name": str(focus.name) if focus != null else "", "controls": controls,
			"flash_pressed": flash.button_pressed, "flash_visible": flash.is_visible_in_tree(),
			"dirty": hud.has_unsaved_settings(), "status_text": status.text, "status_visible": status.is_visible_in_tree()}}


## Ordinary Aurora readbacks only. This observer never installs a command source,
## changes gravity, requests travel/landing, or advances any gameplay authority.
func _aurora_upper_operations_edge(forward: Vector3) -> Dictionary:
	var upper := _game.world.get_node_or_null(^"UpperOperations") as Node3D
	var result := {"complete": is_instance_valid(upper), "shape_count": 0,
		"foreedge": Vector3.ZERO, "shape_path": ""}
	if not is_instance_valid(upper):
		return result
	var foremost := -INF
	# Include the entire enabled structure, conservatively, rather than assuming
	# that the apron is the last obstruction beneath the departing aft hull.
	for collision: CollisionShape3D in upper.find_children("*", "CollisionShape3D", true, false):
		var body := collision.get_parent() as CollisionObject3D
		if collision.disabled or collision.shape == null or body == null or (body.collision_layer & _ship.collision_mask) == 0:
			continue
		var points := PackedVector3Array()
		if collision.shape is ConvexPolygonShape3D:
			points = (collision.shape as ConvexPolygonShape3D).points
		else:
			var bounds := AABB()
			if collision.shape is BoxShape3D:
				var size := (collision.shape as BoxShape3D).size
				bounds = AABB(-size * 0.5, size)
			else:
				var mesh := collision.shape.get_debug_mesh()
				if mesh != null:
					bounds = mesh.get_aabb()
			if bounds.has_volume():
				for corner in 8:
					points.append(bounds.get_endpoint(corner))
		if points.is_empty():
			result["complete"] = false
			continue
		result["shape_count"] += 1
		for point: Vector3 in points:
			var world_point := collision.global_transform * point
			var projection := world_point.dot(forward)
			if projection > foremost:
				foremost = projection
				result["foreedge"] = world_point
				result["shape_path"] = str(collision.get_path())
	return result


func _aurora_outbound_observation() -> Dictionary:
	var result := _arrow_observation(true, false, _ship, false)
	result["mode"] = "aurora-outbound"
	if not bool(result.get("actors_current", false)):
		return result
	# Freeze the authored home exit operands before any origin translation.
	# Measure both the apron and the complete real UpperOperations collision
	# structure once at normal spawn, before any common-origin translation.
	if _aurora_departure_geometry.is_empty():
		var home := _game.world.get_berth_node(_ship.get_home_berth_id()) as ShipBerth
		var bounds: AABB = _ship.get_landing_collision_report().get("local_bounds", AABB())
		if is_instance_valid(home) and bounds.has_volume():
			var forward := -home.get_dock_transform().basis.z.normalized()
			var upper_edge := _aurora_upper_operations_edge(forward)
			_aurora_departure_geometry = {"home_id": home.get_instance_id(),
				"forward": _v(forward),
				"apron_foreedge": _v(_game.world.to_global(Vector3(37, 4.2, ShipyardWorld.HALYARD_APRON_NOSE_MIN_Z))),
				"upper_operations_foreedge": _v(upper_edge.foreedge),
				"upper_operations_shape_count": upper_edge.shape_count,
				"upper_operations_complete": upper_edge.complete,
				"upper_operations_edge_shape": upper_edge.shape_path,
				"local_bounds_position": _v(bounds.position), "local_bounds_size": _v(bounds.size),
				"aft_extent": bounds.end.z}
	result["departure_geometry"] = _aurora_departure_geometry
	var expedition: RefCounted = _game.get("_aurora_expedition") as RefCounted
	var bootstrap := _game.aurora_streaming_bootstrap
	var frame := bootstrap.get_coordinate_frame_for_session()
	var generation := frame.get_generation()
	var encoded := frame.body_local_to_orbital_position(Vector3(0, 130000, 0), generation)
	var navigation := frame.orbital_to_world_streaming_position(encoded.get("coordinate", {}), generation)
	var coordinator := bootstrap.get("_coordinator") as WorldStreamingCoordinator
	var location_id := bootstrap.get_location_id()
	var record: Dictionary = (coordinator.get("_loaded") as Dictionary).get(location_id, {})
	var location_generation := int((coordinator.get("_generation_by_id") as Dictionary).get(location_id, -1))
	var surface := record.get("instance") as Node3D
	var surface_current := _ember_node_current(surface) and surface.get_parent() == coordinator and int(record.get("generation", -2)) == location_generation
	if not surface_current:
		surface = null
	var berth := expedition.get("_berth") as ShipBerth
	var region := surface.get_node_or_null(^"LandingRegion") as Node3D if is_instance_valid(surface) else null
	var command := _ship.get_last_ship_command()
	var source := _ship.get("_default_local_command_source") as LocalShipInputSource
	var approach := expedition.get("_approach_source") as Node
	var origin := _game.common_world_origin_rebase_owner.get_snapshot()
	var origin_receipt: Dictionary = origin.get("last_receipt", {})
	# The full receipt embeds a streaming registry. Retain the exact consumed
	# scalar transaction contract on every physics sample without that registry.
	var origin_contract := {}
	if not origin_receipt.is_empty():
		for key: String in ["reason", "transaction_index", "world_id", "source_generation", "target_generation", "request_id", "actor_instance_id"]:
			origin_contract[key] = origin_receipt.get(key)
		origin_contract["world_translation_delta"] = _v(origin_receipt.get("world_translation_delta", Vector3.ZERO))
	var ui: Dictionary = result.ui
	var focus := get_viewport().gui_get_focus_owner()
	var activity_page := _game.hud.get("_activity_selection_page") as Control
	ui.merge({"focus_name": str(focus.name) if is_instance_valid(focus) else "",
		"focus_visible": is_instance_valid(focus) and focus.is_visible_in_tree(),
		"focus_enabled": focus is BaseButton and not focus.disabled,
		"activity_visible": is_instance_valid(activity_page) and activity_page.is_visible_in_tree()}, true)
	var fleet: Array[Dictionary] = []
	for craft: HeroShip in _game.get_flyable_ships():
		var home := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
		fleet.append({"id": craft.get_instance_id(), "definition": str(craft.get_ship_id()),
			"home": str(craft.get_home_berth_id()), "home_node": home.get_instance_id() if is_instance_valid(home) else 0,
			"occupied": is_instance_valid(home) and home.get_occupant() == craft and home.get_reservation_owner() == craft})
	if not get_tree().paused:
		_aurora_support_frame = Engine.get_physics_frames()
		_aurora_support = query_cinder_supply_support(_player, _ship, true) if not _player.is_seated() and not bool(_game.get("_transition_busy")) else {}
	var support := _aurora_support
	var definition: PlanetaryLandingRegionDefinition = expedition.get("profile").landing_region
	var location := bootstrap.get_location_definition()
	var effective_gravity: Vector3 = _player.call(&"_get_effective_gravity")
	var gravity_owner: Node
	var gravity_ref: Variant = _player.get_meta(&"_moving_interior_frame_owner") if _player.has_meta(&"_moving_interior_frame_owner") else null
	if gravity_ref is WeakRef:
		gravity_owner = (gravity_ref as WeakRef).get_ref() as Node
	var pending_look: Vector2 = source.get("_pending_look_motion")
	var collider := support.get("collider") as Node
	var surface_support: bool = is_instance_valid(surface) and is_instance_valid(collider) and surface.is_ancestor_of(collider)
	var token := StringName(berth.get("_reservation_token")) if is_instance_valid(berth) else &""
	var strict: bool = is_instance_valid(berth) and is_instance_valid(region) and region.is_ancestor_of(berth) \
		and berth.get_berth_id() == &"aurora_exploration_pad" and berth.get_occupant() == _ship \
		and berth.get_reservation_owner() == _ship and not token.is_empty() \
		and token == StringName(expedition.get("_surface_token")) and token == StringName(_ship.get("_landing_reservation_token")) \
		and str(_ship.get("_landing_phase")) == HeroShip.LANDING_PHASE_DOCKED \
		and bool((_ship.get("_landing_contract") as Dictionary).get("strict_dock_acceptance", false)) \
		and int(_ship.get("_landing_berth_instance_id")) == berth.get_instance_id()
	var contacts: Array[Dictionary] = []
	for index: int in _ship.get_slide_collision_count():
		var contact: KinematicCollision3D = _ship.get_slide_collision(index)
		var body := contact.get_collider() as Node
		var shape := contact.get_collider_shape() as Node
		var local_shape := contact.get_local_shape() as Node
		contacts.append({"collider": str(body.get_path()) if is_instance_valid(body) else "",
			"collider_id": body.get_instance_id() if is_instance_valid(body) else 0,
			"shape": str(shape.get_path()) if is_instance_valid(shape) else "",
			"local_shape": str(local_shape.get_path()) if is_instance_valid(local_shape) else "",
			"normal": _v(contact.get_normal()), "position": _v(contact.get_position()),
			"travel": _v(contact.get_travel()), "remainder": _v(contact.get_remainder()), "depth": contact.get_depth()})
	result["contacts"] = contacts
	result["departure_lift_active"] = _ship.get("_departure_lift_active")
	result.merge({"fleet": fleet, "sleeping": _player.is_sleeping(),
		"authored_spawn": _v(_game.world.get_player_spawn().origin),
		"spawn_marker_id": _game.world.player_spawn.get_instance_id(),
		"spawn_marker_path": str(_game.world.player_spawn.get_path()),
		"supported": is_instance_valid(collider), "surface_supported": surface_support,
		"support_collider": str(collider.get_path()) if is_instance_valid(collider) else "",
		"support_normal": _v(support.get("normal", Vector3.ZERO)), "support_frame": _aurora_support_frame, "support_fresh": not get_tree().paused,
		"navigation": _v(navigation.get("position", Vector3.INF)),
		"selected_activity": str(_game.get("_selected_activity_kind")),
		"convoy_active": bool(_game.call("_convoy_is_running")),
		"request_serial": int(_game.get("_last_hud_planetary_cruise_toggle_serial")),
		"visit": expedition.call(&"get_visit_snapshot"),
		"cruise": _game.planetary_cruise_binding.get_snapshot(),
		"frame_id": frame.get_instance_id(), "frame_snapshot": frame.get_snapshot(), "bootstrap": {"world_id": bootstrap.get_world_id(), "body_id": bootstrap.get_body_id(),
			"location_generation": location_generation, "navigation": _v(location.get_anchor_position()),
			"initial_body_center": _v(AuroraTemperateStreamingBootstrap.INITIAL_BODY_CENTER_WORLD_POSITION),
			"body_radius": frame.get_snapshot().get("body_radius_meters")},
		"geometry": {"region": str(definition.region_id), "center": _v(definition.body_local_center_m),
			"corridor": _v(definition.approach_corridor_transforms_region_local_m[0].origin),
			"half_extents": _v(definition.approach_corridor_half_extents_m[0]),
			"pad": str(definition.touchdown_pad_ids[0]), "pad_size": [definition.touchdown_pad_sizes_m[0].x, definition.touchdown_pad_sizes_m[0].y],
			"entry_half_extents": _v(AURORA_VISIT_TYPE.APPROACH_ENTRY_POSITION_HALF_EXTENTS_M),
			"maximum_speed": AURORA_VISIT_TYPE.APPROACH_MAXIMUM_SPEED_MPS, "maximum_attitude": AURORA_VISIT_TYPE.APPROACH_MAXIMUM_ATTITUDE_DEGREES,
			"hull_margin": AURORA_VISIT_TYPE.APPROACH_HULL_MARGIN_M},
		"origin": {"transactions": origin.get("transaction_count", 0),
			"translation": _v(origin.get("last_translation_delta", Vector3.ZERO)), "receipt": origin_contract},
		"approach_id": approach.get_instance_id() if is_instance_valid(approach) else 0,
		"approach_is_command_source": approach is ShipCommandSource,
		"surface": {"current": surface_current,
			"scene_id": surface.get_instance_id() if is_instance_valid(surface) else 0,
			"berth_id": berth.get_instance_id() if is_instance_valid(berth) else 0, "strict": strict, "token": str(token),
			"contract": {"phase": str(_ship.get("_landing_phase")), "retained": (_ship.get("_landing_contract") as Dictionary).duplicate(true)}, "landing_elapsed": float(expedition.get("_landing_elapsed"))},
		"gravity": {"project_mps2": float(ProjectSettings.get_setting("physics/3d/default_gravity")),
			"actual_mps2": effective_gravity.length() * _player.gravity_multiplier,
			"effective_vector": _v(effective_gravity * _player.gravity_multiplier),
			"space_vector": _v(_player.get_gravity()), "source": "moving_interior" if is_instance_valid(gravity_owner) else "physics_space",
			"source_id": gravity_owner.get_instance_id() if is_instance_valid(gravity_owner) else 0,
			"source_path": str(gravity_owner.get_path()) if is_instance_valid(gravity_owner) else "",
			"interior_current": gravity_owner is MovingInteriorFrame and gravity_owner == _ship.get_moving_interior_component() and (gravity_owner as MovingInteriorFrame).is_occupant_registered(_player),
			"multiplier": _player.gravity_multiplier},
		"look": {"pending": [pending_look.x, pending_look.y],
			"yaw": command.look_yaw_delta if command != null else 0.0,
			"pitch": command.look_pitch_delta if command != null else 0.0,
			"pixels_per_axis": source.look_motion_for_full_axis, "maximum_turn_degrees": _ship.maximum_mouse_turn_degrees,
			"source_next_sequence": source.get_next_sequence(),
			"definition_path": _ship.get_ship_definition().resource_path,
			"definition_maximum_turn_degrees": _ship.get_ship_definition().maximum_mouse_turn_degrees}}, true)
	return result
