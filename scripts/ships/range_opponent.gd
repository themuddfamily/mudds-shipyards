class_name RangeOpponent
extends CharacterBody3D

const EngineExhaustPresentation := preload("res://scripts/ships/engine_exhaust_presentation.gd")

const RangeOpponentDamageAdapterType := preload(
	"res://scripts/combat/range_opponent_component_damage_adapter.gd"
)
const RangeOpponentDamageAudioBindingType := preload(
	"res://scripts/audio/range_opponent_component_damage_audio_binding.gd"
)

## Reusable range-defense interceptor for the prototype combat encounter.
##
## The craft is assembled entirely from procedural Godot geometry. Local
## forward is negative Z. It begins hidden and non-colliding, and can therefore
## live in the station scene until the range encounter explicitly activates it.

signal projectile_fired(origin: Vector3, direction: Vector3)
signal health_changed(current: float, maximum: float)
signal destroyed(position: Vector3)

const WORLD_LAYER := PhysicsLayers.WORLD
const SHIP_LAYER := PhysicsLayers.SHIP
const TARGET_LAYER := PhysicsLayers.TARGET

const HULL_IVORY := Color("b8b9b1")
const HULL_SHADE := Color("667879")
const FRAME_DARK := Color("10242c")
const FRAME_DEEP := Color("06141b")
const KETH_CYAN := Color("2a8994")
const SIGNAL_AMBER := Color("f4b94f")
const ENGINE_BLUE := Color("63efff")
const DAMAGE_ORANGE := Color("ff8b3d")
const VENT_HOT := Color("ff5a1e")
## The gun the production range defender registers with the combat authority.
const DEFENDER_WEAPON_ID: StringName = &"defence_pulse_cannon"
const SMOKE_DARK := Color(0.08, 0.12, 0.14, 0.62)
const DESTRUCTION_EFFECT_LIFETIME := 4.5
const MAX_PENDING_DAMAGE_PRESENTATIONS := 16
const NOMINAL_IDLE_ENGINE_STRENGTH := 0.78
const SENSOR_DAMAGE_ANCHOR_NAMES := {
	&"RangeInterceptorVisual": &"AmberCanopy",
	&"StandoffPicketVisual": &"SensorBlister",
	&"ContractCourierVisual": &"DistressBeacon",
	&"WingSkirmisherVisual": &"RoleLamp",
}

## Four shared port/starboard hull families, including the formed fin and cap. These are
## childless presentation stock: authority lives on the craft root, its seven
## CollisionShape3D children, the muzzle markers and the state-driven lights.
## Each family retains two nodes/submissions and shares only its immutable mesh.
const SYMMETRIC_HULL_BOX_SPECS := [
	{
		"name": &"ProngInset",
		"size": Vector3(0.52, 0.13, 4.4),
		"material_key": &"cyan",
		"positions": [Vector3(-2.65, 0.38, -1.1), Vector3(2.65, 0.38, -1.1)],
		"rotations": [Vector3.ZERO, Vector3.ZERO],
	},
	{
		"name": &"SweptBrace",
		"size": Vector3(3.3, 0.36, 1.0),
		"material_key": &"frame",
		"positions": [Vector3(-1.55, 0.0, 1.05), Vector3(1.55, 0.0, 1.05)],
		"rotations": [Vector3(0.0, 0.48, 0.0), Vector3(0.0, -0.48, 0.0)],
	},
	{
		"name": &"OuterVane",
		"size": Vector3(0.26, 1.5, 2.5),
		"material_key": &"ivory",
		"positions": [Vector3(-3.65, 0.7, 1.95), Vector3(3.65, 0.7, 1.95)],
		"rotations": [Vector3(0.0, 0.1, 0.17), Vector3(0.0, -0.1, -0.17)],
	},
	{
		"name": &"VaneTip",
		"size": Vector3(0.264, 0.23, 1.284),
		"material_key": &"amber",
		# Fin root + its rotated local Vector3(0, 0.665, 0).
		"positions": [Vector3(-3.7619441994, 1.3554138700, 1.9612318845), Vector3(3.7619441994, 1.3554138700, 1.9612318845)],
		"rotations": [Vector3(0.0, 0.1, 0.17), Vector3(0.0, -0.1, -0.17)],
	},
]
const SYMMETRIC_HULL_BOX_BASELINE_NODES := 8
const SYMMETRIC_HULL_BOX_BASELINE_SUBMISSIONS := 8
const SYMMETRIC_HULL_BOX_BASELINE_MESH_RESOURCES := 8
const SYMMETRIC_HULL_BOX_EXPECTED_MATERIAL_RESOURCES := 4

## Twin gun-charge spheres are state-driven presentation nodes: their scale and
## visibility animate independently, while firing, collision and damage
## authority remain on the opponent root, muzzle markers and collision shapes.
## Keep both ordinary nodes/submissions and share only their immutable recipe.
const WEAPON_TELEGRAPH_RADIUS := 0.16
const WEAPON_TELEGRAPH_RADIAL_SEGMENTS := 24
const WEAPON_TELEGRAPH_RINGS := 12
## An opponent exists only in flight: it is pooled invisible at the origin
## until an encounter spawns it into open space, and no deck is ever under it.
## The nearest a camera gets to one is the same hull approach the exterior
## range budgets its drones at — `ShipyardWorld.EXTERIOR_TARGET_RANGE_APPROACH_METRES`,
## 3 m, closer than a chase camera standing 8 m off the player's hull ever is
## except at the moment of a collision. Every lens and beacon on the four
## archetypes is solved there.
const OPPONENT_NEAREST_VIEW_METRES := 3.0
## `StationSurfaceKit.sphere_tessellation_for(0.16, 3.0, 24, 12)`: 6.3 mm of
## allowed sagitta, met at the twelve-meridian floor (5.5 mm), with the odd
## ring count that keeps the equator, and so the lens width, exact.
const WEAPON_TELEGRAPH_BUDGETED_RADIAL_SEGMENTS := 12
const WEAPON_TELEGRAPH_BUDGETED_RINGS := 7
const WEAPON_TELEGRAPH_COPY_COUNT := 2

## The opponent family's authored detail tessellation, retained here as the
## ceiling `ShipGeometryBudget` reduces from. None of these is raised, and every
## call site takes `min(authored, budgeted)`, so the four opponent archetypes
## can only ever lose segments a part's own world-space size does not earn.
const OPPONENT_CYLINDER_SEGMENTS := 28
const OPPONENT_SPHERE_RADIAL_SEGMENTS := 24
const OPPONENT_SPHERE_RINGS := 12
const EXHAUST_PLUME_RADIAL_SEGMENTS := 32
const WEAPON_TELEGRAPH_POSITIONS := [
	Vector3(-2.65, -0.08, -4.98),
	Vector3(2.65, -0.08, -4.98),
]
const FIRE_PATTERN_SINGLE_SHOT: StringName = &"single_shot"
const FIRE_PATTERN_SHORT_BURST: StringName = &"short_burst"
const FIRE_PATTERN_SPACED_SUPPRESSION: StringName = &"spaced_suppression"
const FIRE_TELEGRAPH_UNIFORM_PAIR: StringName = &"uniform_pair"
const FIRE_TELEGRAPH_STEPPED_BURST: StringName = &"stepped_burst_pair"
const FIRE_TELEGRAPH_SUPPRESSION_BRACE: StringName = &"suppression_brace"
const MAX_PATTERN_PROJECTILES_PER_CYCLE := 3
const SHORT_BURST_PROJECTILE_COUNT := 3
const SHORT_BURST_INTERVAL_SECONDS := 0.14
const SHORT_BURST_OPENING_DELAY_SECONDS := 0.08
const SUPPRESSION_COOLDOWN_MULTIPLIER := 1.65
const SUPPRESSION_OPENING_DELAY_SECONDS := 0.22
const SHORT_BURST_TELEGRAPH_SCALE_MULTIPLIERS := [0.72, 1.38]
const SUPPRESSION_TELEGRAPH_SCALE_MULTIPLIERS := [1.42, 1.42]
const FIRE_PATTERN_PROFILES := {
	FIRE_PATTERN_SINGLE_SHOT: {
		"projectile_count": 1,
		"interval_seconds": 0.0,
		"cooldown_multiplier": 1.0,
		"opening_delay_seconds": 0.0,
		"telegraph_identity": FIRE_TELEGRAPH_UNIFORM_PAIR,
		"telegraph_scale_multipliers": [1.0, 1.0],
	},
	FIRE_PATTERN_SHORT_BURST: {
		"projectile_count": SHORT_BURST_PROJECTILE_COUNT,
		"interval_seconds": SHORT_BURST_INTERVAL_SECONDS,
		"cooldown_multiplier": 1.0,
		"opening_delay_seconds": SHORT_BURST_OPENING_DELAY_SECONDS,
		"telegraph_identity": FIRE_TELEGRAPH_STEPPED_BURST,
		"telegraph_scale_multipliers": SHORT_BURST_TELEGRAPH_SCALE_MULTIPLIERS,
	},
	FIRE_PATTERN_SPACED_SUPPRESSION: {
		"projectile_count": 1,
		"interval_seconds": 0.0,
		"cooldown_multiplier": SUPPRESSION_COOLDOWN_MULTIPLIER,
		"opening_delay_seconds": SUPPRESSION_OPENING_DELAY_SECONDS,
		"telegraph_identity": FIRE_TELEGRAPH_SUPPRESSION_BRACE,
		"telegraph_scale_multipliers": SUPPRESSION_TELEGRAPH_SCALE_MULTIPLIERS,
	},
}
const EVASIVE_MANEUVER_NONE: StringName = &"none"
const EVASIVE_MANEUVER_LATERAL_BREAK: StringName = &"lateral_break"
const LATERAL_BREAK_DURATION_SECONDS := 0.85
const LATERAL_BREAK_SPEED_MULTIPLIER := 1.3
const LATERAL_BREAK_LATERAL_WEIGHT := 0.92
const LATERAL_BREAK_RETREAT_WEIGHT := 0.28
const PRESSURE_TURN_CYCLE_INTERVAL := 3
const PRESSURE_TURN_DURATION_SECONDS := 0.9
const PRESSURE_TURN_SPEED_MULTIPLIER := 1.16
const PRESSURE_TURN_LATERAL_WEIGHT := 0.9
const PRESSURE_TURN_RETREAT_WEIGHT := 0.34
const PRESSURE_TURN_TELEGRAPH_LARGE_SCALE := 1.38
const PRESSURE_TURN_TELEGRAPH_SMALL_SCALE := 0.72
const PRESSURE_TURN_TELEGRAPH_ID: StringName = &"pressure_turn_side"

## ---------------------------------------------------------------- role tactics
##
## Three encounter-selectable postures that reuse this craft's *existing*
## authorities: the same `_physics_process` state machine, the same
## `_choose_motion_direction` steering, the same `projectile_fired` dispatch,
## and the same pair of charge lenses for the cue. Nothing here owns combat
## resolution, damage, or a HUD element.
##
## Each posture is readable before it commits and each one states the counter
## the player already has the controls for:
##
## * `bracket_squeeze` — two craft hold opposite flanks and then cut in
##   together. Countered by killing or driving off either half, or by breaking
##   out past the release range; both drop the pair to `broken` for the rest of
##   the activation.
## * `withdraw_repair` — a hurt craft breaks off, patches itself, and comes
##   back permanently damaged. Countered by chasing it down inside the silent
##   window, or by closing on it while it works so the patch is interrupted and
##   it returns with nothing.
## * `cover_peek` — a craft puts station geometry or debris between itself and
##   the player and only leans out to shoot. Countered by flanking until no
##   occluder is left, which forces it into the open.
const ROLE_TACTIC_NONE: StringName = &"none"
const ROLE_TACTIC_BRACKET_SQUEEZE: StringName = &"bracket_squeeze"
const ROLE_TACTIC_WITHDRAW_REPAIR: StringName = &"withdraw_repair"
const ROLE_TACTIC_COVER_PEEK: StringName = &"cover_peek"
const ROLE_TACTIC_IDS: Array[StringName] = [
	ROLE_TACTIC_BRACKET_SQUEEZE, ROLE_TACTIC_WITHDRAW_REPAIR, ROLE_TACTIC_COVER_PEEK,
]

const BRACKET_FALLBACK_HOLD_RANGE := 46.0
const BRACKET_CLOSE_RANGE := 92.0
const BRACKET_RELEASE_RANGE := 124.0
## A bracket has to *form* before it can close. The pair must hold opposite
## flanks for this long before either half commits, which is what makes the
## squeeze readable rather than a random lunge — and what lets a player who
## keeps moving through the pair prevent it from ever arming.
const BRACKET_FORM_SECONDS := 1.5
const BRACKET_SQUEEZE_DURATION_SECONDS := 2.2
const BRACKET_REARM_SECONDS := 2.2
const BRACKET_SQUEEZE_SPEED_MULTIPLIER := 1.35
const BRACKET_SQUEEZE_INWARD_WEIGHT := 0.96
const BRACKET_SQUEEZE_LATERAL_WEIGHT := 0.24
const BRACKET_CLOSING_TELEGRAPH_ID: StringName = &"bracket_side_lean"
const BRACKET_SQUEEZE_TELEGRAPH_ID: StringName = &"bracket_squeeze_tight"
const BRACKET_CLOSING_TELEGRAPH_SCALES := [1.26, 0.74]
const BRACKET_SQUEEZE_TELEGRAPH_SCALES := [0.62, 0.62]

const WITHDRAW_REPAIR_TRIGGER_HEALTH_RATIO := 0.45
const WITHDRAW_REPAIR_STANDOFF_METRES := 105.0
const WITHDRAW_REPAIR_MAX_WITHDRAW_SECONDS := 3.5
const WITHDRAW_REPAIR_SECONDS := 2.2
const WITHDRAW_REPAIR_INTERRUPT_RANGE := 30.0
const WITHDRAW_REPAIR_FRACTION := 0.28
const WITHDRAW_REPAIR_HEALTH_CEILING_RATIO := 0.7
const WITHDRAW_REPAIR_SPEED_MULTIPLIER := 1.3
const WITHDRAW_RETURN_SPEED_MULTIPLIER := 1.18
const WITHDRAW_TELEGRAPH_ID: StringName = &"withdraw_break_off"
const WITHDRAW_REPAIR_TELEGRAPH_ID: StringName = &"withdraw_field_repair"
const WITHDRAW_RETURN_TELEGRAPH_ID: StringName = &"withdraw_return_damaged"
const WITHDRAW_TELEGRAPH_SCALES := [1.5, 1.5]
const WITHDRAW_REPAIR_TELEGRAPH_SCALES := [1.5, 0.5]
const WITHDRAW_RETURN_TELEGRAPH_SCALES := [1.1, 1.1]

const COVER_STANDOFF_METRES := 26.0
const COVER_SEEK_TIMEOUT_SECONDS := 1.4
const COVER_HOLD_SECONDS := 1.15
const COVER_PEEK_SECONDS := 1.35
const COVER_REEVALUATE_SECONDS := 0.4
const COVER_ANCHOR_ARRIVAL_METRES := 8.0
const COVER_ANCHOR_HOLD_METRES := 3.2
const COVER_PEEK_LATERAL_WEIGHT := 0.94
const COVER_TELEGRAPH_ID: StringName = &"cover_hold_low"
const COVER_PEEK_TELEGRAPH_ID: StringName = &"cover_peek_side"
const COVER_HOLD_TELEGRAPH_SCALES := [0.5, 0.5]
const COVER_PEEK_TELEGRAPH_SCALES := [1.38, 0.64]
## Fixed probe basis (away-from-player, lateral, vertical) for the cover
## search. The candidate is accepted only when the existing world-layer ray
## says the target is occluded from it and the craft can reach it, so the
## occluder is whatever station geometry or debris actually stands there.
const COVER_PROBE_WEIGHTS := [
	Vector3(1.0, 0.0, 0.0),
	Vector3(0.75, 0.66, 0.0),
	Vector3(0.75, -0.66, 0.0),
	Vector3(0.2, 0.98, 0.0),
	Vector3(0.2, -0.98, 0.0),
	Vector3(0.7, 0.0, 0.72),
	Vector3(0.7, 0.0, -0.72),
	Vector3(-0.35, 0.94, 0.0),
	Vector3(-0.35, -0.94, 0.0),
]

## The paired gun housings are immutable presentation shells. Weapon authority
## remains on the root and its two muzzle markers; charge animation remains on
## the independent lens nodes. One bounded batch therefore preserves both
## visible copies while removing one renderer node and one surface submission.
const GUN_HOUSING_COPY_COUNT := 2
const GUN_HOUSING_POSITIONS := [
	Vector3(-2.65, -0.08, -4.35),
	Vector3(2.65, -0.08, -4.35),
]
const GUN_HOUSING_NAMES := ["PortGunHousing", "StarboardGunHousing"]

## Twin hot-vent collars banded around the existing gun shrouds. They are the
## defender's weapon-heat readout: dark and hidden on a cold gun, brightening
## shot by shot, at full heat for the forced vent, then fading back to cold as
## the gun recovers. One bounded batch and one shared emissive material carry
## both sides, and neither adds a texture or a light.
const HEAT_VENT_COPY_COUNT := 2
const HEAT_VENT_POSITIONS := [
	Vector3(-2.65, -0.08, -4.62),
	Vector3(2.65, -0.08, -4.62),
]
const HEAT_VENT_NAMES := ["PortGunHeatVent", "StarboardGunHeatVent"]
const HEAT_VENT_RADIUS := 0.47
const HEAT_VENT_HEIGHT := 0.14
## Peak emission on the hottest frame, and the lower ceiling used when the
## player has asked for reduced flash.
const HEAT_VENT_EMISSION_ENERGY := 5.4
const HEAT_VENT_REDUCED_FLASH_EMISSION_ENERGY := 1.9
## Destruction practical peak, and its reduced-flash cap (the same ceiling the
## hull destruction flash in `HeroDamagePresentation` uses).
const DESTRUCTION_LIGHT_PEAK := 10.0
const DESTRUCTION_REDUCED_FLASH_LIGHT_PEAK := 3.0
## Below this the gun reads as cold and the collars are simply not drawn.
const HEAT_VENT_VISIBLE_RATIO := 0.02

## The fixed amber charge-lens barrels are presentation-only peers around the
## independently animated telegraph spheres. One bounded batch preserves both
## authored apertures while removing one renderer node and one submission.
const CHARGE_LENS_COPY_COUNT := 2
const CHARGE_LENS_POSITIONS := [
	Vector3(-2.65, -0.08, -4.88),
	Vector3(2.65, -0.08, -4.88),
]
const CHARGE_LENS_NAMES := ["PortChargeLens", "StarboardChargeLens"]

## The mirrored engine-pod shells are immutable presentation stock. Their
## animated plume renderers and practical lights remain independent so staged
## damage and reuse can continue to drive each side without touching the batch.
const RANGE_ENGINE_POD_COPY_COUNT := 2
const RANGE_ENGINE_POD_POSITIONS := [
	Vector3(-2.67, 0.05, 3.1),
	Vector3(2.67, 0.05, 3.1),
]
const RANGE_ENGINE_POD_NAMES := ["PortEnginePod", "StarboardEnginePod"]

## The forward prongs are the same y-symmetric formed spar reflected across X. A
## 180-degree Z rotation performs that reflection together with an invisible Y
## reflection, retaining proper winding/normals while both ordinary renderers
## share the port-authored immutable ArrayMesh.
const FORWARD_PRONG_SIZE := Vector3(1.18, 0.72, 8.115)
const FORWARD_PRONG_SKEW := 0.025
const FORWARD_PRONG_POSITIONS := [
	Vector3(-2.65, -0.02, -0.65),
	Vector3(2.65, -0.02, -0.65),
]

@export_category("Defense craft")
@export_range(1.0, 1000.0, 1.0) var maximum_health := 85.0
@export_range(10.0, 160.0, 1.0) var cruise_speed := 38.0
@export_range(10.0, 200.0, 1.0) var chase_speed := 58.0
@export_range(1.0, 100.0, 1.0) var acceleration := 29.0
@export_range(10.0, 240.0, 1.0) var turn_speed_degrees := 94.0

@export_category("Tactics")
@export_range(10.0, 200.0, 1.0) var preferred_range := 52.0
@export_range(5.0, 100.0, 1.0) var retreat_range := 24.0
@export_range(20.0, 400.0, 1.0) var engagement_range := 170.0
@export_range(0.1, 3.0, 0.05) var telegraph_time := 0.62
@export_range(0.2, 8.0, 0.05) var weapon_cooldown := 1.55
@export_range(20.0, 400.0, 1.0) var projectile_speed := 135.0

@export_category("Residency")
## Production craft that wait dormant in a resident scene set this so their
## visual subtree leaves the scene tree while stood down and returns on the next
## activation (Phase 10 §2 resident ceilings). The body, colliders, muzzles,
## cues, damage and combat registration and identity never leave. Fixtures keep
## the default and always see the subtree. Clearing it restores the subtree.
@export var release_visuals_while_dormant := false:
	set(value):
		release_visuals_while_dormant = value
		if value:
			_schedule_dormant_presentation_release()
		else:
			_restore_dormant_presentation()

## Instance-owned, so the meshes are freed with the craft and never outlive it.
var _chamfered_cylinder_cache: Dictionary = {}
var _active := false
var _encounter_movement_frame: Node3D
var _encounter_movement_bounds := AABB()
var _built := false
var _hull_damage: RangeOpponentComponentDamageAdapter
var _damage_audio_binding: RefCounted
var _elapsed := 0.0
var _cooldown_remaining := 0.0
var _telegraph_remaining := 0.0
var _firing_pattern_id: StringName = FIRE_PATTERN_SINGLE_SHOT
var _pattern_projectiles_remaining := 0
var _pattern_interval_remaining := 0.0
var _activation_generation := 0
var _evasive_maneuver_id: StringName = EVASIVE_MANEUVER_NONE
var _evasive_maneuver_state: StringName = &"idle"
var _evasive_maneuver_elapsed_seconds := 0.0
var _evasive_maneuver_direction_sign := 1.0
var _evasive_maneuver_consumed_generation := -1
var _evasive_maneuver_last_mobility := 1.0
var _pressure_turn_state: StringName = &"idle"
var _pressure_turn_elapsed_seconds := 0.0
var _pressure_turn_direction_sign := 1.0
var _pressure_turn_completed_cycles := 0
var _pressure_turn_last_mobility := 1.0
var _pressure_turn_automatic_enabled := true
var _role_tactic_id: StringName = ROLE_TACTIC_NONE
var _role_tactic_state: StringName = &"idle"
var _role_tactic_elapsed_seconds := 0.0
var _role_tactic_generation := -1
var _role_tactic_counter_reason: StringName = &""
var _bracket_side_sign := 1.0
var _bracket_partner: Node3D
var _bracket_squeeze_count := 0
var _bracket_rearm_remaining := 0.0
var _withdraw_repair_consumed := false
var _withdraw_repair_interrupted := false
var _withdraw_repair_restored_health := 0.0
var _cover_anchor := Vector3.ZERO
var _cover_anchor_valid := false
var _cover_peek_sign := 1.0
var _cover_probe_remaining := 0.0
var _cover_seek_elapsed_seconds := 0.0
var _cover_peek_count := 0
var _cover_exposed_count := 0
var _orbit_sign := 1.0
var _target: Node3D
var _alternate_muzzle := false
var _destruction_time := 0.0
var _last_motion_direction := Vector3.FORWARD
var _bank_angle := 0.0
var _pending_spawn_transform := Transform3D.IDENTITY
var _apply_spawn_on_ready := false
var _target_aim_shape: CollisionShape3D

var _visual_root: Node3D
var _muzzle_port: Marker3D
var _muzzle_starboard: Marker3D
var _warning_light: OmniLight3D
var _warning_lenses: Array[MeshInstance3D] = []
var _pressure_shell_meshes: Dictionary = {}
var _weapon_telegraph_mesh: SphereMesh
var _engine_glows: Array[MeshInstance3D] = []
var _engine_lights: Array[OmniLight3D] = []
var _materials: Dictionary = {}
var _spark_particle_mesh: BoxMesh
var _smoke_particle_mesh: QuadMesh
var _damage_sparks: CPUParticles3D
var _damage_smoke: CPUParticles3D
var _weapon_damage_sparks: CPUParticles3D
var _sensor_damage_light: OmniLight3D
var _presented_sensor_damage_stage: StringName = &"nominal"
var _presented_engine_damage_stage: StringName = &"nominal"
var _presented_engine_performance_multiplier := 1.0
var _destruction_root: Node3D
var _destruction_light: OmniLight3D
var _debris: Dictionary = {}
var _transient_effects: Dictionary = {}
var _destruction_generation := 0
var _tearing_down := false
var _pending_damage_presentations: Dictionary = {}
var _pending_damage_presentation_order: Array[int] = []
var _pending_terminal_presentation_sequence := -1
var _presented_component_generation := 0
var _heat_vent_batch: MultiMeshInstance3D
var _weapon_heat_vents_enabled := false
var _presented_heat_ratio := 0.0
var _weapon_heat_locked := false
var _weapon_heat_lockout_remaining := 0.0
var _heat_lockout_announced := false
var _heat_lockout_dry_fire_count := 0
var _reduced_flash := false
var _presentation_released := false
var _presentation_release_pending := false
var _presentation_release_index := -1


func _enter_tree() -> void:
	_tearing_down = false
	if _built:
		call_deferred("_refresh_retained_particle_visibility")


func _ready() -> void:
	# GameFlow already binds its one production defender by this exact stable
	# node identity. Generic range-opponent fixtures, station raiders and derived
	# archetypes keep their authored tactics unless explicitly promoted to it.
	_pressure_turn_automatic_enabled = (
		_pressure_turn_automatic_enabled and name == &"RangeOpponent"
	)
	# The hot-vent collars belong to the one production defender whose registered
	# gun authors a heat envelope. Derived archetypes and roster raiders keep their
	# existing renderer, material and triangle budgets untouched.
	_weapon_heat_vents_enabled = name == &"RangeOpponent"
	_ensure_hull_damage_adapter()
	_bind_damage_audio()
	_build_interceptor()
	_ensure_weapon_component_damage_presentation()
	_ensure_sensor_component_damage_presentation()
	if _active:
		if _apply_spawn_on_ready:
			global_transform = _pending_spawn_transform
			global_basis = global_basis.orthonormalized()
			_apply_spawn_on_ready = false
	else:
		deactivate()
	# Retained particle render instances finish registering after their owner is
	# ready. Reassert the resolved stage once registration completes so a dormant
	# opponent cannot submit a default or stale particle buffer for an early frame.
	call_deferred("_refresh_retained_particle_visibility")


func _exit_tree() -> void:
	clear_encounter_movement_bounds()
	_tearing_down = true
	_unbind_damage_audio()
	_clear_destruction_effects()


func _physics_process(delta: float) -> void:
	if not _active:
		return
	var modifiers := get_operational_modifiers()
	var mobility := clampf(float(modifiers.get("mobility_multiplier", 0.0)), 0.0, 1.0)
	_elapsed += delta
	_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
	var aware_target := _has_target_awareness(modifiers)
	if not aware_target:
		_telegraph_remaining = 0.0
		_clear_pending_pattern_projectiles()
		_cancel_evasive_maneuver(&"target_awareness_lost")
		_cancel_pressure_turn(&"target_awareness_lost")
		velocity = velocity.move_toward(Vector3.ZERO, acceleration * mobility * 0.45 * delta)
		velocity = _bound_encounter_velocity(velocity, delta)
		move_and_slide()
		return

	var target_position := _get_target_aim_position()
	var offset := target_position - global_position
	var distance := offset.length()
	if distance <= 0.001:
		return
	var target_direction := offset / distance
	_update_role_tactic_state(delta, modifiers, distance, target_position)
	_update_evasive_maneuver_state(delta, modifiers)
	_update_pressure_turn_state(delta, modifiers)
	var desired_direction := _choose_motion_direction(target_direction, distance)
	desired_direction = _avoid_world_geometry(desired_direction)
	_last_motion_direction = desired_direction
	var desired_speed := chase_speed if distance > preferred_range * 1.65 else cruise_speed
	if _evasive_maneuver_state == &"active":
		desired_speed = maxf(cruise_speed, chase_speed * 0.8) * LATERAL_BREAK_SPEED_MULTIPLIER
	elif _pressure_turn_state == &"active":
		desired_speed = maxf(cruise_speed, chase_speed * 0.72) * PRESSURE_TURN_SPEED_MULTIPLIER
	if _role_tactic_holds_station():
		desired_speed = 0.0
	else:
		desired_speed *= _role_tactic_speed_multiplier()
	desired_speed *= mobility
	velocity = velocity.move_toward(
		desired_direction * desired_speed,
		acceleration * mobility * delta
	)
	_update_attitude(target_direction, delta)
	velocity = _bound_encounter_velocity(velocity, delta)
	move_and_slide()
	_resolve_slide_collisions()
	_update_weapon(target_position, target_direction, distance, delta)


func _process(delta: float) -> void:
	_update_presentation(delta)
	if _destruction_time > 0.0:
		_destruction_time = maxf(0.0, _destruction_time - delta)
		if _destruction_light != null:
			var normalized_time := _destruction_time / 0.72
			_destruction_light.light_energy = (
				_destruction_light_peak() * normalized_time * normalized_time
			)
			_destruction_light.omni_range = 7.0 + 8.0 * (1.0 - normalized_time)
			if _destruction_time <= 0.0:
				_destruction_light.queue_free()
				_destruction_light = null
	if (
		not _active
		and _pending_terminal_presentation_sequence < 0
		and _destruction_time <= 0.0
		and _debris.is_empty()
	):
		visible = false
		_schedule_dormant_presentation_release()


## An encounter may bound its own roster's movement in its local frame. Other
## opponents retain their ordinary unbounded steering and coast.
func set_encounter_movement_bounds(frame: Node3D, local_bounds: AABB) -> bool:
	if not is_instance_valid(frame) or not frame.is_inside_tree() \
		or frame.is_queued_for_deletion() or not frame.is_ancestor_of(self) \
		or not local_bounds.position.is_finite() or not local_bounds.size.is_finite() \
		or local_bounds.size.x <= 0.0 or local_bounds.size.y <= 0.0 or local_bounds.size.z <= 0.0:
		return false
	_encounter_movement_frame = frame
	_encounter_movement_bounds = local_bounds
	return true


func clear_encounter_movement_bounds() -> void:
	_encounter_movement_frame = null
	_encounter_movement_bounds = AABB()


func _bound_encounter_velocity(step_velocity: Vector3, delta: float) -> Vector3:
	if not is_instance_valid(_encounter_movement_frame) \
		or not _encounter_movement_frame.is_inside_tree() \
		or _encounter_movement_frame.is_queued_for_deletion() \
		or not _encounter_movement_frame.is_ancestor_of(self) \
		or not is_finite(delta) or delta <= 0.0 or not step_velocity.is_finite():
		return step_velocity
	var frame := _encounter_movement_frame.global_transform
	if not frame.is_finite() or is_zero_approx(frame.basis.determinant()):
		return step_velocity
	var local_origin := frame.affine_inverse() * global_position
	# Never pull an externally placed or invalid origin back into the arena.
	# The encounter's existing public abort remains responsible for those exits.
	if not local_origin.is_finite() or not _encounter_movement_bounds.has_point(local_origin):
		return step_velocity
	var local_velocity := frame.basis.inverse() * step_velocity
	# AABB excludes its upper face. Leave a solver-sized numerical margin there
	# without introducing motion when an already-valid origin is near an edge.
	var margin := maxf(safe_margin, 0.001)
	for axis in 3:
		var inset := minf(margin, _encounter_movement_bounds.size[axis] * 0.25)
		var lower := _encounter_movement_bounds.position[axis] + inset
		var upper := _encounter_movement_bounds.end[axis] - inset
		var minimum_speed := minf(0.0, (lower - local_origin[axis]) / delta)
		var maximum_speed := maxf(0.0, (upper - local_origin[axis]) / delta)
		local_velocity[axis] = clampf(local_velocity[axis], minimum_speed, maximum_speed)
	return frame.basis * local_velocity


## Assigns the craft that the range defender should pursue and engage.
func set_target(target: Node3D) -> void:
	_target = target if _is_live_target(target) else null
	_target_aim_shape = null
	if _target == null:
		return
	for candidate in _target.find_children("*", "CollisionShape3D", true, false):
		var collision_shape := candidate as CollisionShape3D
		if is_strikable_aim_shape(collision_shape):
			_target_aim_shape = collision_shape
			break


## True for a shape a weapon's hitscan or arrival sweep can actually strike: an
## enabled shape owned by a collision object on a hitscan-queried layer. Ships
## also carry interaction volumes (the boarding sphere sits metres beside the
## hull on the INTERACTABLE layer, ahead of the hull shapes in tree order) that
## no shot can hit; aiming at one of those fires past a narrow craft.
static func is_strikable_aim_shape(shape: CollisionShape3D) -> bool:
	if shape == null or shape.disabled or shape.shape == null:
		return false
	var owner_object := shape.get_parent() as CollisionObject3D
	return owner_object != null \
		and (owner_object.collision_layer & PhysicsLayers.HITSCAN_QUERY_MASK) != 0


func _get_target_aim_position() -> Vector3:
	if (
		is_instance_valid(_target_aim_shape)
		and _target_aim_shape.is_inside_tree()
		and not _target_aim_shape.is_queued_for_deletion()
		and not _target_aim_shape.disabled
	):
		return _target_aim_shape.global_position
	return _target.global_position if _has_current_target() else global_position - global_basis.z


func _has_current_target() -> bool:
	return _is_live_target(_target)


## Nominal sensors preserve the established coordinator-owned target assignment.
## Once damaged, awareness becomes a bounded range consequence: the opponent
## retains target identity but cannot pursue or fire until that craft returns to
## its degraded detection envelope. ComponentDamageModel remains data-only.
func _has_target_awareness(modifiers: Dictionary = {}) -> bool:
	if not _has_current_target():
		return false
	var resolved_modifiers := modifiers if not modifiers.is_empty() else get_operational_modifiers()
	var targeting_modifier := clampf(
		float(resolved_modifiers.get("targeting_multiplier", 0.0)),
		0.0,
		1.0
	)
	if targeting_modifier <= 0.0 or bool(resolved_modifiers.get("targeting_disabled", true)):
		return false
	if is_equal_approx(targeting_modifier, 1.0):
		return true
	var awareness_range := engagement_range * lerpf(0.75, 1.75, targeting_modifier)
	return global_position.distance_squared_to(_get_target_aim_position()) <= awareness_range * awareness_range


func _is_live_target(target: Node3D) -> bool:
	return is_instance_valid(target) and target.is_inside_tree() and not target.is_queued_for_deletion()


## Restores the interceptor and places it at a world-space spawn transform.
func activate(spawn_transform: Transform3D) -> Dictionary:
	return activate_with_result(spawn_transform)


## Typed, fail-closed activation seam for lifecycle owners that need acceptance
## evidence. Existing valid callers may continue to ignore the detached result.
func activate_with_result(spawn_transform: Transform3D) -> Dictionary:
	_ensure_hull_damage_adapter()
	if _damage_audio_binding != null:
		_damage_audio_binding.reset_for_reuse()
	var reset_result := _hull_damage.reset_for_reuse(maximum_health)
	if not bool(reset_result.get("accepted", false)):
		return {
			"accepted": false,
			"reason": reset_result.get("reason", &"damage_model_reset_rejected"),
			"damage_model": reset_result.duplicate(true),
		}.duplicate(true)
	_restore_dormant_presentation()
	_build_interceptor()
	_ensure_weapon_component_damage_presentation()
	_ensure_sensor_component_damage_presentation()
	_clear_destruction_effects()
	var clean_spawn := spawn_transform
	clean_spawn.basis = clean_spawn.basis.orthonormalized()
	if is_inside_tree():
		global_transform = clean_spawn
		_apply_spawn_on_ready = false
	else:
		# Preserve world-space activation semantics if a coordinator prepares the
		# encounter before adding this instance to its transformed parent.
		_pending_spawn_transform = clean_spawn
		_apply_spawn_on_ready = true
	velocity = Vector3.ZERO
	_active = true
	_activation_generation += 1
	_evasive_maneuver_id = EVASIVE_MANEUVER_NONE
	_evasive_maneuver_state = &"idle"
	_evasive_maneuver_elapsed_seconds = 0.0
	_evasive_maneuver_last_mobility = 1.0
	_reset_pressure_turn_tactic()
	_reset_role_tactic_for_activation()
	# A regenerated or reused hull starts its new epoch with a cold gun.
	_reset_weapon_heat_presentation()
	visible = true
	_visual_root.visible = true
	# The interceptor is both a physical ship body and a damageable hitscan target.
	# Keeping both bits makes ship-to-ship collision reciprocal while preserving
	# the dedicated Target query used by the current combat presentation path.
	collision_layer = SHIP_LAYER | TARGET_LAYER
	collision_mask = WORLD_LAYER | SHIP_LAYER
	_elapsed = 0.0
	_cooldown_remaining = 0.85
	_telegraph_remaining = 0.0
	_clear_pending_pattern_projectiles()
	_alternate_muzzle = false
	_orbit_sign = 1.0 if spawn_transform.origin.x >= 0.0 else -1.0
	_bank_angle = 0.0
	_visual_root.rotation = Vector3.ZERO
	_restore_component_damage_presentation_after_reset(reset_result)
	health_changed.emit(get_health(), get_maximum_health())
	return {
		"accepted": true,
		"reason": &"activated",
		"health": get_health(),
		"maximum_health": get_maximum_health(),
		"damage_model": reset_result.duplicate(true),
		"recovery": get_component_recovery_report(),
	}.duplicate(true)


## Removes the craft from play without producing a destruction effect.
func deactivate() -> void:
	_active = false
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_telegraph_remaining = 0.0
	_cooldown_remaining = 0.0
	_clear_pending_pattern_projectiles()
	_clear_evasive_maneuver_configuration(&"deactivated")
	_reset_pressure_turn_tactic()
	_clear_role_tactic(&"deactivated")
	_reset_weapon_heat_presentation()
	_clear_component_damage_presentation()
	if _visual_root != null:
		_visual_root.visible = true
	_clear_destruction_effects()
	visible = false
	_schedule_dormant_presentation_release()


# --- Dormant presentation residency (Phase 10 §2) (begin) --------------------

## The craft's visual root whether or not it is currently in the scene tree.
## Content and audits that restyle or read the presentation while the craft is
## dormant use this instead of a child-path lookup.
func get_presentation_root() -> Node3D:
	return _visual_root if is_instance_valid(_visual_root) else null


## True while the visual root is attached to this craft.
func is_presentation_resident() -> bool:
	return is_instance_valid(_visual_root) and not _presentation_released


## Every descendant this craft owns, including a released visual root and its
## subtree. Presentation audits count and path nodes through this so a dormant
## craft whose root is parked out of the tree still audits the same subtree.
func find_owned_descendants() -> Array[Node]:
	var nodes := find_children("*", "", true, false)
	if _presentation_released and is_instance_valid(_visual_root) \
			and _visual_root.get_parent() == null:
		nodes.append(_visual_root)
		nodes.append_array(_visual_root.find_children("*", "", true, false))
	return nodes


## The path from this craft to an owned node, as it reads while attached.
func get_owned_path_to(node: Node) -> String:
	if _presentation_released and is_instance_valid(_visual_root) \
			and (node == _visual_root or _visual_root.is_ancestor_of(node)):
		return String(_visual_root.name) if node == _visual_root \
			else "%s/%s" % [_visual_root.name, _visual_root.get_path_to(node)]
	return str(get_path_to(node))


func _notification(what: int) -> void:
	# A released visual root is an orphan this craft still owns.
	if what == NOTIFICATION_PREDELETE and _presentation_released:
		_presentation_released = false
		if is_instance_valid(_visual_root) and _visual_root.get_parent() == null:
			_visual_root.free()
		_visual_root = null


func _can_release_dormant_presentation() -> bool:
	return (
		release_visuals_while_dormant
		and _built
		and not _active
		and not _presentation_released
		and is_instance_valid(_visual_root)
		and _visual_root.get_parent() == self
		and _pending_terminal_presentation_sequence < 0
		and _destruction_time <= 0.0
		and _debris.is_empty()
		and not is_queued_for_deletion()
	)


## Deferred so `_ready`, `deactivate()` from a tree notification and a derived
## `deactivate()` that finishes after `super()` all complete first; the release
## re-checks every condition when it runs.
func _schedule_dormant_presentation_release() -> void:
	if _presentation_release_pending or not _can_release_dormant_presentation():
		return
	_presentation_release_pending = true
	call_deferred(&"_release_dormant_presentation")


func _release_dormant_presentation() -> void:
	_presentation_release_pending = false
	if not _can_release_dormant_presentation():
		return
	_presentation_release_index = _visual_root.get_index()
	remove_child(_visual_root)
	_presentation_released = true


func _restore_dormant_presentation() -> void:
	if not _presentation_released:
		return
	_presentation_released = false
	if not is_instance_valid(_visual_root):
		_visual_root = null
		return
	add_child(_visual_root)
	if _presentation_release_index >= 0 and _presentation_release_index < get_child_count():
		move_child(_visual_root, _presentation_release_index)
	_presentation_release_index = -1

# --- Dormant presentation residency (Phase 10 §2) (end) ----------------------


## Applies hull damage immediately, with optional sequence-keyed presentation delay.
## Authority (health, collision, activity and destruction notification) is never
## deferred. Combat presentation may wait for the matching travelling pulse.
func apply_damage(
	amount: float,
	hit_position: Vector3 = Vector3.ZERO,
	sequence: int = -1,
	defer_visuals: bool = false
	) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	var before_health := get_health()
	if not _active or before_health <= 0.0:
		return
	var damage_result := _hull_damage.apply_hull_damage(amount, maximum_health)
	if not bool(damage_result.get("accepted", false)):
		return
	var current_health := float(damage_result.get("current_health", before_health))
	var terminal := current_health <= 0.0
	var effect_pose := global_transform
	effect_pose.basis = effect_pose.basis.orthonormalized()
	var presentation := {
		"sequence": sequence,
		"activation_generation": _activation_generation,
		"hit_position": hit_position,
		"health": current_health,
		"terminal": terminal,
		"effect_pose": effect_pose,
		"inherited_velocity": velocity,
	}
	var damage_snapshot := _hull_damage.get_snapshot()
	var damage_model := damage_snapshot.get("model", {}) as Dictionary
	presentation["damage_generation"] = int(damage_model.get("generation", 0))
	presentation["damage_sequence"] = int(damage_model.get("last_damage_sequence", -1))
	presentation["damage_revision"] = int(damage_model.get("revision", 0))
	if defer_visuals and sequence >= 0:
		_queue_damage_presentation(sequence, presentation)
	else:
		_clear_pending_damage_presentations()
		_present_damage_record(presentation)
	health_changed.emit(current_health, get_maximum_health())
	if terminal:
		_destroy_interceptor(effect_pose.origin)


func get_health() -> float:
	return _hull_damage.get_health() if _hull_damage != null else 0.0

func get_damage_audio_binding() -> RefCounted:
	return _damage_audio_binding

func _bind_damage_audio() -> void:
	_unbind_damage_audio()
	_damage_audio_binding = RangeOpponentDamageAudioBindingType.new()
	_damage_audio_binding.attach(self)

func _unbind_damage_audio() -> void:
	if _damage_audio_binding != null:
		_damage_audio_binding.detach()
	_damage_audio_binding = null


func get_maximum_health() -> float:
	return _hull_damage.get_maximum_health() if _hull_damage != null else maximum_health


func get_component_damage_snapshot() -> Dictionary:
	if _hull_damage == null:
		return {}
	var snapshot := _hull_damage.get_snapshot()
	snapshot["configuration_current"] = _hull_damage.configuration_matches(maximum_health)
	return snapshot.duplicate(true)


## Detached component consequences for this craft's existing movement, weapon,
## and aim authorities to consume. The damage model never performs those acts.
func get_operational_modifiers() -> Dictionary:
	return _hull_damage.get_operational_modifiers() if _hull_damage != null else {}


func is_active() -> bool:
	return _active


## Selects one bounded cadence while retaining the existing telegraph, component
## consequences and projectile signal as the only weapon-dispatch authority.
func configure_firing_pattern(pattern_id: StringName) -> Dictionary:
	if not FIRE_PATTERN_PROFILES.has(pattern_id):
		return {
			"accepted": false,
			"reason": &"unknown_firing_pattern",
			"pattern_id": _firing_pattern_id,
		}.duplicate(true)
	# Explicit encounter-role cadence supersedes the base defender's automatic
	# pressure turn for this retained instance, including across activation reuse.
	_pressure_turn_automatic_enabled = false
	_reset_pressure_turn_tactic()
	if pattern_id == _firing_pattern_id:
		return {
			"accepted": true,
			"reason": &"firing_pattern_unchanged",
			"pattern_id": _firing_pattern_id,
		}.duplicate(true)
	_firing_pattern_id = pattern_id
	_telegraph_remaining = 0.0
	_clear_pending_pattern_projectiles()
	if _active and pattern_id != FIRE_PATTERN_SINGLE_SHOT:
		var opening_delay := float(
			(FIRE_PATTERN_PROFILES[pattern_id] as Dictionary).opening_delay_seconds
		)
		_cooldown_remaining = minf(_cooldown_remaining, opening_delay)
	return {
		"accepted": true,
		"reason": &"firing_pattern_configured",
		"pattern_id": _firing_pattern_id,
	}.duplicate(true)


func get_firing_pattern_snapshot() -> Dictionary:
	var profile := FIRE_PATTERN_PROFILES.get(
		_firing_pattern_id,
		FIRE_PATTERN_PROFILES[FIRE_PATTERN_SINGLE_SHOT]
	) as Dictionary
	return {
		"pattern_id": _firing_pattern_id,
		"projectile_count_per_cycle": int(profile.projectile_count),
		"maximum_projectiles_per_cycle": MAX_PATTERN_PROJECTILES_PER_CYCLE,
		"interval_seconds": float(profile.interval_seconds),
		"cooldown_multiplier": float(profile.cooldown_multiplier),
		"pre_discharge_telegraph_id": StringName(profile.telegraph_identity),
		"pre_discharge_scale_multipliers": (
			_get_firing_pattern_telegraph_scale_multipliers()
		),
		"pre_discharge_uses_static_geometry": true,
		"pre_discharge_color_only": false,
		"pre_discharge_motion_added": false,
		"pending_projectile_count": _pattern_projectiles_remaining,
		"pending_interval_seconds": _pattern_interval_remaining,
		"cooldown_remaining_seconds": _cooldown_remaining,
		"uses_existing_projectile_signal": true,
		"combat_authority": false,
		"damage_authority": false,
	}.duplicate(true)


## Arms one deterministic role maneuver for the current activation only. The
## activation ledger prevents repeated snapshots or tree re-entry from replaying
## movement that the player has already read and responded to.
func configure_evasive_maneuver(maneuver_id: StringName) -> Dictionary:
	if maneuver_id not in [EVASIVE_MANEUVER_NONE, EVASIVE_MANEUVER_LATERAL_BREAK]:
		return {
			"accepted": false,
			"reason": &"unknown_evasive_maneuver",
			"maneuver_id": _evasive_maneuver_id,
		}.duplicate(true)
	if maneuver_id == EVASIVE_MANEUVER_NONE:
		_clear_evasive_maneuver_configuration(&"role_cleared")
		return {
			"accepted": true,
			"reason": &"evasive_maneuver_cleared",
			"maneuver_id": _evasive_maneuver_id,
		}.duplicate(true)
	if not _active:
		return {
			"accepted": false,
			"reason": &"opponent_inactive",
			"maneuver_id": _evasive_maneuver_id,
		}.duplicate(true)
	if _evasive_maneuver_consumed_generation == _activation_generation:
		return {
			"accepted": true,
			"reason": &"evasive_maneuver_already_consumed",
			"maneuver_id": _evasive_maneuver_id,
		}.duplicate(true)
	_evasive_maneuver_id = maneuver_id
	_evasive_maneuver_state = &"active"
	_evasive_maneuver_elapsed_seconds = 0.0
	_evasive_maneuver_direction_sign = 1.0 if _orbit_sign >= 0.0 else -1.0
	_evasive_maneuver_consumed_generation = _activation_generation
	_evasive_maneuver_last_mobility = clampf(
		float(get_operational_modifiers().get("mobility_multiplier", 0.0)),
		0.0,
		1.0
	)
	return {
		"accepted": true,
		"reason": &"evasive_maneuver_started",
		"maneuver_id": _evasive_maneuver_id,
	}.duplicate(true)


func get_evasive_maneuver_snapshot() -> Dictionary:
	return {
		"maneuver_id": _evasive_maneuver_id,
		"state_id": _evasive_maneuver_state,
		"activation_generation": _activation_generation,
		"consumed_activation_generation": _evasive_maneuver_consumed_generation,
		"elapsed_seconds": _evasive_maneuver_elapsed_seconds,
		"duration_seconds": LATERAL_BREAK_DURATION_SECONDS,
		"remaining_seconds": maxf(
			0.0,
			LATERAL_BREAK_DURATION_SECONDS - _evasive_maneuver_elapsed_seconds
		),
		"direction_sign": _evasive_maneuver_direction_sign,
		"last_mobility_multiplier": _evasive_maneuver_last_mobility,
		"speed_multiplier": LATERAL_BREAK_SPEED_MULTIPLIER,
		"uses_existing_movement_authority": true,
		"combat_authority": false,
		"damage_authority": false,
	}.duplicate(true)


## Every third successful base single-shot cycle announces and performs one
## short outward turn before settling into the opposite orbit. The cue reuses
## the two fixed charge spheres with unequal static scale: it remains readable
## without color or presentation motion, while movement and projectile dispatch
## stay on this craft's existing authorities.
func get_pressure_turn_snapshot() -> Dictionary:
	var cycles_until_turn := PRESSURE_TURN_CYCLE_INTERVAL - (
		_pressure_turn_completed_cycles % PRESSURE_TURN_CYCLE_INTERVAL
	)
	if _pressure_turn_state == &"telegraph":
		cycles_until_turn = 0
	return {
		"tactic_id": &"pressure_turn",
		"state_id": _pressure_turn_state,
		"automatic_enabled": _pressure_turn_automatic_enabled,
		"activation_generation": _activation_generation,
		"completed_single_shot_cycles": _pressure_turn_completed_cycles,
		"cycles_until_turn": cycles_until_turn,
		"cycle_interval": PRESSURE_TURN_CYCLE_INTERVAL,
		"elapsed_seconds": _pressure_turn_elapsed_seconds,
		"duration_seconds": PRESSURE_TURN_DURATION_SECONDS,
		"remaining_seconds": maxf(
			0.0,
			PRESSURE_TURN_DURATION_SECONDS - _pressure_turn_elapsed_seconds
		),
		"direction_sign": _pressure_turn_direction_sign,
		"last_mobility_multiplier": _pressure_turn_last_mobility,
		"speed_multiplier": PRESSURE_TURN_SPEED_MULTIPLIER,
		"pre_discharge_telegraph_id": PRESSURE_TURN_TELEGRAPH_ID,
		"pre_discharge_scale_multipliers": _get_pressure_turn_telegraph_multipliers(),
		"pre_discharge_uses_static_geometry": true,
		"pre_discharge_color_only": false,
		"pre_discharge_motion_added": false,
		"uses_existing_movement_authority": true,
		"uses_existing_projectile_signal": true,
		"combat_authority": false,
		"damage_authority": false,
	}.duplicate(true)


## Selects one bounded role posture for this craft. The posture supersedes the
## base defender's automatic pressure turn, is cleared by activation reuse and
## by destruction, and never becomes a second combat, damage or HUD authority.
##
## `options` accepts `side_sign` (which flank a bracket half takes) and
## `partner` (the other half of a bracket pair). Both are ignored by the other
## postures.
func configure_role_tactic(tactic_id: StringName, options: Dictionary = {}) -> Dictionary:
	if tactic_id == ROLE_TACTIC_NONE:
		_clear_role_tactic(&"role_cleared")
		return {
			"accepted": true,
			"reason": &"role_tactic_cleared",
			"tactic_id": _role_tactic_id,
			"state_id": _role_tactic_state,
		}.duplicate(true)
	if tactic_id not in ROLE_TACTIC_IDS:
		return {
			"accepted": false,
			"reason": &"unknown_role_tactic",
			"tactic_id": _role_tactic_id,
			"state_id": _role_tactic_state,
		}.duplicate(true)
	# An explicit role posture owns this craft's cadence decisions for the rest
	# of the activation, exactly as an explicit firing pattern already does.
	_pressure_turn_automatic_enabled = false
	_reset_pressure_turn_tactic()
	var partner := options.get("partner") as Node3D
	if partner != null:
		_bracket_partner = partner
	if options.has("side_sign"):
		var requested_sign := float(options.get("side_sign", 1.0))
		_bracket_side_sign = -1.0 if requested_sign < 0.0 else 1.0
	if (
		tactic_id == _role_tactic_id
		and _role_tactic_generation == _activation_generation
		and _role_tactic_state != &"idle"
	):
		return {
			"accepted": true,
			"reason": &"role_tactic_unchanged",
			"tactic_id": _role_tactic_id,
			"state_id": _role_tactic_state,
		}.duplicate(true)
	_role_tactic_id = tactic_id
	_role_tactic_generation = _activation_generation
	_role_tactic_elapsed_seconds = 0.0
	_role_tactic_counter_reason = &""
	_bracket_squeeze_count = 0
	_bracket_rearm_remaining = 0.0
	_withdraw_repair_consumed = false
	_withdraw_repair_interrupted = false
	_withdraw_repair_restored_health = 0.0
	_cover_anchor = Vector3.ZERO
	_cover_anchor_valid = false
	_cover_probe_remaining = 0.0
	_cover_seek_elapsed_seconds = 0.0
	_cover_peek_count = 0
	_cover_exposed_count = 0
	match tactic_id:
		ROLE_TACTIC_BRACKET_SQUEEZE:
			_role_tactic_state = &"closing"
		ROLE_TACTIC_WITHDRAW_REPAIR:
			_role_tactic_state = &"engaged"
		ROLE_TACTIC_COVER_PEEK:
			_role_tactic_state = &"seeking_cover"
	return {
		"accepted": true,
		"reason": &"role_tactic_configured",
		"tactic_id": _role_tactic_id,
		"state_id": _role_tactic_state,
	}.duplicate(true)


## Names the other half of a bracket pair. The partner is read for liveness and
## world position only; neither craft drives the other's physics or weapon.
func set_bracket_partner(partner: Node3D) -> void:
	_bracket_partner = partner


func get_role_tactic_snapshot() -> Dictionary:
	return {
		"tactic_id": _role_tactic_id,
		"state_id": _role_tactic_state,
		"activation_generation": _activation_generation,
		"configured_activation_generation": _role_tactic_generation,
		"elapsed_seconds": _role_tactic_elapsed_seconds,
		"countered": _role_tactic_state in [&"broken", &"exposed"],
		"counter_reason": _role_tactic_counter_reason,
		"suppresses_fire": _role_tactic_suppresses_fire(),
		"holds_station": _role_tactic_holds_station(),
		"pre_discharge_telegraph_id": _get_role_tactic_telegraph_identity(),
		"pre_discharge_scale_multipliers": _get_role_tactic_telegraph_multipliers(),
		"pre_discharge_uses_static_geometry": true,
		"pre_discharge_color_only": false,
		"pre_discharge_motion_added": false,
		"telegraphing": _role_tactic_is_telegraphing(),
		"bracket": {
			"side_sign": _bracket_side_sign,
			"partner_instance_id": (
				_bracket_partner.get_instance_id()
				if is_instance_valid(_bracket_partner) else 0
			),
			"partner_engaged": _bracket_partner_engaged(),
			"squeeze_count": _bracket_squeeze_count,
			"rearm_remaining_seconds": _bracket_rearm_remaining,
			"hold_range_metres": _bracket_hold_range(),
			"close_range_metres": BRACKET_CLOSE_RANGE,
			"form_seconds": BRACKET_FORM_SECONDS,
			"squeeze_duration_seconds": BRACKET_SQUEEZE_DURATION_SECONDS,
			"release_range_metres": BRACKET_RELEASE_RANGE,
		},
		"withdraw_repair": {
			"trigger_health_ratio": WITHDRAW_REPAIR_TRIGGER_HEALTH_RATIO,
			"consumed": _withdraw_repair_consumed,
			"interrupted": _withdraw_repair_interrupted,
			"restored_health": _withdraw_repair_restored_health,
			"health_ceiling_ratio": WITHDRAW_REPAIR_HEALTH_CEILING_RATIO,
			"interrupt_range_metres": WITHDRAW_REPAIR_INTERRUPT_RANGE,
			"returned_damaged": (
				_role_tactic_state in [&"returning", &"returned"]
				and get_health() < get_maximum_health()
			),
		},
		"cover": {
			"anchor_valid": _cover_anchor_valid,
			"anchor": _cover_anchor,
			"peek_sign": _cover_peek_sign,
			"peek_count": _cover_peek_count,
			"exposed_count": _cover_exposed_count,
			"standoff_metres": COVER_STANDOFF_METRES,
			"probe_count": COVER_PROBE_WEIGHTS.size(),
		},
		"uses_existing_movement_authority": true,
		"uses_existing_projectile_signal": true,
		"uses_existing_charge_lenses": true,
		"adds_hud_element": false,
		"combat_authority": false,
		"damage_authority": false,
	}.duplicate(true)


func _clear_role_tactic(reason: StringName) -> void:
	if _role_tactic_id != ROLE_TACTIC_NONE and _role_tactic_state not in [
		&"idle", &"broken", &"exposed",
	]:
		_role_tactic_counter_reason = reason
	_role_tactic_id = ROLE_TACTIC_NONE
	_role_tactic_state = &"idle"
	_role_tactic_elapsed_seconds = 0.0
	_role_tactic_generation = -1
	_bracket_rearm_remaining = 0.0
	_cover_anchor_valid = false
	_cover_probe_remaining = 0.0
	_cover_seek_elapsed_seconds = 0.0


func _reset_role_tactic_for_activation() -> void:
	_role_tactic_id = ROLE_TACTIC_NONE
	_role_tactic_state = &"idle"
	_role_tactic_elapsed_seconds = 0.0
	_role_tactic_generation = -1
	_role_tactic_counter_reason = &""
	_bracket_partner = null
	_bracket_side_sign = 1.0
	_bracket_squeeze_count = 0
	_bracket_rearm_remaining = 0.0
	_withdraw_repair_consumed = false
	_withdraw_repair_interrupted = false
	_withdraw_repair_restored_health = 0.0
	_cover_anchor = Vector3.ZERO
	_cover_anchor_valid = false
	_cover_peek_sign = 1.0
	_cover_probe_remaining = 0.0
	_cover_seek_elapsed_seconds = 0.0
	_cover_peek_count = 0
	_cover_exposed_count = 0


func _break_role_tactic(reason: StringName) -> void:
	_role_tactic_counter_reason = reason
	_role_tactic_state = &"broken"
	_role_tactic_elapsed_seconds = 0.0
	_bracket_rearm_remaining = 0.0


func _role_tactic_is_running() -> bool:
	return (
		_role_tactic_id != ROLE_TACTIC_NONE
		and _role_tactic_state not in [&"idle", &"broken"]
	)


## A posture that has committed to breaking off, patching itself, or sitting
## behind an occluder does not shoot. The player reads a silent craft and can
## take the window; nothing about weapon authority moves here.
func _role_tactic_suppresses_fire() -> bool:
	if _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		return _role_tactic_state in [&"withdrawing", &"repairing"]
	if _role_tactic_id == ROLE_TACTIC_COVER_PEEK:
		return _role_tactic_state in [&"seeking_cover", &"in_cover"]
	return false


func _role_tactic_holds_station() -> bool:
	if _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		return _role_tactic_state == &"repairing"
	if _role_tactic_id == ROLE_TACTIC_COVER_PEEK:
		return (
			_role_tactic_state == &"in_cover"
			and _cover_anchor_valid
			and global_position.distance_to(_cover_anchor) <= COVER_ANCHOR_HOLD_METRES
		)
	return false


func _role_tactic_speed_multiplier() -> float:
	if _role_tactic_id == ROLE_TACTIC_BRACKET_SQUEEZE:
		if _role_tactic_state == &"squeeze":
			return BRACKET_SQUEEZE_SPEED_MULTIPLIER
	elif _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		if _role_tactic_state == &"withdrawing":
			return WITHDRAW_REPAIR_SPEED_MULTIPLIER
		if _role_tactic_state == &"returning":
			return WITHDRAW_RETURN_SPEED_MULTIPLIER
	return 1.0


func _role_tactic_is_telegraphing() -> bool:
	return _get_role_tactic_telegraph_identity() != &""


func _get_role_tactic_telegraph_identity() -> StringName:
	if _role_tactic_id == ROLE_TACTIC_BRACKET_SQUEEZE:
		if _role_tactic_state == &"closing":
			return BRACKET_CLOSING_TELEGRAPH_ID
		if _role_tactic_state == &"squeeze":
			return BRACKET_SQUEEZE_TELEGRAPH_ID
	elif _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		if _role_tactic_state == &"withdrawing":
			return WITHDRAW_TELEGRAPH_ID
		if _role_tactic_state == &"repairing":
			return WITHDRAW_REPAIR_TELEGRAPH_ID
		if _role_tactic_state == &"returning":
			return WITHDRAW_RETURN_TELEGRAPH_ID
	elif _role_tactic_id == ROLE_TACTIC_COVER_PEEK:
		if _role_tactic_state in [&"seeking_cover", &"in_cover"]:
			return COVER_TELEGRAPH_ID
		if _role_tactic_state == &"peek":
			return COVER_PEEK_TELEGRAPH_ID
	return &""


## Static, colour-free scale on the two existing charge spheres. Unlike the
## firing-pattern cue this one is held for the whole posture rather than only
## while a shot charges, because the posture itself is what the player has to
## read and answer.
func _get_role_tactic_telegraph_multipliers() -> PackedFloat32Array:
	var identity := _get_role_tactic_telegraph_identity()
	var configured: Array = []
	if identity == BRACKET_CLOSING_TELEGRAPH_ID:
		configured = (
			BRACKET_CLOSING_TELEGRAPH_SCALES
			if _bracket_side_sign >= 0.0
			else [
				BRACKET_CLOSING_TELEGRAPH_SCALES[1],
				BRACKET_CLOSING_TELEGRAPH_SCALES[0],
			]
		)
	elif identity == BRACKET_SQUEEZE_TELEGRAPH_ID:
		configured = BRACKET_SQUEEZE_TELEGRAPH_SCALES
	elif identity == WITHDRAW_TELEGRAPH_ID:
		configured = WITHDRAW_TELEGRAPH_SCALES
	elif identity == WITHDRAW_REPAIR_TELEGRAPH_ID:
		configured = WITHDRAW_REPAIR_TELEGRAPH_SCALES
	elif identity == WITHDRAW_RETURN_TELEGRAPH_ID:
		configured = WITHDRAW_RETURN_TELEGRAPH_SCALES
	elif identity == COVER_TELEGRAPH_ID:
		configured = COVER_HOLD_TELEGRAPH_SCALES
	elif identity == COVER_PEEK_TELEGRAPH_ID:
		configured = (
			COVER_PEEK_TELEGRAPH_SCALES
			if _cover_peek_sign >= 0.0
			else [
				COVER_PEEK_TELEGRAPH_SCALES[1],
				COVER_PEEK_TELEGRAPH_SCALES[0],
			]
		)
	else:
		return PackedFloat32Array()
	var multipliers := PackedFloat32Array()
	for index in WEAPON_TELEGRAPH_COPY_COUNT:
		multipliers.append(clampf(
			float(configured[index]) if index < configured.size() else 1.0,
			0.5,
			1.5
		))
	return multipliers


func _get_presentation_telegraph_multipliers() -> PackedFloat32Array:
	var role_multipliers := _get_role_tactic_telegraph_multipliers()
	if not role_multipliers.is_empty():
		return role_multipliers
	return _get_firing_pattern_telegraph_scale_multipliers()


func _bracket_hold_range() -> float:
	return (
		preferred_range
		if is_finite(preferred_range) and preferred_range > 0.0
		else BRACKET_FALLBACK_HOLD_RANGE
	)


func _bracket_partner_engaged() -> bool:
	return (
		is_instance_valid(_bracket_partner)
		and _bracket_partner.is_inside_tree()
		and not _bracket_partner.is_queued_for_deletion()
		and _bracket_partner.has_method(&"is_active")
		and bool(_bracket_partner.call(&"is_active"))
	)


## The two halves count as bracketing only when the player actually sits
## between them. One craft alone is a chase, not a bracket.
func _bracket_pair_is_opposed(target_position: Vector3) -> bool:
	if not _bracket_partner_engaged():
		return false
	var mine := global_position - target_position
	var theirs := _bracket_partner.global_position - target_position
	mine.y = 0.0
	theirs.y = 0.0
	if mine.length_squared() <= 0.01 or theirs.length_squared() <= 0.01:
		return false
	return mine.normalized().dot(theirs.normalized()) < 0.0


func _position_has_line_of_sight(from_position: Vector3, to_position: Vector3) -> bool:
	if not is_inside_tree():
		return true
	var query := PhysicsRayQueryParameters3D.create(
		from_position,
		to_position,
		WORLD_LAYER,
		[get_rid()]
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _refresh_cover_anchor(delta: float, target_position: Vector3) -> void:
	_cover_probe_remaining = maxf(0.0, _cover_probe_remaining - maxf(delta, 0.0))
	if _cover_anchor_valid and _cover_probe_remaining > 0.0:
		return
	_cover_probe_remaining = COVER_REEVALUATE_SECONDS
	_cover_anchor_valid = false
	if not is_inside_tree():
		return
	var away := global_position - target_position
	away.y = 0.0
	if away.length_squared() <= 0.01:
		away = -global_basis.z
	away = away.normalized()
	var lateral := Vector3.UP.cross(away).normalized()
	for weight: Vector3 in COVER_PROBE_WEIGHTS:
		var offset := away * weight.x + lateral * weight.y + Vector3.UP * weight.z
		if offset.length_squared() <= 0.001:
			continue
		var candidate := global_position + offset.normalized() * COVER_STANDOFF_METRES
		if _position_has_line_of_sight(candidate, target_position):
			continue
		if not _position_has_line_of_sight(global_position, candidate):
			continue
		_cover_anchor = candidate
		_cover_anchor_valid = true
		return


## One deterministic posture step. Movement, firing and damage stay on this
## craft's existing authorities; this only moves the posture's own state.
func _update_role_tactic_state(
	delta: float,
	modifiers: Dictionary,
	distance: float,
	target_position: Vector3
	) -> void:
	if not _role_tactic_is_running():
		return
	if _role_tactic_generation != _activation_generation:
		_clear_role_tactic(&"activation_reused")
		return
	var mobility := clampf(float(modifiers.get("mobility_multiplier", 0.0)), 0.0, 1.0)
	if mobility <= 0.0 or bool(modifiers.get("mobility_disabled", true)):
		_break_role_tactic(&"engine_mobility_lost")
		return
	var step := maxf(delta, 0.0)
	if _role_tactic_id == ROLE_TACTIC_BRACKET_SQUEEZE:
		_update_bracket_squeeze(step, distance, target_position)
	elif _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		_update_withdraw_repair(step, distance)
	elif _role_tactic_id == ROLE_TACTIC_COVER_PEEK:
		_update_cover_peek(step, target_position)


func _update_bracket_squeeze(delta: float, distance: float, target_position: Vector3) -> void:
	if _role_tactic_state == &"closing":
		if not _bracket_partner_engaged():
			_break_role_tactic(&"bracket_partner_lost")
			return
		if distance > BRACKET_RELEASE_RANGE:
			_break_role_tactic(&"player_broke_out")
			return
		if distance > BRACKET_CLOSE_RANGE or not _bracket_pair_is_opposed(target_position):
			_role_tactic_elapsed_seconds = 0.0
			return
		_role_tactic_elapsed_seconds += delta
		if _role_tactic_elapsed_seconds >= BRACKET_FORM_SECONDS:
			_role_tactic_state = &"squeeze"
			_role_tactic_elapsed_seconds = 0.0
			_bracket_squeeze_count += 1
	elif _role_tactic_state == &"squeeze":
		if not _bracket_partner_engaged():
			_break_role_tactic(&"bracket_partner_lost")
			return
		if distance > BRACKET_RELEASE_RANGE:
			_break_role_tactic(&"player_broke_out")
			return
		_role_tactic_elapsed_seconds += delta
		if _role_tactic_elapsed_seconds >= BRACKET_SQUEEZE_DURATION_SECONDS:
			_role_tactic_state = &"released"
			_role_tactic_elapsed_seconds = 0.0
			_bracket_rearm_remaining = BRACKET_REARM_SECONDS
	elif _role_tactic_state == &"released":
		if not _bracket_partner_engaged():
			_break_role_tactic(&"bracket_partner_lost")
			return
		if distance > BRACKET_RELEASE_RANGE:
			_break_role_tactic(&"player_broke_out")
			return
		_bracket_rearm_remaining = maxf(0.0, _bracket_rearm_remaining - delta)
		if is_zero_approx(_bracket_rearm_remaining):
			_role_tactic_state = &"closing"
			_role_tactic_elapsed_seconds = 0.0


func _update_withdraw_repair(delta: float, distance: float) -> void:
	var maximum := maxf(get_maximum_health(), 0.001)
	var health_ratio := clampf(get_health() / maximum, 0.0, 1.0)
	if _role_tactic_state == &"engaged":
		if _withdraw_repair_consumed:
			return
		if health_ratio <= WITHDRAW_REPAIR_TRIGGER_HEALTH_RATIO:
			_withdraw_repair_consumed = true
			_role_tactic_state = &"withdrawing"
			_role_tactic_elapsed_seconds = 0.0
			_telegraph_remaining = 0.0
			_clear_pending_pattern_projectiles()
	elif _role_tactic_state == &"withdrawing":
		_role_tactic_elapsed_seconds += delta
		if (
			distance >= WITHDRAW_REPAIR_STANDOFF_METRES
			or _role_tactic_elapsed_seconds >= WITHDRAW_REPAIR_MAX_WITHDRAW_SECONDS
		):
			_role_tactic_state = &"repairing"
			_role_tactic_elapsed_seconds = 0.0
	elif _role_tactic_state == &"repairing":
		if distance <= WITHDRAW_REPAIR_INTERRUPT_RANGE:
			_withdraw_repair_interrupted = true
			_role_tactic_counter_reason = &"repair_interrupted"
			_role_tactic_state = &"returning"
			_role_tactic_elapsed_seconds = 0.0
			return
		_role_tactic_elapsed_seconds += delta
		if _role_tactic_elapsed_seconds >= WITHDRAW_REPAIR_SECONDS:
			_apply_withdrawn_field_repair()
			_role_tactic_state = &"returning"
			_role_tactic_elapsed_seconds = 0.0
	elif _role_tactic_state == &"returning":
		_role_tactic_elapsed_seconds += delta
		if distance <= preferred_range * 1.35:
			_role_tactic_state = &"returned"
			_role_tactic_elapsed_seconds = 0.0


## A bounded field patch through the craft's own component damage model. The
## ceiling is what makes the craft come back *damaged*: it can never buy its
## way back to a full hull, and the player's earlier hits are never erased.
func _apply_withdrawn_field_repair() -> void:
	if _hull_damage == null:
		return
	var maximum := get_maximum_health()
	var ceiling := maximum * WITHDRAW_REPAIR_HEALTH_CEILING_RATIO
	var before := get_health()
	var amount := minf(maximum * WITHDRAW_REPAIR_FRACTION, maxf(0.0, ceiling - before))
	if amount <= 0.0:
		_withdraw_repair_restored_health = 0.0
		return
	var result := _hull_damage.apply_field_repair(amount, maximum_health)
	if not bool(result.get("accepted", false)):
		_withdraw_repair_restored_health = 0.0
		return
	_withdraw_repair_restored_health = maxf(0.0, get_health() - before)
	_set_damage_stage()
	health_changed.emit(get_health(), get_maximum_health())


func _update_cover_peek(delta: float, target_position: Vector3) -> void:
	if _role_tactic_state == &"seeking_cover":
		_role_tactic_elapsed_seconds += delta
		_cover_seek_elapsed_seconds += delta
		_refresh_cover_anchor(delta, target_position)
		if (
			_cover_anchor_valid
			and global_position.distance_to(_cover_anchor) <= COVER_ANCHOR_ARRIVAL_METRES
			and not _has_line_of_sight(target_position)
		):
			_role_tactic_state = &"in_cover"
			_role_tactic_elapsed_seconds = 0.0
			_cover_seek_elapsed_seconds = 0.0
		elif (
			not _cover_anchor_valid
			and _cover_seek_elapsed_seconds >= COVER_SEEK_TIMEOUT_SECONDS
		):
			_role_tactic_counter_reason = &"no_cover_available"
			_role_tactic_state = &"exposed"
			_role_tactic_elapsed_seconds = 0.0
			_cover_exposed_count += 1
	elif _role_tactic_state == &"in_cover":
		_role_tactic_elapsed_seconds += delta
		if _has_line_of_sight(target_position):
			# The player flanked the occluder; this spot is no longer cover.
			_cover_anchor_valid = false
			_cover_probe_remaining = 0.0
			_cover_seek_elapsed_seconds = 0.0
			_role_tactic_state = &"seeking_cover"
			_role_tactic_elapsed_seconds = 0.0
			return
		if _role_tactic_elapsed_seconds >= COVER_HOLD_SECONDS:
			_cover_peek_sign = -_cover_peek_sign
			_cover_peek_count += 1
			_role_tactic_state = &"peek"
			_role_tactic_elapsed_seconds = 0.0
	elif _role_tactic_state == &"peek":
		_role_tactic_elapsed_seconds += delta
		if _role_tactic_elapsed_seconds >= COVER_PEEK_SECONDS:
			_role_tactic_state = &"in_cover"
			_role_tactic_elapsed_seconds = 0.0
	elif _role_tactic_state == &"exposed":
		_role_tactic_elapsed_seconds += delta
		_refresh_cover_anchor(delta, target_position)
		if _cover_anchor_valid:
			_cover_seek_elapsed_seconds = 0.0
			_role_tactic_state = &"seeking_cover"
			_role_tactic_elapsed_seconds = 0.0


## Role-posture steering. Returns `Vector3.ZERO` when the posture has nothing
## to say, so the base defender's orbit remains the single fallback.
func _role_tactic_motion_direction(target_direction: Vector3, distance: float) -> Vector3:
	var lateral := Vector3.UP.cross(target_direction).normalized()
	if _role_tactic_id == ROLE_TACTIC_BRACKET_SQUEEZE:
		# `closing` and `released` deliberately steer with nothing of their own:
		# each half keeps the flank and stand-off range its encounter authored,
		# and the posture only watches for the moment both sides are opposed.
		# The squeeze is the whole of what this tactic adds to the craft.
		if _role_tactic_state == &"squeeze":
			return (
				target_direction * BRACKET_SQUEEZE_INWARD_WEIGHT
				+ lateral * _bracket_side_sign * BRACKET_SQUEEZE_LATERAL_WEIGHT
			)
	elif _role_tactic_id == ROLE_TACTIC_WITHDRAW_REPAIR:
		if _role_tactic_state == &"withdrawing":
			return -target_direction * 0.94 + lateral * 0.2 + Vector3.UP * 0.1
		if _role_tactic_state == &"repairing":
			return -target_direction * 0.2 + Vector3.UP * 0.04
		if _role_tactic_state == &"returning":
			return target_direction * 0.95 + lateral * 0.2
	elif _role_tactic_id == ROLE_TACTIC_COVER_PEEK:
		if _role_tactic_state in [&"seeking_cover", &"in_cover"] and _cover_anchor_valid:
			var to_anchor := _cover_anchor - global_position
			if to_anchor.length_squared() > 0.01:
				return to_anchor.normalized()
		if _role_tactic_state == &"peek":
			return (
				lateral * _cover_peek_sign * COVER_PEEK_LATERAL_WEIGHT
				+ target_direction * 0.3
			)
	return Vector3.ZERO


## Renderer-independent audit for the base defender's four paired box families.
##
## Structural submissions are mesh-surface counts, not driver draw calls. The
## report proves only a component-local retained-resource reduction and returns
## deep-detached primitive data suitable for a focused regression.
func get_symmetric_hull_box_allocation_audit() -> Dictionary:
	var errors := PackedStringArray()
	var behavior_rows: Array[Dictionary] = []
	var all_mesh_ids: Dictionary = {}
	var all_material_ids: Dictionary = {}
	var node_count := 0
	var structural_submissions := 0
	var authority_node_count := 0
	var scripted_node_count := 0
	var child_node_count := 0
	var metadata_entry_count := 0
	var processing_node_count := 0
	var visual := _visual_root
	if visual == null or not is_instance_valid(visual) or visual.name != &"RangeInterceptorVisual":
		errors.append("range_opponent_visual_root_unavailable")
	else:
		var direct_mesh_nodes: Array[MeshInstance3D] = []
		for raw_node in visual.get_children():
			var direct_mesh := raw_node as MeshInstance3D
			if direct_mesh != null:
				direct_mesh_nodes.append(direct_mesh)
		for spec in SYMMETRIC_HULL_BOX_SPECS:
			var family_name := StringName(spec["name"])
			var expected_size: Vector3 = spec["size"]
			var material_key := StringName(spec["material_key"])
			var expected_material := _materials.get(String(material_key)) as Material
			var expected_positions := spec["positions"] as Array
			var expected_rotations := spec["rotations"] as Array
			var family_mesh_ids: Dictionary = {}
			for side_index in 2:
				var expected_position: Vector3 = expected_positions[side_index]
				var expected_rotation: Vector3 = expected_rotations[side_index]
				var matching_nodes: Array[MeshInstance3D] = []
				for candidate in direct_mesh_nodes:
					if candidate.position.is_equal_approx(expected_position):
						matching_nodes.append(candidate)
				if matching_nodes.size() != 1:
					errors.append(
						"symmetric_hull_box_transform_slot_count_drift:%s:%d"
						% [String(family_name), side_index]
					)
					continue
				var instance := matching_nodes[0]
				node_count += 1
				var mesh := instance.mesh as ArrayMesh
				if mesh == null:
					errors.append("symmetric_hull_box_mesh_type_drift:%s" % String(family_name))
				else:
					family_mesh_ids[mesh.get_instance_id()] = true
					all_mesh_ids[mesh.get_instance_id()] = true
					structural_submissions += mesh.get_surface_count()
					if mesh.surface_get_material(0) != null:
						all_material_ids[mesh.surface_get_material(0).get_instance_id()] = true
					if (
						not mesh.get_aabb().size.is_equal_approx(expected_size)
						or mesh.surface_get_material(0) != expected_material
						or mesh.get_surface_count() != 1
					):
						errors.append(
							"symmetric_hull_box_mesh_recipe_drift:%s" % String(family_name)
						)
				if (
					instance.get_parent() != visual
					or not instance.rotation.is_equal_approx(expected_rotation)
					or not instance.scale.is_equal_approx(Vector3.ONE)
					or not instance.visible
					or instance.layers != 1
					or instance.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				):
					errors.append(
						"symmetric_hull_box_node_recipe_drift:%s" % String(family_name)
					)
				if instance.get_script() != null:
					scripted_node_count += 1
				metadata_entry_count += instance.get_meta_list().size()
				if instance.is_processing() or instance.is_physics_processing():
					processing_node_count += 1
				child_node_count += instance.get_child_count()
				for child in instance.find_children("*", "Node", true, false):
					if child.get_script() != null:
						scripted_node_count += 1
					if (
						child is CollisionObject3D
						or child is CollisionShape3D
						or child is NavigationRegion3D
						or child is Light3D
						or child is AudioStreamPlayer
						or child is AudioStreamPlayer3D
						or child is Camera3D
					):
						authority_node_count += 1
				behavior_rows.append({
					"family": String(family_name),
					"side": "port" if side_index == 0 else "starboard",
					"position": [instance.position.x, instance.position.y, instance.position.z],
					"rotation": [instance.rotation.x, instance.rotation.y, instance.rotation.z],
					"scale": [instance.scale.x, instance.scale.y, instance.scale.z],
					"size": [expected_size.x, expected_size.y, expected_size.z],
					"material": String(material_key),
				})
			if family_mesh_ids.size() != 1:
				errors.append(
					"symmetric_hull_box_mesh_identity_not_shared:%s" % String(family_name)
				)

	if node_count != SYMMETRIC_HULL_BOX_BASELINE_NODES:
		errors.append("symmetric_hull_box_total_node_count_drift")
	if all_mesh_ids.size() != SYMMETRIC_HULL_BOX_SPECS.size():
		errors.append("symmetric_hull_box_mesh_identity_count_drift")
	if all_material_ids.size() != SYMMETRIC_HULL_BOX_EXPECTED_MATERIAL_RESOURCES:
		errors.append("symmetric_hull_box_material_identity_count_drift")
	if structural_submissions != SYMMETRIC_HULL_BOX_BASELINE_SUBMISSIONS:
		errors.append("symmetric_hull_box_submission_count_drift")
	if (
		authority_node_count != 0
		or scripted_node_count != 0
		or child_node_count != 0
		or metadata_entry_count != 0
		or processing_node_count != 0
	):
		errors.append("symmetric_hull_box_stock_gained_authority_or_lifecycle")

	var referenced_resource_count := all_mesh_ids.size() + all_material_ids.size()
	var baseline_referenced_resource_count := (
		SYMMETRIC_HULL_BOX_BASELINE_MESH_RESOURCES
		+ SYMMETRIC_HULL_BOX_EXPECTED_MATERIAL_RESOURCES
	)
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"scope": &"range_opponent_symmetric_childless_hull_boxes",
		"family_count": SYMMETRIC_HULL_BOX_SPECS.size(),
		"node_count": node_count,
		"baseline_node_count": SYMMETRIC_HULL_BOX_BASELINE_NODES,
		"node_delta": node_count - SYMMETRIC_HULL_BOX_BASELINE_NODES,
		"drawn_copy_count": node_count,
		"structural_submission_count": structural_submissions,
		"baseline_structural_submission_count": SYMMETRIC_HULL_BOX_BASELINE_SUBMISSIONS,
		"submission_delta": structural_submissions - SYMMETRIC_HULL_BOX_BASELINE_SUBMISSIONS,
		"mesh_resource_identity_count": all_mesh_ids.size(),
		"baseline_mesh_resource_identity_count": SYMMETRIC_HULL_BOX_BASELINE_MESH_RESOURCES,
		"mesh_resource_identity_delta": all_mesh_ids.size() - SYMMETRIC_HULL_BOX_BASELINE_MESH_RESOURCES,
		"material_resource_identity_count": all_material_ids.size(),
		"baseline_material_resource_identity_count": SYMMETRIC_HULL_BOX_EXPECTED_MATERIAL_RESOURCES,
		"material_resource_identity_delta": all_material_ids.size() - SYMMETRIC_HULL_BOX_EXPECTED_MATERIAL_RESOURCES,
		"referenced_visual_resource_identity_count": referenced_resource_count,
		"baseline_referenced_visual_resource_identity_count": baseline_referenced_resource_count,
		"referenced_visual_resource_identity_delta": referenced_resource_count - baseline_referenced_resource_count,
		"behavior_rows": behavior_rows,
		"authority_node_count": authority_node_count,
		"scripted_node_count": scripted_node_count,
		"child_node_count": child_node_count,
		"metadata_entry_count": metadata_entry_count,
		"processing_node_count": processing_node_count,
		"batched": false,
		"frame_time_claimed": false,
		"gpu_draw_call_claimed": false,
		"vram_claimed": false,
		"whole_scene_budget_claimed": false,
	}.duplicate(true)


## Detached allocation and authority evidence for the two independently
## animated gun-charge spheres. This is deliberately separate from the hull-box
## audit: the nodes are dynamic presentation, but the SphereMesh recipe is not.
func get_weapon_telegraph_mesh_allocation_audit() -> Dictionary:
	var errors := PackedStringArray()
	var paths := PackedStringArray()
	var transforms: Array[Transform3D] = []
	var mesh_ids := {}
	var material_ids := {}
	var submissions := 0
	var authority_nodes := 0
	var collision_shape_nodes := 0
	var visual := _visual_root
	var telegraphs: Array[MeshInstance3D] = []
	if visual == null or not is_instance_valid(visual) or visual.name != &"RangeInterceptorVisual":
		errors.append("weapon_telegraph_visual_root_unavailable")
	else:
		for raw_node in visual.get_children():
			var candidate := raw_node as MeshInstance3D
			var sphere := candidate.mesh as SphereMesh if candidate != null else null
			if sphere != null and is_equal_approx(sphere.radius, WEAPON_TELEGRAPH_RADIUS):
				telegraphs.append(candidate)

	for index in telegraphs.size():
		var telegraph := telegraphs[index]
		var sphere := telegraph.mesh as SphereMesh
		var path := str(visual.get_path_to(telegraph))
		paths.append(path)
		transforms.append(telegraph.transform)
		mesh_ids[sphere.get_instance_id()] = true
		submissions += sphere.get_surface_count()
		if sphere.material != null:
			material_ids[sphere.material.get_instance_id()] = true
		if index >= WEAPON_TELEGRAPH_POSITIONS.size() \
			or not telegraph.position.is_equal_approx(WEAPON_TELEGRAPH_POSITIONS[index]) \
			or not telegraph.rotation.is_zero_approx() \
			or not is_equal_approx(telegraph.scale.x, telegraph.scale.y) \
			or not is_equal_approx(telegraph.scale.y, telegraph.scale.z) \
			or not telegraph.scale.is_finite():
			errors.append("weapon_telegraph_transform_drift:%s" % path)
		if telegraph.get_parent() != visual \
			or telegraph.layers != 1 \
			or telegraph.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
			or telegraph.material_override != null \
			or telegraph.material_overlay != null \
			or not is_zero_approx(telegraph.transparency):
			errors.append("weapon_telegraph_renderer_state_drift:%s" % path)
		var gained_authority := telegraph.get_child_count() != 0 \
			or telegraph.get_script() != null \
			or not telegraph.get_groups().is_empty() \
			or not telegraph.get_meta_list().is_empty() \
			or telegraph.is_processing() \
			or telegraph.is_physics_processing()
		for descendant in telegraph.find_children("*", "Node", true, false):
			if descendant is CollisionShape3D:
				collision_shape_nodes += 1
			if descendant is CollisionObject3D \
				or descendant is CollisionShape3D \
				or descendant is NavigationRegion3D \
				or descendant is Light3D \
				or descendant is Camera3D \
				or descendant is AudioStreamPlayer \
				or descendant is AudioStreamPlayer3D:
				gained_authority = true
		if gained_authority:
			authority_nodes += 1
			errors.append("weapon_telegraph_gained_authority_or_lifecycle:%s" % path)

	if telegraphs.size() != WEAPON_TELEGRAPH_COPY_COUNT \
		or paths.is_empty() \
		or paths[0] != "WeaponTelegraph":
		errors.append("weapon_telegraph_node_path_roster_drift")
	if paths.size() == WEAPON_TELEGRAPH_COPY_COUNT \
		and not paths[1].begins_with("@MeshInstance3D@"):
		errors.append("weapon_telegraph_generated_sibling_path_drift")
	if mesh_ids.size() != 1:
		errors.append("weapon_telegraph_mesh_identity_not_shared")
	if material_ids.size() != 1:
		errors.append("weapon_telegraph_material_identity_count_drift")
	var mesh := _weapon_telegraph_mesh
	if mesh == null \
		or not is_equal_approx(mesh.radius, WEAPON_TELEGRAPH_RADIUS) \
		or not is_equal_approx(mesh.height, WEAPON_TELEGRAPH_RADIUS * 2.0) \
		or mesh.radial_segments != WEAPON_TELEGRAPH_BUDGETED_RADIAL_SEGMENTS \
		or mesh.rings != WEAPON_TELEGRAPH_BUDGETED_RINGS \
		or Vector2i(WEAPON_TELEGRAPH_BUDGETED_RADIAL_SEGMENTS, WEAPON_TELEGRAPH_BUDGETED_RINGS) \
			!= StationSurfaceKit.sphere_tessellation_for(
				WEAPON_TELEGRAPH_RADIUS, OPPONENT_NEAREST_VIEW_METRES,
				WEAPON_TELEGRAPH_RADIAL_SEGMENTS, WEAPON_TELEGRAPH_RINGS
			) \
		or mesh.get_surface_count() != 1:
		errors.append("weapon_telegraph_sphere_recipe_drift")
	elif mesh.material != _materials.get("amber_emissive"):
		errors.append("weapon_telegraph_material_identity_drift")
	if mesh != null:
		if mesh.resource_local_to_scene or not mesh.get_meta_list().is_empty():
			errors.append("weapon_telegraph_mesh_mutability_or_metadata_drift")
	for telegraph in telegraphs:
		if telegraph.mesh != mesh:
			errors.append("weapon_telegraph_retained_private_mesh")
			break

	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"scope": &"range_opponent_weapon_telegraph_immutable_sphere",
		"node_paths": paths,
		"current_transforms": transforms.duplicate(),
		"geometry_nodes": telegraphs.size(),
		"geometry_submissions": submissions,
		"visible_geometry_copies": telegraphs.size(),
		"primitive_mesh_allocations": mesh_ids.size(),
		"material_resource_identities": material_ids.size(),
		"resource_allocation_reduction": 1,
		"collision_shape_nodes": collision_shape_nodes,
		"authority_nodes": authority_nodes,
		"batched": false,
		"legacy": {
			"geometry_nodes": WEAPON_TELEGRAPH_COPY_COUNT,
			"geometry_submissions": WEAPON_TELEGRAPH_COPY_COUNT,
			"visible_geometry_copies": WEAPON_TELEGRAPH_COPY_COUNT,
			"primitive_mesh_allocations": WEAPON_TELEGRAPH_COPY_COUNT,
			"material_resource_identities": 1,
		},
	}.duplicate(true)


## Returns the detached, world-owned lethal-effect root while it is alive.
func get_destruction_effect_root() -> Node3D:
	return _destruction_root if is_instance_valid(_destruction_root) else null


func get_pending_damage_presentation_count() -> int:
	return _pending_damage_presentations.size()


## Detached post-reset evidence for lifecycle owners and focused runtime checks.
## This reports only state already owned by RangeOpponent and ComponentDamageModel;
## it does not authorize reset, repair, effects, collision, or respawn.
func get_component_recovery_report() -> Dictionary:
	var errors := PackedStringArray()
	var snapshot := get_component_damage_snapshot()
	var model := snapshot.get("model", {}) as Dictionary
	var model_generation := int(model.get("generation", 0))
	if not _active:
		errors.append("opponent_not_active")
	if model_generation <= 0 or model_generation != _presented_component_generation:
		errors.append("component_generation_not_presented")
	if int(model.get("last_damage_sequence", -2)) != -1:
		errors.append("component_sequence_not_reset")
	if int(snapshot.get("next_damage_sequence", -1)) != 0:
		errors.append("adapter_sequence_not_reset")
	for component_variant in model.get("components", []) as Array:
		if not component_variant is Dictionary:
			errors.append("invalid_component_state")
			continue
		var component := component_variant as Dictionary
		var stage := component.get("stage", {}) as Dictionary
		if (
			not is_equal_approx(
				float(component.get("current_health", -1.0)),
				float(component.get("maximum_health", 0.0))
			)
			or StringName(stage.get("stage_id", &"")) != &"nominal"
			or bool(stage.get("disabled", true))
			or not is_equal_approx(float(stage.get("performance_multiplier", -1.0)), 1.0)
		):
			errors.append("component_not_nominal:%s" % component.get("component_id", &""))
	if not _pending_damage_presentations.is_empty():
		errors.append("pending_damage_presentations")
	if _pending_terminal_presentation_sequence >= 0:
		errors.append("pending_terminal_presentation")
	if get_destruction_effect_root() != null or not _debris.is_empty():
		errors.append("destruction_or_debris_residue")
	if not _transient_effects.is_empty():
		errors.append("transient_effect_residue")
	if _damage_sparks == null or _damage_sparks.emitting:
		errors.append("hull_sparks_emitting")
	if _damage_smoke == null or _damage_smoke.emitting:
		errors.append("engine_smoke_emitting")
	if _weapon_damage_sparks == null or _weapon_damage_sparks.emitting:
		errors.append("weapon_sparks_emitting")
	if (
		_sensor_damage_light == null
		or not is_zero_approx(_sensor_damage_light.light_energy)
		or _presented_sensor_damage_stage != &"nominal"
	):
		errors.append("sensor_damage_residue")
	if (
		_presented_engine_damage_stage != &"nominal"
		or not is_equal_approx(_presented_engine_performance_multiplier, 1.0)
	):
		errors.append("engine_damage_residue")
	for glow in _engine_glows:
		if (
			glow == null
			or not is_instance_valid(glow)
			or not glow.visible
			or not glow.scale.is_finite()
			or glow.scale.x <= 0.0
			or glow.scale.y <= 0.0
			or glow.scale.z <= 0.0
		):
			errors.append("engine_plume_not_restored")
			break
	for engine_light in _engine_lights:
		if engine_light == null or not is_instance_valid(engine_light) \
				or engine_light.light_energy <= 0.0:
			errors.append("engine_light_not_restored")
			break
	if _visual_root == null or not is_instance_valid(_visual_root) or not _visual_root.visible:
		errors.append("component_visual_root_not_restored")
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"scope": &"range_opponent_component_recovery",
		"model_generation": model_generation,
		"presentation_generation": _presented_component_generation,
		"activation_generation": _activation_generation,
		"pending_presentations": _pending_damage_presentations.size(),
		"debris": _debris.size(),
		"transient_effects": _transient_effects.size(),
	}.duplicate(true)


## Removes all queued deferred damage receipts for re-entry/teardown safety.
func discard_deferred_damage_presentations() -> void:
	_clear_pending_damage_presentations()


## Commits exactly one delayed hit presentation. Missing, evicted and stale
## sequences are harmless so recycled opponents cannot replay prior-life VFX.
func commit_deferred_damage_presentation(sequence: int) -> bool:
	if is_queued_for_deletion() or not is_inside_tree() or not _pending_damage_presentations.has(sequence):
		return false
	var presentation := _pending_damage_presentations[sequence] as Dictionary
	_pending_damage_presentations.erase(sequence)
	_pending_damage_presentation_order.erase(sequence)
	if not _damage_presentation_record_is_current(sequence, presentation):
		if bool(presentation.get("terminal", false)):
			_pending_terminal_presentation_sequence = -1
		return false
	if bool(presentation.get("terminal", false)):
		_clear_pending_damage_presentations()
	_present_damage_record(presentation)
	return true


## ------------------------------------------------------------ weapon heat ----
##
## The defender's gun is the first production weapon with an authored heat
## ceiling. None of that state lives here: the one live `CombatResolver` owns the
## ledger, charges it on every accepted trigger, and refuses a request made
## during the forced vent with `weapon_heat_locked`. This craft only reads it, so
## an isolated fixture with no `CombatAuthority` sibling behaves exactly as it
## always did — no heat, no lockout, no vent glow, byte-identical firing.
##
## What the player sees: the twin vent collars on the gun housings brighten shot
## by shot, the defender dry-fires once when the gun refuses, it breaks off its
## orbit for the length of the lockout, and the collars fade back to cold as the
## gun vents — an opening that is visible before it opens and readable while it
## lasts.


## Stable weapon identity used when this craft reads its own authority-owned
## weapon state. The production defender's registered gun; archetypes that
## register a different weapon override it, and a source whose registration does
## not carry heat simply reads an empty state.
func get_weapon_id() -> StringName:
	return DEFENDER_WEAPON_ID


## The one live combat authority. Overridden by `ResolverBackedOpponent`, which
## already exports a configurable path for the archetypes that submit their own
## shots; the base defender uses the production sibling and nothing else.
func _get_combat_authority() -> LiveCombatAuthority:
	return get_node_or_null(^"../CombatAuthority") as LiveCombatAuthority


func _get_combat_audio() -> CombatAudioPresentation:
	return get_node_or_null(^"../CombatAudioPresentation") as CombatAudioPresentation


## Returns this craft's gun to a cold, unlocked state on the authority and clears
## the presentation that was drawing it. A regenerated hull is a new epoch: it
## does not inherit the vent the previous one earned, and it does not keep a hot
## collar lit over a craft that is no longer in play.
func _reset_weapon_heat_presentation() -> void:
	var authority := _get_combat_authority()
	if is_instance_valid(authority):
		authority.reset_weapon_heat(self)
	_presented_heat_ratio = 0.0
	_weapon_heat_locked = false
	_weapon_heat_lockout_remaining = 0.0
	_heat_lockout_announced = false
	_heat_lockout_dry_fire_count = 0
	_apply_heat_vent_presentation(0.0)


## Detached read of this craft's authored heat state. Empty when the craft has no
## combat authority, or when its registered weapon authored no heat envelope.
func get_weapon_heat_snapshot() -> Dictionary:
	var authority := _get_combat_authority()
	if not is_instance_valid(authority):
		return {}
	return authority.get_weapon_heat_state(self, get_weapon_id())


## Presentation-facing summary. Always populated, so a caller does not have to
## distinguish "no heat weapon" from "cold gun" when it is only drawing a glow.
func get_weapon_heat_presentation_state() -> Dictionary:
	return {
		"heat_ratio": _presented_heat_ratio,
		"locked": _weapon_heat_locked,
		"lockout_remaining_seconds": _weapon_heat_lockout_remaining,
		"dry_fire_announced": _heat_lockout_announced,
		"dry_fire_count": _heat_lockout_dry_fire_count,
		"vent_visible": _heat_vent_batch != null and _heat_vent_batch.visible,
		"vent_emission_energy": (
			_materials.heat_vent.emission_energy_multiplier
			if _materials.has("heat_vent")
			else 0.0
		),
		"vent_peak_emission_energy": _heat_vent_peak_emission_energy(),
		"reduced_flash": _reduced_flash,
		"vent_instance_count": (
			_heat_vent_batch.multimesh.instance_count
			if _heat_vent_batch != null and _heat_vent_batch.multimesh != null
			else 0
		),
		"heat_authority": false,
		"damage_authority": false,
	}.duplicate(true)


## Accessibility clamp. The vent is a steady fade with no oscillation term at any
## setting; reduced flash lowers its peak emission so the brightest frame of a
## lockout stays inside the same ceiling the other reduced-flash effects use.
func set_reduced_flash_enabled(enabled: bool) -> Dictionary:
	_reduced_flash = enabled
	_apply_heat_vent_presentation(_presented_heat_ratio)
	return {
		"accepted": true,
		"reduced_flash": _reduced_flash,
		"vent_peak_emission_energy": _heat_vent_peak_emission_energy(),
	}.duplicate(true)


func _destruction_light_peak() -> float:
	return DESTRUCTION_REDUCED_FLASH_LIGHT_PEAK if _reduced_flash else DESTRUCTION_LIGHT_PEAK


func _heat_vent_peak_emission_energy() -> float:
	return (
		HEAT_VENT_REDUCED_FLASH_EMISSION_ENERGY
		if _reduced_flash
		else HEAT_VENT_EMISSION_ENERGY
	)


## Called on the frame a charged, aimed, in-range shot is refused by the gun.
## The craft does not own the refusal — it asked the authority and was told no.
func _on_weapon_heat_lockout_withheld_fire(lockout_remaining: float) -> void:
	# Wait out exactly the authored vent rather than retrying every few frames:
	# the defender can read its own gun, so it stops charging instead of
	# stuttering, and the dead window the player sees is the authored one.
	_cooldown_remaining = maxf(_cooldown_remaining, lockout_remaining)
	_telegraph_remaining = 0.0
	_clear_pending_pattern_projectiles()
	if _heat_lockout_announced:
		return
	_heat_lockout_announced = true
	_heat_lockout_dry_fire_count += 1
	_play_weapon_dry_fire_cue()
	_begin_heat_lockout_reposition()


## One dry click from the shared ten-voice combat bank, at the muzzle that would
## have fired. No new cue, no new stream, no second audio authority.
func _play_weapon_dry_fire_cue() -> void:
	var audio := _get_combat_audio()
	if not is_instance_valid(audio) or not is_inside_tree():
		return
	var muzzle := _muzzle_starboard if _alternate_muzzle else _muzzle_port
	if not is_instance_valid(muzzle):
		return
	audio.play_dry_fire(muzzle.global_position, get_instance_id())


## The back-off. This reuses the existing pressure-turn movement authority — the
## same outward turn and orbit reversal the defender already performs between
## firing cycles — rather than inventing a second movement path. The cycle
## counters are deliberately untouched: a vent is not a completed firing cycle.
func _begin_heat_lockout_reposition() -> void:
	if _pressure_turn_state in [&"telegraph", &"active"]:
		return
	_pressure_turn_direction_sign = -1.0 if _orbit_sign >= 0.0 else 1.0
	_pressure_turn_elapsed_seconds = 0.0
	_pressure_turn_last_mobility = clampf(
		float(get_operational_modifiers().get("mobility_multiplier", 0.0)), 0.0, 1.0
	)
	_pressure_turn_state = &"telegraph"
	_commit_pressure_turn()


## Per-frame read of the authority-owned ledger. Both calls return floats, so a
## defender that is merely being drawn allocates nothing.
func _sync_weapon_heat_presentation() -> void:
	var authority := _get_combat_authority() if _active else null
	if is_instance_valid(authority):
		var weapon_id := get_weapon_id()
		_presented_heat_ratio = authority.get_weapon_heat_ratio(self, weapon_id)
		_weapon_heat_lockout_remaining = authority.get_weapon_heat_lockout_remaining(
			self, weapon_id
		)
	elif _presented_heat_ratio == 0.0 and _weapon_heat_lockout_remaining == 0.0:
		# Already cold. A dormant craft, or one with no combat authority at all,
		# does no per-frame work and writes nothing.
		return
	else:
		_presented_heat_ratio = 0.0
		_weapon_heat_lockout_remaining = 0.0
	_weapon_heat_locked = _weapon_heat_lockout_remaining > 0.0
	if not _weapon_heat_locked:
		_heat_lockout_announced = false
	_apply_heat_vent_presentation(_presented_heat_ratio)


## A steady, monotonic fade with no oscillation term, so the hottest frame of a
## lockout is the one the accessibility ceiling is measured against.
func _apply_heat_vent_presentation(heat_ratio: float) -> void:
	if _heat_vent_batch == null or not is_instance_valid(_heat_vent_batch):
		return
	var clamped := clampf(heat_ratio, 0.0, 1.0)
	var visible_vent := _active and clamped > HEAT_VENT_VISIBLE_RATIO
	_heat_vent_batch.visible = visible_vent
	var material := _materials.get("heat_vent") as StandardMaterial3D
	if material == null:
		return
	# The shared vent material is the one animated value; both collars read it, so
	# a hotter gun is one material write per frame rather than two node writes.
	material.emission_energy_multiplier = (
		_heat_vent_peak_emission_energy() * clamped * clamped if visible_vent else 0.0
	)
	material.albedo_color = HULL_SHADE.lerp(VENT_HOT, clamped)


func _add_heat_vent_batch(parent: Node3D) -> MultiMeshInstance3D:
	# A pair of machined vent collars already implied by the gun shrouds, sharing
	# the housings' 28-segment rim profile and one emissive material. No new
	# texture, no new light, and one bounded submission for both sides.
	var mesh := StationSurfaceKit.chamfered_cylinder_mesh_cached(
		HEAT_VENT_RADIUS, HEAT_VENT_RADIUS, HEAT_VENT_HEIGHT, 28,
		_chamfered_cylinder_cache, ShipSurfaceDetail.CYLINDER_WALL_RINGS,
		true, true, _materials.heat_vent
	)
	var rotation_basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0))
	var transforms: Array[Transform3D] = []
	var bounds := AABB()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = HEAT_VENT_COPY_COUNT
	multi.visible_instance_count = -1
	for index in HEAT_VENT_COPY_COUNT:
		var authored_transform := Transform3D(rotation_basis, HEAT_VENT_POSITIONS[index])
		transforms.append(authored_transform)
		multi.set_instance_transform(index, authored_transform)
		var instance_bounds := (authored_transform * mesh.get_aabb()).abs()
		bounds = instance_bounds if index == 0 else bounds.merge(instance_bounds)
	multi.custom_aabb = bounds
	var batch := MultiMeshInstance3D.new()
	batch.name = "WeaponHeatVentBatch"
	batch.multimesh = multi
	batch.layers = 1
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	batch.visible = false
	batch.set_meta(&"presentation_only", true)
	batch.set_meta(&"authored_visual_names", PackedStringArray(HEAT_VENT_NAMES))
	batch.set_meta(&"authored_instance_transforms", transforms.duplicate())
	parent.add_child(batch)
	return batch


func _choose_motion_direction(target_direction: Vector3, distance: float) -> Vector3:
	var role_direction := _role_tactic_motion_direction(target_direction, distance)
	if role_direction.length_squared() > 0.001:
		return role_direction.normalized()
	if (
		_evasive_maneuver_id == EVASIVE_MANEUVER_LATERAL_BREAK
		and _evasive_maneuver_state == &"active"
	):
		var lateral_break := (
			Vector3.UP.cross(target_direction).normalized()
			* _evasive_maneuver_direction_sign
		)
		var break_direction := (
			lateral_break * LATERAL_BREAK_LATERAL_WEIGHT
			- target_direction * LATERAL_BREAK_RETREAT_WEIGHT
			+ Vector3.UP * 0.08
		)
		if break_direction.length_squared() > 0.001:
			return break_direction.normalized()
	if _pressure_turn_state == &"active":
		var pressure_lateral := (
			Vector3.UP.cross(target_direction).normalized()
			* _pressure_turn_direction_sign
		)
		var pressure_direction := (
			pressure_lateral * PRESSURE_TURN_LATERAL_WEIGHT
			- target_direction * PRESSURE_TURN_RETREAT_WEIGHT
			+ Vector3.UP * 0.06
		)
		if pressure_direction.length_squared() > 0.001:
			return pressure_direction.normalized()
	var orbit_direction := Vector3.UP.cross(target_direction).normalized() * _orbit_sign
	var vertical_weave := Vector3.UP * sin(_elapsed * 0.83 + 0.7) * 0.25
	var radial_weight := clampf((distance - preferred_range) / maxf(preferred_range, 1.0), -1.0, 1.0)
	var desired := orbit_direction * 0.78 + target_direction * radial_weight * 0.95 + vertical_weave
	if distance > preferred_range * 1.75:
		desired = target_direction * 0.9 + orbit_direction * 0.24 + vertical_weave
	elif distance < retreat_range:
		desired = -target_direction * 0.86 + orbit_direction * 0.52 + vertical_weave
	if desired.length_squared() <= 0.001:
		return target_direction
	return desired.normalized()


func _update_evasive_maneuver_state(delta: float, modifiers: Dictionary) -> void:
	if _evasive_maneuver_state != &"active":
		return
	var mobility := clampf(
		float(modifiers.get("mobility_multiplier", 0.0)),
		0.0,
		1.0
	)
	_evasive_maneuver_last_mobility = mobility
	if mobility <= 0.0 or bool(modifiers.get("mobility_disabled", true)):
		_cancel_evasive_maneuver(&"engine_mobility_lost")
		return
	if not _has_target_awareness(modifiers):
		_cancel_evasive_maneuver(&"target_awareness_lost")
		return
	_evasive_maneuver_elapsed_seconds = minf(
		LATERAL_BREAK_DURATION_SECONDS,
		_evasive_maneuver_elapsed_seconds + maxf(delta, 0.0)
	)
	if _evasive_maneuver_elapsed_seconds >= LATERAL_BREAK_DURATION_SECONDS:
		_evasive_maneuver_state = &"completed"


func _cancel_evasive_maneuver(_reason: StringName) -> void:
	if _evasive_maneuver_state == &"active":
		_evasive_maneuver_state = &"cancelled"


func _clear_evasive_maneuver_configuration(_reason: StringName) -> void:
	if _evasive_maneuver_state == &"active":
		_evasive_maneuver_state = &"cancelled"
	elif _evasive_maneuver_state not in [&"completed", &"cancelled"]:
		_evasive_maneuver_state = &"idle"
	_evasive_maneuver_id = EVASIVE_MANEUVER_NONE


func _update_pressure_turn_state(delta: float, modifiers: Dictionary) -> void:
	if _pressure_turn_state != &"active":
		return
	var mobility := clampf(
		float(modifiers.get("mobility_multiplier", 0.0)),
		0.0,
		1.0
	)
	_pressure_turn_last_mobility = mobility
	if mobility <= 0.0 or bool(modifiers.get("mobility_disabled", true)):
		_cancel_pressure_turn(&"engine_mobility_lost")
		return
	if not _has_target_awareness(modifiers):
		_cancel_pressure_turn(&"target_awareness_lost")
		return
	_pressure_turn_elapsed_seconds = minf(
		PRESSURE_TURN_DURATION_SECONDS,
		_pressure_turn_elapsed_seconds + maxf(delta, 0.0)
	)
	if _pressure_turn_elapsed_seconds >= PRESSURE_TURN_DURATION_SECONDS:
		_pressure_turn_state = &"completed"


func _prepare_pressure_turn_telegraph() -> void:
	if (
		not _pressure_turn_automatic_enabled
		or _firing_pattern_id != FIRE_PATTERN_SINGLE_SHOT
		or (_pressure_turn_completed_cycles + 1) % PRESSURE_TURN_CYCLE_INTERVAL != 0
	):
		return
	_pressure_turn_state = &"telegraph"
	_pressure_turn_elapsed_seconds = 0.0
	_pressure_turn_direction_sign = -1.0 if _orbit_sign >= 0.0 else 1.0
	_pressure_turn_last_mobility = clampf(
		float(get_operational_modifiers().get("mobility_multiplier", 0.0)),
		0.0,
		1.0
	)


func _commit_pressure_turn() -> void:
	if _pressure_turn_state != &"telegraph":
		return
	_orbit_sign = _pressure_turn_direction_sign
	_pressure_turn_elapsed_seconds = 0.0
	_pressure_turn_state = &"active"


func _cancel_pressure_turn(_reason: StringName) -> void:
	if _pressure_turn_state in [&"telegraph", &"active"]:
		_pressure_turn_state = &"cancelled"
	_pressure_turn_elapsed_seconds = 0.0


func _reset_pressure_turn_tactic() -> void:
	_pressure_turn_state = &"idle"
	_pressure_turn_elapsed_seconds = 0.0
	_pressure_turn_direction_sign = 1.0
	_pressure_turn_completed_cycles = 0
	_pressure_turn_last_mobility = 1.0


func _avoid_world_geometry(desired_direction: Vector3) -> Vector3:
	if not is_inside_tree():
		return desired_direction
	var look_ahead := 12.0 + velocity.length() * 0.28
	var origin := global_position
	var query := PhysicsRayQueryParameters3D.create(
		origin,
		origin + desired_direction * look_ahead,
		WORLD_LAYER,
		[get_rid()]
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return desired_direction
	var surface_normal: Vector3 = hit.get("normal", Vector3.UP)
	var tangent := desired_direction.slide(surface_normal).normalized()
	if tangent.length_squared() <= 0.001:
		tangent = surface_normal.cross(Vector3.UP).normalized()
	return (tangent * 0.8 + surface_normal * 0.65).normalized()


func _update_attitude(target_direction: Vector3, delta: float) -> void:
	var aim_direction := target_direction
	if aim_direction.length_squared() <= 0.001:
		aim_direction = _last_motion_direction
	var look_up := Vector3.UP
	if absf(aim_direction.dot(look_up)) > 0.965:
		look_up = Vector3.FORWARD
	var desired_basis := Basis.looking_at(aim_direction, look_up).orthonormalized()
	var lateral_speed := global_basis.x.dot(velocity)
	var bank_target := clampf(lateral_speed / maxf(cruise_speed, 1.0), -0.18, 0.18)
	_bank_angle = lerpf(_bank_angle, bank_target, 1.0 - exp(-5.0 * delta))
	desired_basis = (desired_basis * Basis(Vector3.BACK, _bank_angle)).orthonormalized()
	var modifiers := get_operational_modifiers()
	var mobility := clampf(float(modifiers.get("mobility_multiplier", 0.0)), 0.0, 1.0)
	var blend := 1.0 - exp(-deg_to_rad(turn_speed_degrees) * mobility * delta)
	global_basis = Basis(Quaternion(global_basis.orthonormalized()).slerp(
		Quaternion(desired_basis),
		blend
	)).orthonormalized()


func _resolve_slide_collisions() -> void:
	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		velocity = velocity.slide(collision.get_normal()) * 0.88


func _update_weapon(target_position: Vector3, target_direction: Vector3, distance: float, delta: float) -> void:
	var modifiers := get_operational_modifiers()
	var fire_modifier := clampf(float(modifiers.get("fire_multiplier", 0.0)), 0.0, 1.0)
	var targeting_modifier := clampf(
		float(modifiers.get("targeting_multiplier", 0.0)),
		0.0,
		1.0
	)
	if fire_modifier <= 0.0 or bool(modifiers.get("fire_disabled", true)):
		_telegraph_remaining = 0.0
		_clear_pending_pattern_projectiles()
		_cancel_pressure_turn(&"weapon_disabled")
		return
	if _role_tactic_suppresses_fire():
		_telegraph_remaining = 0.0
		_clear_pending_pattern_projectiles()
		return
	if _pattern_projectiles_remaining > 0:
		_update_pattern_followup(
			target_position,
			target_direction,
			distance,
			delta,
			modifiers,
			fire_modifier,
			targeting_modifier
		)
		return
	if _telegraph_remaining > 0.0:
		# Charging is a visible commitment, not a guaranteed hit. A player who
		# breaks line of sight, range, or the defender's firing cone cancels it.
		var still_aimed := (-global_basis.z).dot(target_direction) >= _aim_acceptance_dot(
			0.86,
			targeting_modifier
		)
		if distance > engagement_range or not still_aimed or not _has_line_of_sight(target_position):
			_telegraph_remaining = 0.0
			_cooldown_remaining = maxf(_cooldown_remaining, 0.28)
			_cancel_pressure_turn(&"charge_cancelled")
			return
		_telegraph_remaining = maxf(0.0, _telegraph_remaining - delta)
		if _telegraph_remaining <= 0.0:
			_fire_at_target(_get_target_aim_position())
		return
	if _cooldown_remaining > 0.0 or distance > engagement_range:
		return
	var forward := -global_basis.z
	if forward.dot(target_direction) < _aim_acceptance_dot(0.94, targeting_modifier) \
			or not _has_line_of_sight(target_position):
		return
	# Aimed, in range, and off cooldown: this is the frame the defender tries to
	# fire. The gun's own authority is asked last, because a lockout is a property
	# of the weapon rather than of the tactical picture.
	var heat := get_weapon_heat_snapshot()
	if bool(heat.get("locked", false)):
		_on_weapon_heat_lockout_withheld_fire(float(heat.get("lockout_remaining", 0.0)))
		return
	_prepare_pressure_turn_telegraph()
	_telegraph_remaining = telegraph_time


func _aim_acceptance_dot(nominal_dot: float, targeting_modifier: float) -> float:
	return clampf(
		lerpf(0.995, nominal_dot, clampf(targeting_modifier, 0.0, 1.0)),
		nominal_dot,
		0.995
	)


func _has_line_of_sight(target_position: Vector3) -> bool:
	if not is_inside_tree():
		return true
	var query := PhysicsRayQueryParameters3D.create(
		global_position,
		target_position,
		WORLD_LAYER,
		[get_rid()]
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _fire_at_target(target_position: Vector3) -> void:
	if not _active or not _has_current_target():
		return
	var modifiers := get_operational_modifiers()
	if not _has_target_awareness(modifiers):
		return
	var fire_modifier := clampf(float(modifiers.get("fire_multiplier", 0.0)), 0.0, 1.0)
	if fire_modifier <= 0.0 or bool(modifiers.get("fire_disabled", true)):
		return
	if not _dispatch_projectile(target_position):
		return
	var profile := FIRE_PATTERN_PROFILES.get(
		_firing_pattern_id,
		FIRE_PATTERN_PROFILES[FIRE_PATTERN_SINGLE_SHOT]
	) as Dictionary
	_pattern_projectiles_remaining = clampi(
		int(profile.projectile_count) - 1,
		0,
		MAX_PATTERN_PROJECTILES_PER_CYCLE - 1
	)
	if _pattern_projectiles_remaining > 0:
		_pattern_interval_remaining = float(profile.interval_seconds) / fire_modifier
		_cooldown_remaining = 0.0
	else:
		_finish_firing_cycle(profile, fire_modifier)


func _update_pattern_followup(
	target_position: Vector3,
	target_direction: Vector3,
	distance: float,
	delta: float,
	modifiers: Dictionary,
	fire_modifier: float,
	targeting_modifier: float
	) -> void:
	_pattern_interval_remaining = maxf(0.0, _pattern_interval_remaining - delta)
	if _pattern_interval_remaining > 0.0:
		return
	var still_aimed := (-global_basis.z).dot(target_direction) >= _aim_acceptance_dot(
		0.82,
		targeting_modifier
	)
	if (
		distance > engagement_range
		or not still_aimed
		or not _has_target_awareness(modifiers)
		or not _has_line_of_sight(target_position)
		or not _dispatch_projectile(_get_target_aim_position())
	):
		_clear_pending_pattern_projectiles()
		_cooldown_remaining = maxf(_cooldown_remaining, 0.28 / fire_modifier)
		return
	_pattern_projectiles_remaining -= 1
	var profile := FIRE_PATTERN_PROFILES.get(
		_firing_pattern_id,
		FIRE_PATTERN_PROFILES[FIRE_PATTERN_SINGLE_SHOT]
	) as Dictionary
	if _pattern_projectiles_remaining > 0:
		_pattern_interval_remaining = float(profile.interval_seconds) / fire_modifier
	else:
		_finish_firing_cycle(profile, fire_modifier)


func _dispatch_projectile(target_position: Vector3) -> bool:
	if not _active or not _has_current_target():
		return false
	var muzzle := _muzzle_starboard if _alternate_muzzle else _muzzle_port
	_alternate_muzzle = not _alternate_muzzle
	var target_velocity := Vector3.ZERO
	var target_body := _target as CharacterBody3D
	if target_body != null:
		target_velocity = target_body.velocity
	var flight_time := clampf(muzzle.global_position.distance_to(target_position) / projectile_speed, 0.0, 1.15)
	var predicted_position := target_position + target_velocity * flight_time
	var direction := (predicted_position - muzzle.global_position).normalized()
	if direction.length_squared() <= 0.001:
		direction = -global_basis.z
	projectile_fired.emit(muzzle.global_position, direction)
	_spawn_muzzle_flash(muzzle.global_position)
	return true


func _finish_firing_cycle(profile: Dictionary, fire_modifier: float) -> void:
	_clear_pending_pattern_projectiles()
	if (
		_pressure_turn_automatic_enabled
		and _firing_pattern_id == FIRE_PATTERN_SINGLE_SHOT
	):
		_pressure_turn_completed_cycles += 1
		_commit_pressure_turn()
	_cooldown_remaining = (
		weapon_cooldown * float(profile.cooldown_multiplier) / maxf(fire_modifier, 0.001)
	)


func _clear_pending_pattern_projectiles() -> void:
	_pattern_projectiles_remaining = 0
	_pattern_interval_remaining = 0.0


func _set_damage_stage() -> void:
	_set_damage_stage_for_health(get_health(), _active)


func _set_damage_stage_for_health(presented_health: float, presentation_active: bool) -> void:
	if _damage_sparks == null or _damage_smoke == null:
		return
	var ratio := presented_health / maxf(get_maximum_health(), 0.001)
	_set_retained_particles_active(
		_damage_sparks,
		presentation_active and ratio <= 0.67
	)
	_set_engine_component_damage_presentation(presentation_active)
	_set_weapon_component_damage_presentation(presentation_active)
	_set_sensor_component_damage_presentation(presentation_active)


func _restore_component_damage_presentation_after_reset(reset_result: Dictionary) -> void:
	_presented_component_generation = int(reset_result.get("generation", 0))
	_clear_component_damage_presentation()
	if _visual_root != null and is_instance_valid(_visual_root):
		_visual_root.visible = true
	for glow in _engine_glows:
		if glow != null and is_instance_valid(glow):
			glow.scale = Vector3.ONE
			glow.visible = true
	for engine_light in _engine_lights:
		if engine_light != null and is_instance_valid(engine_light):
			engine_light.light_energy = NOMINAL_IDLE_ENGINE_STRENGTH * 1.9
	_set_damage_stage()


func _clear_component_damage_presentation() -> void:
	if _damage_sparks != null:
		_restart_particles_cleared(_damage_sparks)
	if _weapon_damage_sparks != null:
		_restart_particles_cleared(_weapon_damage_sparks)
	if _sensor_damage_light != null:
		_sensor_damage_light.light_energy = 0.0
	_presented_sensor_damage_stage = &"nominal"
	_clear_engine_component_damage_presentation()


func _update_presentation(delta: float) -> void:
	if not _built:
		return
	_sync_weapon_heat_presentation()
	_sync_weapon_damage_anchor()
	_sync_sensor_damage_anchor()
	var engine_strength := 0.0
	if _active:
		engine_strength = NOMINAL_IDLE_ENGINE_STRENGTH \
			+ clampf(velocity.length() / maxf(chase_speed, 1.0), 0.0, 1.0) * 0.4
		engine_strength *= clampf(_presented_engine_performance_multiplier, 0.0, 1.0)
	for index in _engine_glows.size():
		var glow := _engine_glows[index]
		var side_damage := 1.0
		if _presented_engine_damage_stage == &"critical" and index == 0:
			side_damage = 0.55 + 0.25 * maxf(0.0, sin(_elapsed * 23.0))
		# CylinderMesh length is local Y even after the visual node is rotated.
		glow.scale.y = lerpf(glow.scale.y, 0.55 + engine_strength * side_damage, 1.0 - exp(-9.0 * delta))
		glow.visible = _active
		if index < _engine_lights.size():
			_engine_lights[index].light_energy = engine_strength * side_damage * 1.9

	var charge := 0.0
	var charge_active := _active and _telegraph_remaining > 0.0
	if charge_active:
		charge = 1.0 - _telegraph_remaining / maxf(telegraph_time, 0.001)
		charge = clampf(charge, 0.0, 1.0)
		charge = 0.22 + charge * 1.15 + sin(_elapsed * 34.0) * 0.08
	var telegraph_multipliers := _get_presentation_telegraph_multipliers()
	var retained_telegraph_index := 0
	for lens in _warning_lenses:
		var pattern_multiplier := 1.0
		if (
			(charge_active or _role_tactic_is_telegraphing())
			and _weapon_telegraph_mesh != null
			and lens.mesh == _weapon_telegraph_mesh
		):
			if retained_telegraph_index < telegraph_multipliers.size():
				pattern_multiplier = telegraph_multipliers[retained_telegraph_index]
			retained_telegraph_index += 1
		lens.scale = Vector3.ONE * (0.8 + charge * 0.55) * pattern_multiplier
		lens.visible = _active
	if _warning_light != null:
		_warning_light.light_energy = charge * 5.0


## Static, non-color geometry only. This composes with the existing charge size
## and never touches muzzle/projectile dispatch or derived-archetype lenses.
func _get_firing_pattern_telegraph_scale_multipliers() -> PackedFloat32Array:
	if _pressure_turn_state == &"telegraph":
		return _get_pressure_turn_telegraph_multipliers()
	var profile := FIRE_PATTERN_PROFILES.get(
		_firing_pattern_id,
		FIRE_PATTERN_PROFILES[FIRE_PATTERN_SINGLE_SHOT]
	) as Dictionary
	var configured := profile.get("telegraph_scale_multipliers", [1.0, 1.0]) as Array
	var multipliers := PackedFloat32Array()
	for index in WEAPON_TELEGRAPH_COPY_COUNT:
		multipliers.append(clampf(
			float(configured[index]) if index < configured.size() else 1.0,
			0.5,
			1.5
		))
	return multipliers


func _get_pressure_turn_telegraph_multipliers() -> PackedFloat32Array:
	if _pressure_turn_direction_sign < 0.0:
		return PackedFloat32Array([
			PRESSURE_TURN_TELEGRAPH_LARGE_SCALE,
			PRESSURE_TURN_TELEGRAPH_SMALL_SCALE,
		])
	return PackedFloat32Array([
		PRESSURE_TURN_TELEGRAPH_SMALL_SCALE,
		PRESSURE_TURN_TELEGRAPH_LARGE_SCALE,
	])


func _destroy_interceptor(death_position: Vector3) -> void:
	_active = false
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_telegraph_remaining = 0.0
	_cooldown_remaining = 0.0
	_clear_pending_pattern_projectiles()
	_clear_evasive_maneuver_configuration(&"destroyed")
	_reset_pressure_turn_tactic()
	_clear_role_tactic(&"destroyed")
	_reset_weapon_heat_presentation()
	destroyed.emit(death_position)


func _queue_damage_presentation(sequence: int, presentation: Dictionary) -> void:
	if _pending_damage_presentations.has(sequence):
		var replaced := _pending_damage_presentations[sequence] as Dictionary
		if (
			sequence == _pending_terminal_presentation_sequence
			and bool(replaced.get("terminal", false))
		):
			_pending_terminal_presentation_sequence = -1
		_pending_damage_presentation_order.erase(sequence)
	_pending_damage_presentations[sequence] = presentation.duplicate(true)
	_pending_damage_presentation_order.append(sequence)
	if bool(presentation.get("terminal", false)):
		_pending_terminal_presentation_sequence = sequence
	while _pending_damage_presentation_order.size() > MAX_PENDING_DAMAGE_PRESENTATIONS:
		var evicted_sequence: int = _pending_damage_presentation_order.pop_front()
		_pending_damage_presentations.erase(evicted_sequence)
		if evicted_sequence == _pending_terminal_presentation_sequence:
			_pending_terminal_presentation_sequence = -1


func _present_damage_record(presentation: Dictionary) -> void:
	var hit_position: Vector3 = presentation.get("hit_position", Vector3.ZERO)
	_spawn_impact_sparks(hit_position)
	if bool(presentation.get("terminal", false)):
		_clear_component_damage_presentation()
		_visual_root.visible = false
		_pending_terminal_presentation_sequence = -1
		var effect_pose: Transform3D = presentation.get("effect_pose", global_transform)
		var inherited_velocity: Vector3 = presentation.get("inherited_velocity", Vector3.ZERO)
		_spawn_destruction_burst(inherited_velocity, effect_pose)
		return
	# Receipts may arrive out of firing order when shot ranges differ. Persistent
	# damage cues must reflect current authority, never an older receipt that
	# would visually heal a craft after a newer critical hit was presented.
	_set_damage_stage_for_health(get_health(), _active)


func _ensure_hull_damage_adapter() -> void:
	if _hull_damage == null:
		_hull_damage = RangeOpponentDamageAdapterType.new(maximum_health) \
			as RangeOpponentComponentDamageAdapter


## The authored engine plumes/lights and existing port-engine smoke remain the
## only propulsion presentation. Their stage comes from the shared engine
## component snapshot; movement still consumes the model's mobility modifier.
func _set_engine_component_damage_presentation(presentation_active: bool) -> void:
	var engine_state := _get_component_damage_state(
		RangeOpponentComponentDamageAdapter.ENGINE_COMPONENT_ID
	)
	var stage := engine_state.get("stage", {}) as Dictionary
	_presented_engine_damage_stage = (
		StringName(stage.get("stage_id", &"nominal"))
		if presentation_active else &"nominal"
	)
	_presented_engine_performance_multiplier = (
		clampf(float(stage.get("performance_multiplier", 1.0)), 0.0, 1.0)
		if presentation_active else 1.0
	)
	if _damage_smoke != null:
		_set_retained_particles_active(
			_damage_smoke,
			presentation_active and (
				_presented_engine_damage_stage == &"critical"
				or _presented_engine_damage_stage == &"destroyed"
			)
		)


func _clear_engine_component_damage_presentation() -> void:
	_presented_engine_damage_stage = &"nominal"
	_presented_engine_performance_multiplier = 1.0
	if _damage_smoke != null:
		_restart_particles_cleared(_damage_smoke)
	for glow in _engine_glows:
		if glow != null and is_instance_valid(glow):
			glow.visible = false
	for engine_light in _engine_lights:
		if engine_light != null and is_instance_valid(engine_light):
			engine_light.light_energy = 0.0


## Persistent, component-local damage feedback. Every production derivative
## supplies its actual firing muzzle through `_get_firing_muzzle()`, so the one
## inherited emitter follows a nose cannon, tail turret, repeater, or lance
## without duplicating presentation or damage authority in each archetype.
func _set_weapon_component_damage_presentation(presentation_active: bool) -> void:
	if _weapon_damage_sparks == null:
		return
	var weapon_state := _get_component_damage_state(
		RangeOpponentComponentDamageAdapter.WEAPON_COMPONENT_ID
	)
	var stage := weapon_state.get("stage", {}) as Dictionary
	var stage_id := StringName(stage.get("stage_id", &"nominal"))
	var should_emit := presentation_active and stage_id != &"nominal"
	_sync_weapon_damage_anchor()
	if (
		(_weapon_damage_sparks.emitting or _weapon_damage_sparks.visible)
		and not should_emit
	):
		_restart_particles_cleared(_weapon_damage_sparks)
	else:
		_set_retained_particles_active(_weapon_damage_sparks, should_emit)


func _ensure_weapon_component_damage_presentation() -> void:
	if _weapon_damage_sparks != null and is_instance_valid(_weapon_damage_sparks):
		return
	_ensure_particle_meshes()
	_weapon_damage_sparks = _make_spark_particles(10, 0.55, 2.8)
	_weapon_damage_sparks.name = "WeaponDamageSparks"
	_weapon_damage_sparks.one_shot = false
	_weapon_damage_sparks.emitting = false
	_weapon_damage_sparks.visible = false
	add_child(_weapon_damage_sparks)
	_sync_weapon_damage_anchor()


## Sensor degradation remains behaviorally owned by the existing targeting
## modifier. This inherited light adds only a local read at each authored
## sensor/mast node, and its presented stage advances with damage receipts.
func _set_sensor_component_damage_presentation(presentation_active: bool) -> void:
	if _sensor_damage_light == null:
		return
	var sensor_state := _get_component_damage_state(
		RangeOpponentComponentDamageAdapter.SENSOR_COMPONENT_ID
	)
	var stage := sensor_state.get("stage", {}) as Dictionary
	_presented_sensor_damage_stage = (
		StringName(stage.get("stage_id", &"nominal"))
		if presentation_active else &"nominal"
	)
	_sync_sensor_damage_anchor()
	var energy := 0.0
	if _presented_sensor_damage_stage == &"damaged":
		energy = 2.4
	elif _presented_sensor_damage_stage == &"critical":
		energy = 4.8
	_sensor_damage_light.light_energy = energy


func _ensure_sensor_component_damage_presentation() -> void:
	if _sensor_damage_light != null and is_instance_valid(_sensor_damage_light):
		return
	_sensor_damage_light = OmniLight3D.new()
	_sensor_damage_light.name = "SensorDamageLight"
	_sensor_damage_light.light_color = DAMAGE_ORANGE
	_sensor_damage_light.light_energy = 0.0
	_sensor_damage_light.omni_range = 5.0
	_sensor_damage_light.shadow_enabled = false
	_sensor_damage_light.set_meta(&"presentation_only", true)
	add_child(_sensor_damage_light)
	_sync_sensor_damage_anchor()


func _sync_sensor_damage_anchor() -> void:
	if _sensor_damage_light == null or not is_instance_valid(_sensor_damage_light):
		return
	var anchor := _get_sensor_component_anchor()
	if anchor != null and is_instance_valid(anchor) and anchor.is_inside_tree():
		_sensor_damage_light.global_position = anchor.global_position


func _get_sensor_component_anchor() -> Node3D:
	if _visual_root == null or not is_instance_valid(_visual_root):
		return self
	var anchor_name := StringName(
		SENSOR_DAMAGE_ANCHOR_NAMES.get(StringName(_visual_root.name), &"")
	)
	if not anchor_name.is_empty():
		var anchor := _visual_root.find_child(String(anchor_name), true, false) as Node3D
		if anchor != null:
			return anchor
	return _visual_root


func _sync_weapon_damage_anchor() -> void:
	if _weapon_damage_sparks == null or not is_instance_valid(_weapon_damage_sparks):
		return
	var muzzle := _get_firing_muzzle()
	if muzzle != null and is_instance_valid(muzzle) and muzzle.is_inside_tree():
		_weapon_damage_sparks.global_position = muzzle.global_position


## Shared presentation anchor. Resolver-backed derivatives may override this
## for non-nose mounts; the base defender follows its alternating live muzzle.
func _get_firing_muzzle() -> Node3D:
	return _muzzle_starboard if _alternate_muzzle else _muzzle_port


func _get_component_damage_state(component_id: StringName) -> Dictionary:
	if _hull_damage == null:
		return {}
	var snapshot := _hull_damage.get_snapshot()
	var model := snapshot.get("model", {}) as Dictionary
	for component_variant in model.get("components", []) as Array:
		if not component_variant is Dictionary:
			continue
		var component := component_variant as Dictionary
		if StringName(component.get("component_id", &"")) == component_id:
			return component.duplicate(true)
	return {}


func _clear_pending_damage_presentations() -> void:
	_pending_damage_presentations.clear()
	_pending_damage_presentation_order.clear()
	_pending_terminal_presentation_sequence = -1


func _damage_presentation_record_is_current(
		receipt_sequence: int,
		presentation: Dictionary
	) -> bool:
	if int(presentation.get("sequence", -1)) != receipt_sequence:
		return false
	if int(presentation.get("activation_generation", -1)) != _activation_generation:
		return false
	var snapshot := get_component_damage_snapshot()
	var model := snapshot.get("model", {}) as Dictionary
	if int(presentation.get("damage_generation", -1)) != int(model.get("generation", 0)):
		return false
	var damage_sequence := int(presentation.get("damage_sequence", -1))
	var current_sequence := int(model.get("last_damage_sequence", -1))
	if damage_sequence < 0 or damage_sequence > current_sequence:
		return false
	var damage_revision := int(presentation.get("damage_revision", -1))
	return damage_revision > 0 and damage_revision <= int(model.get("revision", 0))


func _spawn_impact_sparks(hit_position: Vector3) -> void:
	if not is_inside_tree():
		return
	var sparks := _make_spark_particles(15, 0.42, 7.5)
	sparks.name = "ImpactSparks"
	_get_world_effect_host().add_child(sparks)
	if hit_position != Vector3.ZERO:
		sparks.global_position = hit_position
	else:
		sparks.global_position = global_position - global_basis.z * 1.5
	sparks.emitting = true
	var effect_id := sparks.get_instance_id()
	_transient_effects[effect_id] = sparks
	get_tree().create_timer(0.9).timeout.connect(_remove_transient_effect.bind(effect_id))


func _spawn_muzzle_flash(world_position: Vector3) -> void:
	if not is_inside_tree():
		return
	var flash := _make_spark_particles(9, 0.16, 3.2)
	flash.name = "DefenseMuzzleFlash"
	_get_world_effect_host().add_child(flash)
	flash.global_position = world_position
	flash.emitting = true
	var effect_id := flash.get_instance_id()
	_transient_effects[effect_id] = flash
	get_tree().create_timer(0.45).timeout.connect(_remove_transient_effect.bind(effect_id))


func _spawn_destruction_burst(
	inherited_velocity: Vector3,
	effect_pose: Transform3D
	) -> void:
	if not is_inside_tree():
		return
	_destruction_generation += 1
	var effect_generation := _destruction_generation
	effect_pose.basis = effect_pose.basis.orthonormalized()
	_destruction_root = Node3D.new()
	_destruction_root.name = "RangeOpponentDestructionEffects"
	_get_world_effect_host().add_child(_destruction_root)
	_destruction_root.global_transform = effect_pose

	var burst := _make_spark_particles(72, 1.15, 14.0)
	burst.name = "InterceptorDestructionBurst"
	_destruction_root.add_child(burst)
	burst.position = Vector3.ZERO
	burst.emitting = true
	get_tree().create_timer(2.2).timeout.connect(burst.queue_free)

	var smoke_burst := _make_smoke_particles(true)
	smoke_burst.name = "DestructionSmoke"
	smoke_burst.amount = 28
	smoke_burst.lifetime = 1.75
	smoke_burst.one_shot = true
	smoke_burst.explosiveness = 0.95
	smoke_burst.initial_velocity_min = 1.5
	smoke_burst.initial_velocity_max = 5.0
	_destruction_root.add_child(smoke_burst)
	smoke_burst.emitting = true
	get_tree().create_timer(3.0).timeout.connect(smoke_burst.queue_free)

	_destruction_light = OmniLight3D.new()
	_destruction_light.name = "DestructionFlash"
	_destruction_light.light_color = SIGNAL_AMBER
	_destruction_light.light_energy = _destruction_light_peak()
	_destruction_light.omni_range = 7.0
	_destruction_light.shadow_enabled = false
	_destruction_root.add_child(_destruction_light)
	_destruction_time = 0.72

	for index in 10:
		var debris := RigidBody3D.new()
		debris.name = "HullDebris%02d" % index
		debris.collision_layer = 0
		debris.collision_mask = WORLD_LAYER
		debris.gravity_scale = 0.0
		debris.mass = 0.35 + float(index % 3) * 0.18
		debris.linear_damp = 0.18
		debris.angular_damp = 0.22
		var angle := TAU * float(index) / 10.0
		var offset := Vector3(cos(angle) * (0.8 + float(index % 2)), sin(angle * 1.7) * 0.65, sin(angle) * 1.8)
		debris.position = offset
		var mesh_instance := MeshInstance3D.new()
		var debris_mesh := BoxMesh.new()
		debris_mesh.size = Vector3(0.28 + float(index % 3) * 0.2, 0.14 + float(index % 2) * 0.16, 0.65 + float(index % 4) * 0.22)
		debris_mesh.material = _materials.ivory if index % 3 != 0 else _materials.cyan
		mesh_instance.mesh = debris_mesh
		debris.add_child(mesh_instance)
		var collision_shape := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = debris_mesh.size
		collision_shape.shape = shape
		debris.add_child(collision_shape)
		_destruction_root.add_child(debris)
		var burst_direction := Vector3(cos(angle), 0.18 + float(index % 4) * 0.12, sin(angle)).normalized()
		debris.linear_velocity = inherited_velocity * 0.28 + burst_direction * (5.5 + float(index % 5))
		debris.angular_velocity = Vector3(1.4 + index, 2.1 + index * 0.4, -1.8 - index * 0.25)
		var debris_id := debris.get_instance_id()
		_debris[debris_id] = debris
		get_tree().create_timer(DESTRUCTION_EFFECT_LIFETIME).timeout.connect(
			_remove_debris.bind(debris_id, effect_generation)
		)
	get_tree().create_timer(DESTRUCTION_EFFECT_LIFETIME).timeout.connect(
		_expire_destruction_effect.bind(effect_generation)
	)


func _remove_debris(debris_id: int, effect_generation: int) -> void:
	if effect_generation != _destruction_generation:
		return
	var debris: Variant = _debris.get(debris_id)
	_debris.erase(debris_id)
	if is_instance_valid(debris):
		debris.queue_free()


func _expire_destruction_effect(effect_generation: int) -> void:
	if effect_generation != _destruction_generation:
		return
	_clear_destruction_root()


func _remove_transient_effect(effect_id: int) -> void:
	var effect: Variant = _transient_effects.get(effect_id)
	_transient_effects.erase(effect_id)
	if is_instance_valid(effect):
		effect.queue_free()


## Persistent opponent particle nodes are hidden as well as stopped. A dormant
## CPUParticles3D can retain renderer buffer contents after emission ends; hiding
## the GeometryInstance prevents that buffer from appearing as near-camera or
## screen-filling geometry until the authoritative damage stage needs it again.
func _set_retained_particles_active(particles: CPUParticles3D, active: bool) -> void:
	if not is_instance_valid(particles):
		return
	if active:
		particles.visible = true
		particles.emitting = true
		return
	particles.emitting = false
	particles.visible = false


func _refresh_retained_particle_visibility() -> void:
	if _tearing_down or not is_inside_tree() or is_queued_for_deletion() or not _built:
		return
	_set_damage_stage_for_health(get_health(), _active)


func _restart_particles_cleared(particles: CPUParticles3D) -> void:
	if not is_instance_valid(particles):
		return
	_set_retained_particles_active(particles, false)
	if particles.is_inside_tree():
		particles.restart(true)
		particles.emitting = false
		particles.visible = false


func _clear_destruction_effects() -> void:
	_clear_pending_damage_presentations()
	_clear_destruction_root()
	for effect in _transient_effects.values():
		_remove_world_node(effect)
	_transient_effects.clear()


func _clear_destruction_root() -> void:
	_destruction_generation += 1
	_destruction_time = 0.0
	_remove_world_node(_destruction_root)
	_destruction_root = null
	_destruction_light = null
	_debris.clear()


func _remove_world_node(node: Variant) -> void:
	if not is_instance_valid(node):
		return
	# Explicit deactivate/reactivate calls detach immediately. During tree exit,
	# the world host may itself be busy removing children, so defer only deletion.
	if not _tearing_down and node.get_parent() != null:
		node.get_parent().remove_child(node)
	node.queue_free()


func _get_world_effect_host() -> Node:
	var current_scene := get_tree().current_scene
	if is_instance_valid(current_scene) and current_scene != self and not is_ancestor_of(current_scene):
		return current_scene
	return get_tree().root


func _build_interceptor() -> void:
	if _built:
		return
	_built = true
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	floor_stop_on_slope = false
	_create_materials()
	_visual_root = Node3D.new()
	_visual_root.name = "RangeInterceptorVisual"
	add_child(_visual_root)

	# A narrow forked dart distinguishes this range defender from the hero's
	# broad Torrent arrowhead. Twin forward prongs frame a warm amber cockpit.
	# The bow rolls up from a small rounded tip into the cockpit shoulder.
	# Closely spaced nose stations form the silhouette and carry the highlight
	# around its end; the full-height vertical cap is no longer the bow face.
	# The cockpit bed and all aft mounting stations retain their authored shape.
	_pressure_body(_visual_root, "CentralKeel", Vector3(0, 0.18, 0.1), [
		Vector4(-3.6, 0.025, 0.035, -0.06), Vector4(-3.58, 0.09, 0.11, -0.06),
		Vector4(-3.52, 0.165, 0.19, -0.055), Vector4(-3.4, 0.26, 0.28, -0.045),
		Vector4(-3.22, 0.38, 0.37, -0.03), Vector4(-3.0, 0.51, 0.44, -0.015),
		Vector4(-2.72, 0.65, 0.487, -0.008), Vector4(-2.4, 0.776, 0.523, -0.003),
		Vector4(-2.05, 0.87, 0.543, 0), Vector4(-1.65, 0.94, 0.55, 0),
		Vector4(0.7, 1.125, 0.575, 0),
		Vector4(2.65, 1.08, 0.55, 0), Vector4(3.6, 0.84, 0.39, -0.08),
	], _materials.ivory)
	_wedge(_visual_root, "DarkUnderkeel", Vector3(0.0, -0.45, 0.7), Vector3(1.55, 0.48, 5.8), _materials.deep)
	_build_defender_canopy()
	_pressure_body(_visual_root, "DorsalFrame", Vector3.ZERO, [
		Vector4(0.75, 0.28, 0.11, 1.05), Vector4(1.15, 0.4, 0.18, 0.99),
		Vector4(1.7, 0.34, 0.13, 0.91), Vector4(2.5, 0.14, 0.045, 0.755),
	], _materials.frame)
	_pressure_body(_visual_root, "AftCrossbar", Vector3(0, 0.05, 2.55), [
		Vector4(-0.6, 2.85, 0.13, 0), Vector4(-0.34, 3.5, 0.25, 0),
		Vector4(0.3, 3.65, 0.25, 0), Vector4(0.6, 3.15, 0.13, 0),
	], _materials.shade)
	_box(_visual_root, "AftCyanBand", Vector3(0.0, 0.36, 2.4), Vector3(6.5, 0.055, 0.24), _materials.cyan)
	var symmetric_box_meshes: Dictionary = {}
	for spec in SYMMETRIC_HULL_BOX_SPECS:
		var material := _materials.get(String(StringName(spec["material_key"]))) as Material
		var family_name := StringName(spec["name"])
		if family_name == &"OuterVane" or family_name == &"VaneTip":
			symmetric_box_meshes[family_name] = _defender_vane_mesh(family_name == &"VaneTip", material)
		else:
			symmetric_box_meshes[family_name] = _make_box_mesh(spec["size"], material)
	_weapon_telegraph_mesh = SphereMesh.new()
	_weapon_telegraph_mesh.radius = WEAPON_TELEGRAPH_RADIUS
	_weapon_telegraph_mesh.height = WEAPON_TELEGRAPH_RADIUS * 2.0
	_weapon_telegraph_mesh.radial_segments = WEAPON_TELEGRAPH_BUDGETED_RADIAL_SEGMENTS
	_weapon_telegraph_mesh.rings = WEAPON_TELEGRAPH_BUDGETED_RINGS
	_weapon_telegraph_mesh.material = _materials.amber_emissive
	_add_gun_housing_batch(_visual_root)
	if _weapon_heat_vents_enabled:
		_heat_vent_batch = _add_heat_vent_batch(_visual_root)
	_add_charge_lens_batch(_visual_root)
	_add_range_engine_pod_batch(_visual_root)

	# Both engines share manufactured nozzle meshes; the only emissive exhaust
	# remains the existing damage-controlled plume, so dormant throats stay dark.
	var exhaust_collar := _defender_exhaust_profile([
		Vector2(3.63, 0.575), Vector2(3.67, 0.625),
		Vector2(3.75, 0.625), Vector2(3.79, 0.585),
		Vector2(3.99, 0.585), Vector2(4.03, 0.625),
		Vector2(4.10, 0.625), Vector2(4.15, 0.58),
		Vector2(4.15, 0.475), Vector2(4.105, 0.445),
	], _materials.shade)
	var exhaust_throat := _defender_exhaust_profile([
		Vector2(4.105, 0.445), Vector2(3.96, 0.405),
		Vector2(3.86, 0.30), Vector2(3.84, 0.28), Vector2(3.84, 0.0),
	], _materials.deep)
	var forward_prong_mesh: Mesh
	for side_index in 2:
		var side := -1.0 if side_index == 0 else 1.0
		forward_prong_mesh = _add_shared_forward_prong(
			_visual_root, side_index, forward_prong_mesh
		)
		for spec in SYMMETRIC_HULL_BOX_SPECS:
			var family_name := StringName(spec["name"])
			_box_from_mesh(
				_visual_root,
				String(family_name),
				(spec["positions"] as Array)[side_index],
				symmetric_box_meshes[family_name] as ArrayMesh,
				(spec["rotations"] as Array)[side_index]
			)
		var lens := _sphere(
			_visual_root,
			"WeaponTelegraph",
			Vector3(side * 2.65, -0.08, -4.98),
			WEAPON_TELEGRAPH_RADIUS,
			_materials.amber_emissive,
			_weapon_telegraph_mesh
		)
		_warning_lenses.append(lens)

		for part in [["EngineCollar", exhaust_collar], ["EngineCore", exhaust_throat]]:
			var nozzle := MeshInstance3D.new()
			nozzle.name = part[0]
			nozzle.mesh = part[1]
			nozzle.position = Vector3(side * 2.67, 0.05, 0)
			_visual_root.add_child(nozzle)
		var plume := _exhaust_plume(_visual_root, "EnginePlume", Vector3(side * 2.67, 0.05, 4.42), 0.24, 0.78, _materials.engine, Vector3(90.0, 0.0, 0.0))
		_engine_glows.append(plume)
		var engine_light := OmniLight3D.new()
		engine_light.name = "EngineLight"
		engine_light.position = Vector3(side * 2.67, 0.05, 4.08)
		engine_light.light_color = ENGINE_BLUE
		engine_light.light_energy = 0.0
		engine_light.omni_range = 5.5
		engine_light.shadow_enabled = false
		_visual_root.add_child(engine_light)
		_engine_lights.append(engine_light)

	_muzzle_port = Marker3D.new()
	_muzzle_port.name = "PortMuzzle"
	_muzzle_port.position = Vector3(-2.65, -0.08, -5.03)
	add_child(_muzzle_port)
	_muzzle_starboard = Marker3D.new()
	_muzzle_starboard.name = "StarboardMuzzle"
	_muzzle_starboard.position = Vector3(2.65, -0.08, -5.03)
	add_child(_muzzle_starboard)
	_warning_light = OmniLight3D.new()
	_warning_light.name = "WeaponChargeLight"
	_warning_light.position = Vector3(0.0, -0.08, -4.75)
	_warning_light.light_color = SIGNAL_AMBER
	_warning_light.light_energy = 0.0
	_warning_light.omni_range = 7.0
	_warning_light.shadow_enabled = false
	add_child(_warning_light)

	_build_range_fittings()
	# Registry ink sits on the outer prong flanks; service labels identify the engine lids.
	for side in [-1.0, 1.0]:
		ShipSurfaceDetail.mark_surface(_visual_root, "RangeRegistry", "range",
			Vector3(side * 3.1365, -0.02, -0.6), Vector2(1.3, 0.65), Vector3(side, 0, -0.03948), Vector3.UP)
		var service_mark := ShipSurfaceDetail.mark_surface(_visual_root, "EngineService", "service",
			Vector3(side * 2.67, 0.755, 2.8), Vector2(1.0, 0.5), Vector3.UP, Vector3(side, 0, 0))
		service_mark.modulate = Color(0.3, 0.3, 0.3, 1.0)
	_build_collision()
	_build_damage_effects()


## Defender-only formed glazing: an arched section rises from the perimeter
## seal, with a low windscreen and a narrowing rear crown under the spine.
func _build_defender_canopy() -> void:
	var sections := [
		Vector4(-1.75, 0.12, 0.035, 0.81), Vector4(-1.47, 0.36, 0.17, 0.85),
		Vector4(-1.0, 0.6, 0.38, 0.88), Vector4(-0.3, 0.685, 0.5, 0.89),
		Vector4(0.42, 0.63, 0.46, 0.895), Vector4(0.9, 0.47, 0.32, 0.9),
		Vector4(1.2, 0.2, 0.08, 0.905),
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_materials.glass)
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var origin := Vector3(0.0, 0.93, -0.35)
	for index in sections.size():
		var section: Vector4 = sections[index]
		var previous: Vector4 = sections[maxi(0, index - 1)]
		var next: Vector4 = sections[mini(sections.size() - 1, index + 1)]
		var slope := (next - previous) / (next.x - previous.x)
		var ring := PackedVector3Array()
		var ring_normals := PackedVector3Array()
		for step in 25:
			var angle := PI * float(step) / 24.0
			var around := Vector3(-sin(angle) * section.y, cos(angle) * section.z, 0)
			var along := Vector3(cos(angle) * slope.y, sin(angle) * slope.z + slope.w, 1)
			ring.append(Vector3(cos(angle) * section.y, section.w + sin(angle) * section.z, section.x) - origin)
			ring_normals.append(around.cross(along).normalized())
		rings.append(ring)
		normals.append(ring_normals)
	for index in rings.size() - 1:
		for step in 24:
			for address: Vector2i in [Vector2i(index, step), Vector2i(index + 1, step), Vector2i(index + 1, step + 1), Vector2i(index, step), Vector2i(index + 1, step + 1), Vector2i(index, step + 1)]:
				surface.set_normal(normals[address.x][address.y])
				surface.set_uv(Vector2(float(address.y) / 24.0, sections[address.x].x))
				surface.add_vertex(rings[address.x][address.y])
		_emit_armour_triangle(surface, rings[index][0], rings[index + 1][0], rings[index + 1][-1])
		_emit_armour_triangle(surface, rings[index][0], rings[index + 1][-1], rings[index][-1])
	for step in range(1, 24):
		_emit_armour_triangle(surface, rings[0][0], rings[0][step + 1], rings[0][step])
		_emit_armour_triangle(surface, rings[-1][0], rings[-1][step], rings[-1][step + 1])
	surface.generate_tangents()
	_box_from_mesh(_visual_root, "AmberCanopy", origin, surface.commit())


## Swept fin sections share a rolled thickness profile. The amber cap follows
## the same leading/trailing sweep, overlapping the upper shell like a fitted
## edge guard. Its local origin is lifted to its own mounting node; both sides
## retain positive-scale shared meshes and the original fin root transforms.
func _defender_vane_mesh(tip: bool, material: Material) -> ArrayMesh:
	var recipe := [&"RangeOpponent.defender_vane", tip]
	var kept := ShipMeshRecipes.find(recipe)
	if kept.is_empty():
		kept = ShipMeshRecipes.keep(recipe, _defender_vane_arrays(tip, material))
	return ShipMeshRecipes.mesh(kept, material)


## `material` only names the intermediate pressure stock; it never reaches a vertex.
func _defender_vane_arrays(tip: bool, material: Material) -> Array:
	var sections: Array = [
		Vector4(-0.75, 0.95, 0.07, 0), Vector4(-0.62, 1.25, 0.13, 0),
		Vector4(-0.3, 1.12, 0.13, 0), Vector4(0.3, 0.78, 0.12, 0),
		Vector4(0.55, 0.63, 0.115, 0), Vector4(0.75, 0.525, 0.095, 0),
	]
	if tip:
		sections = [
			Vector4(0.55, 0.642, 0.122, 0), Vector4(0.58, 0.625, 0.132, 0),
			Vector4(0.74, 0.541, 0.11, 0), Vector4(0.78, 0.52, 0.09, 0),
		]
	var arrays := _pressure_mesh(sections, material).surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for index in vertices.size():
		var point := vertices[index]
		vertices[index] = Vector3(point.y, point.z - (0.665 if tip else 0.0), point.x + 0.12 * (point.z + 0.75))
		var normal := normals[index]
		normals[index] = Vector3(normal.y, normal.z - 0.12 * normal.x, normal.x).normalized()
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	# The axis permutation is a proper rotation; winding remains outward.
	arrays[Mesh.ARRAY_TANGENT] = null
	var formed := ArrayMesh.new()
	formed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var surface := SurfaceTool.new()
	surface.create_from(formed, 0)
	surface.generate_tangents()
	return surface.commit_to_arrays()


func _add_shared_forward_prong(
	parent: Node3D,
	side_index: int,
	shared_mesh: Mesh
	) -> Mesh:
	if side_index == 0:
		# A broad mounting shoulder narrows into a rounded load-bearing spar.
		# The flat crown stays at the existing cyan inlay's bedding height, while
		# the curved flanks carry the change in section down to the gun socket.
		# The small forward neck ends behind the muzzle cavity back wall;
		# no ivory stock projects into the open charge-emitter recess.
		return _pressure_body(parent, "ForwardProng", FORWARD_PRONG_POSITIONS[0], [
			Vector4(-3.94, 0.12, 0.12, 0),
			Vector4(-3.72, 0.16, 0.16, 0),
			Vector4(-3.35, 0.20, 0.20, 0),
			Vector4(-3.05, 0.38, 0.345, 0),
			Vector4(-2.65, 0.43, 0.36, 0),
			Vector4(-1.8, 0.455, 0.36, 0),
			Vector4(0.30, 0.48, 0.36, 0),
			Vector4(1.25, 0.53, 0.36, 0),
			Vector4(2.1, 0.585, 0.36, 0),
			Vector4(2.7, 0.59, 0.36, 0),
			Vector4(3.35, 0.565, 0.34, 0),
			Vector4(4.175, 0.47, 0.285, 0),
		], _materials.ivory).mesh
	var starboard := MeshInstance3D.new()
	starboard.name = "ForwardProng"
	starboard.position = FORWARD_PRONG_POSITIONS[1]
	starboard.rotation.z = PI
	starboard.mesh = shared_mesh
	parent.add_child(starboard)
	return shared_mesh


func _add_gun_housing_batch(parent: Node3D) -> MultiMeshInstance3D:
	# One tapered shroud carries the shoulder into a small machined muzzle lip,
	# without the former narrow waist between two bulky cylindrical collars.
	# The bore clears the unchanged suppression telegraph at its pulse peak:
	# .16 * (.8 + 1.45 * .55) * 1.42 = .362952, inside the .37-radius bore
	# even at its 28-sided inscribed radius. Keep the original local Y axis,
	# front plane, fixed lens and authoritative weapon-marker transforms.
	var profile: Array[Vector2] = [
		Vector2(-0.25, 0.0), Vector2(-0.25, 0.37), Vector2(-0.64, 0.37),
		Vector2(-0.66, 0.385), Vector2(-0.66, 0.40),
		Vector2(-0.60, 0.415), Vector2(0.25, 0.44),
		Vector2(0.40, 0.44), Vector2(0.50, 0.36),
		Vector2(0.50, 0.0),
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_materials.frame)
	var profile_distance := 0.0
	for edge in profile.size() - 1:
		var edge_length := profile[edge].distance_to(profile[edge + 1])
		var slope := (profile[edge + 1] - profile[edge]).normalized()
		var corners: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]
		if is_zero_approx(profile[edge].y):
			corners = corners.slice(0, 3)
		elif is_zero_approx(profile[edge + 1].y):
			corners = corners.slice(3)
		for segment in 28:
			for address: Vector2i in corners:
				var ring := profile[edge + address.x]
				var angle := TAU * float(segment + address.y) / 28.0
				var radial := Vector3(cos(angle), 0, sin(angle))
				surface.set_normal(radial * slope.x + Vector3(0, -slope.y, 0))
				if is_zero_approx(profile[edge].y) or is_zero_approx(profile[edge + 1].y):
					surface.set_uv(Vector2(radial.x, radial.z) * ring.y + Vector2(0.5, 0.5))
				else:
					surface.set_uv(Vector2(float(segment + address.y) / 28.0,
						profile_distance + edge_length * float(address.x)))
				surface.add_vertex(radial * ring.y + Vector3(0, ring.x, 0))
		profile_distance += edge_length
	surface.generate_tangents()
	var mesh := surface.commit()
	var rotation_basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0))
	var transforms: Array[Transform3D] = []
	var bounds := AABB()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = GUN_HOUSING_COPY_COUNT
	multi.visible_instance_count = -1
	for index in GUN_HOUSING_COPY_COUNT:
		var authored_transform := Transform3D(rotation_basis, GUN_HOUSING_POSITIONS[index])
		transforms.append(authored_transform)
		multi.set_instance_transform(index, authored_transform)
		var instance_bounds := (authored_transform * mesh.get_aabb()).abs()
		bounds = instance_bounds if index == 0 else bounds.merge(instance_bounds)
	multi.custom_aabb = bounds
	var batch := MultiMeshInstance3D.new()
	batch.name = "GunHousingBatch"
	batch.multimesh = multi
	batch.layers = 1
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	batch.set_meta(&"presentation_only", true)
	batch.set_meta(&"authored_visual_names", PackedStringArray(GUN_HOUSING_NAMES))
	batch.set_meta(&"authored_instance_transforms", transforms.duplicate())
	parent.add_child(batch)
	return batch


func _add_charge_lens_batch(parent: Node3D) -> MultiMeshInstance3D:
	var mesh := StationSurfaceKit.chamfered_cylinder_mesh_cached(
		0.18, 0.18, 0.12, 28, _chamfered_cylinder_cache,
		ShipSurfaceDetail.CYLINDER_WALL_RINGS, true, true, _materials.amber_emissive
	)
	var rotation_basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0))
	var transforms: Array[Transform3D] = []
	var bounds := AABB()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = CHARGE_LENS_COPY_COUNT
	multi.visible_instance_count = -1
	for index in CHARGE_LENS_COPY_COUNT:
		var authored_transform := Transform3D(rotation_basis, CHARGE_LENS_POSITIONS[index])
		transforms.append(authored_transform)
		multi.set_instance_transform(index, authored_transform)
		var instance_bounds := (authored_transform * mesh.get_aabb()).abs()
		bounds = instance_bounds if index == 0 else bounds.merge(instance_bounds)
	multi.custom_aabb = bounds
	var batch := MultiMeshInstance3D.new()
	batch.name = "ChargeLensBatch"
	batch.multimesh = multi
	batch.layers = 1
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	batch.set_meta(&"presentation_only", true)
	batch.set_meta(&"authored_visual_names", PackedStringArray(CHARGE_LENS_NAMES))
	batch.set_meta(&"authored_instance_transforms", transforms.duplicate())
	parent.add_child(batch)
	return batch


## Defender-only lathed nozzle. Each axial profile edge owns its normal, keeping
## machined shoulders crisp while smoothing all 48 segments around the bore.
## The profile runs aft along the outside, then forward into the open throat.
func _defender_exhaust_profile(profile: Array, material: Material) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for edge in profile.size() - 1:
		var first: Vector2 = profile[edge]
		var last: Vector2 = profile[edge + 1]
		var slope := (last - first).normalized()
		for segment in 48:
			for address: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var ring: Vector2 = first if address.x == 0 else last
				var angle := TAU * float(segment + address.y) / 48.0
				var radial := Vector3(cos(angle), sin(angle), 0)
				surface.set_normal(radial * slope.x + Vector3(0, 0, -slope.y))
				surface.set_uv(Vector2(float(segment + address.y) / 48.0, ring.x))
				surface.add_vertex(radial * ring.y + Vector3(0, 0, ring.x))
	return surface.commit()


func _add_range_engine_pod_batch(parent: Node3D) -> MultiMeshInstance3D:
	var mesh := StationSurfaceKit.chamfered_cylinder_mesh_cached(
		0.58, 0.58, 1.45, 28, _chamfered_cylinder_cache,
		ShipSurfaceDetail.CYLINDER_WALL_RINGS, true, true, _materials.frame
	)
	var rotation_basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0))
	var transforms: Array[Transform3D] = []
	var bounds := AABB()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = RANGE_ENGINE_POD_COPY_COUNT
	multi.visible_instance_count = -1
	for index in RANGE_ENGINE_POD_COPY_COUNT:
		var authored_transform := Transform3D(rotation_basis, RANGE_ENGINE_POD_POSITIONS[index])
		transforms.append(authored_transform)
		multi.set_instance_transform(index, authored_transform)
		var instance_bounds := (authored_transform * mesh.get_aabb()).abs()
		bounds = instance_bounds if index == 0 else bounds.merge(instance_bounds)
	multi.custom_aabb = bounds
	var batch := MultiMeshInstance3D.new()
	batch.name = "RangeEnginePodBatch"
	batch.multimesh = multi
	batch.layers = 1
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	batch.set_meta(&"presentation_only", true)
	batch.set_meta(&"authored_visual_names", PackedStringArray(RANGE_ENGINE_POD_NAMES))
	batch.set_meta(&"authored_instance_transforms", transforms.duplicate())
	parent.add_child(batch)
	return batch


func _build_collision() -> void:
	var keel_collision := CollisionShape3D.new()
	keel_collision.name = "KeelCollision"
	keel_collision.position = Vector3(0.0, 0.05, 0.2)
	var keel_shape := BoxShape3D.new()
	keel_shape.size = Vector3(2.2, 1.4, 7.2)
	keel_collision.shape = keel_shape
	add_child(keel_collision)
	var cockpit_collision := CollisionShape3D.new()
	cockpit_collision.name = "CockpitCollision"
	cockpit_collision.position = Vector3(0.0, 0.58, -0.35)
	var cockpit_shape := BoxShape3D.new()
	cockpit_shape.size = Vector3(1.7, 1.65, 3.0)
	cockpit_collision.shape = cockpit_shape
	add_child(cockpit_collision)
	var crossbar_collision := CollisionShape3D.new()
	crossbar_collision.name = "AftCrossbarCollision"
	crossbar_collision.position = Vector3(0.0, 0.2, 2.55)
	var crossbar_shape := BoxShape3D.new()
	crossbar_shape.size = Vector3(7.35, 0.85, 1.3)
	crossbar_collision.shape = crossbar_shape
	add_child(crossbar_collision)
	for side in [-1.0, 1.0]:
		var prong_collision := CollisionShape3D.new()
		prong_collision.name = "PortProngCollision" if side < 0.0 else "StarboardProngCollision"
		prong_collision.position = Vector3(side * 2.65, -0.02, -0.55)
		var prong_shape := BoxShape3D.new()
		prong_shape.size = Vector3(1.28, 0.92, 9.25)
		prong_collision.shape = prong_shape
		add_child(prong_collision)
		var vane_collision := CollisionShape3D.new()
		vane_collision.name = "PortVaneCollision" if side < 0.0 else "StarboardVaneCollision"
		vane_collision.position = Vector3(side * 3.65, 0.7, 1.95)
		var vane_shape := BoxShape3D.new()
		vane_shape.size = Vector3(0.42, 1.65, 2.55)
		vane_collision.shape = vane_shape
		add_child(vane_collision)


func _build_damage_effects() -> void:
	_ensure_particle_meshes()
	_damage_sparks = _make_spark_particles(18, 0.7, 4.4)
	_damage_sparks.name = "DamageSparks"
	_damage_sparks.position = Vector3(-1.2, 0.45, 1.8)
	_damage_sparks.one_shot = false
	_damage_sparks.emitting = false
	_damage_sparks.visible = false
	add_child(_damage_sparks)
	_damage_smoke = _make_smoke_particles(false)
	_damage_smoke.name = "EngineSmoke"
	_damage_smoke.position = Vector3(-2.67, 0.15, 3.55)
	_damage_smoke.emitting = false
	_damage_smoke.visible = false
	add_child(_damage_smoke)
	_ensure_weapon_component_damage_presentation()


func _make_spark_particles(count: int, lifetime_value: float, speed: float) -> CPUParticles3D:
	# Persistent emitters in derived hulls use this factory before base setup.
	_ensure_particle_meshes()
	var particles := CPUParticles3D.new()
	particles.amount = count
	particles.lifetime = lifetime_value
	particles.one_shot = true
	particles.explosiveness = 0.92
	particles.randomness = 0.52
	particles.local_coords = false
	particles.direction = Vector3(0.0, 0.1, 1.0)
	particles.spread = 180.0
	particles.gravity = Vector3.ZERO
	particles.initial_velocity_min = speed * 0.55
	particles.initial_velocity_max = speed
	particles.scale_amount_min = 0.35
	particles.scale_amount_max = 1.0
	particles.mesh = _spark_particle_mesh
	return particles


func _make_smoke_particles(one_shot_value: bool) -> CPUParticles3D:
	# Derived hulls can build their persistent emitters before the base hull's
	# particle-mesh setup. Bind the retained smoke mesh in either build order.
	_ensure_particle_meshes()
	var particles := CPUParticles3D.new()
	particles.amount = 16
	particles.lifetime = 1.45
	particles.one_shot = one_shot_value
	particles.explosiveness = 0.18 if not one_shot_value else 0.88
	particles.randomness = 0.7
	particles.local_coords = false
	particles.direction = Vector3(0.0, 0.3, 1.0)
	particles.spread = 42.0
	particles.gravity = Vector3(0.0, 0.28, 0.0)
	particles.initial_velocity_min = 0.4
	particles.initial_velocity_max = 1.8
	particles.scale_amount_min = 0.35
	particles.scale_amount_max = 1.25
	particles.mesh = _smoke_particle_mesh
	return particles


func _ensure_particle_meshes() -> void:
	if _spark_particle_mesh == null:
		_spark_particle_mesh = BoxMesh.new()
		_spark_particle_mesh.size = Vector3(0.035, 0.035, 0.42)
		_spark_particle_mesh.material = _materials.spark
	if _smoke_particle_mesh == null:
		_smoke_particle_mesh = QuadMesh.new()
		_smoke_particle_mesh.size = Vector2(0.85, 0.85)
		_smoke_particle_mesh.material = _materials.smoke


func _create_materials() -> void:
	_materials.ivory = _material(HULL_IVORY, 0.1, 0.6)
	_materials.shade = _material(HULL_SHADE, 0.1, 0.62)
	_materials.frame = _material(FRAME_DARK, 0.65, 0.43)
	_materials.deep = _material(FRAME_DEEP, 0.15, 0.63)
	_materials.cyan = _material(KETH_CYAN, 0.1, 0.58)
	_materials.amber = _material(SIGNAL_AMBER, 0.1, 0.6)
	_materials.amber_emissive = _material(SIGNAL_AMBER, 0.14, 0.24, SIGNAL_AMBER, 2.3)
	_materials.engine = _material(ENGINE_BLUE, 0.08, 0.2, ENGINE_BLUE, 2.8)
	_materials.spark = _material(DAMAGE_ORANGE, 0.08, 0.2, DAMAGE_ORANGE, 4.2)
	if _weapon_heat_vents_enabled:
		# Starts cold: a defender that never fires never lights its vents.
		_materials.heat_vent = _material(HULL_SHADE, 0.2, 0.42, VENT_HOT, 0.0001)
		_materials.heat_vent.emission_energy_multiplier = 0.0
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("312e28")
	glass.metallic = 0.15
	glass.roughness = 0.19
	glass.clearcoat_enabled = true
	glass.clearcoat = 0.85
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.emission_enabled = false
	glass.emission = Color("9b4e18")
	glass.emission_energy_multiplier = 0.85
	_materials.glass = glass
	var smoke := StandardMaterial3D.new()
	smoke.albedo_color = SMOKE_DARK
	# Fade the shared damage/destruction billboard to transparent before its
	# boundary; uniform alpha alone reveals every smoke particle as a square.
	smoke.albedo_texture = preload("res://assets/effects/smoke_alpha.tres")
	smoke.roughness = 1.0
	smoke.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_materials.smoke = smoke


func _material(color: Color, metallic: float, roughness: float, emission := Color.BLACK, energy := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if energy == 0.0 and metallic <= 0.3:
		ShipSurfaceDetail.bind_manufactured_paint(material)
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = energy
	return material


func _make_box_mesh(size: Vector3, material: Material) -> ArrayMesh:
	var mesh := _armour_mesh(size, material)
	mesh.set_meta(&"stock_size", size)
	return mesh


func _box_from_mesh(
	parent: Node3D,
	node_name: String,
	position_value: Vector3,
	mesh: Mesh,
	rotation_value := Vector3.ZERO
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = position_value
	instance.rotation = rotation_value
	instance.mesh = mesh
	parent.add_child(instance)
	return instance


func _box(parent: Node3D, node_name: String, position_value: Vector3, size: Vector3, material: Material, rotation_value := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = position_value
	instance.rotation = rotation_value
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	instance.mesh = _armour_mesh(size, material) if node_name in ["HullBody", "AftCrossbar", "Keelplate", "SpineFairing", "SpineTrunk", "VentralKeel", "DorsalFrame"] else mesh
	parent.add_child(instance)
	return instance


func _cylinder(parent: Node3D, node_name: String, position_value: Vector3, radius: float, height: float, material: Material, rotation_degrees_value := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = position_value
	instance.rotation_degrees = rotation_degrees_value
	# Chamfered rims at the radial segmentation each radius earns, capped at the
	# opponent's authored 28. Inherited by `StandoffPicketOpponent`,
	# `FlankingSkirmisherOpponent` and `CourierRunnerOpponent`.
	# `ShipGeometryBudget.tube_segments` answers from the part's own radius
	# against the tube floor `TorusGeometryBudget` already uses for a torus
	# cross-section, so a 4 cm grip mount stops paying for a 40 cm engine can's
	# tessellation. Outer radius and overall height are unchanged — the count is
	# snapped to a multiple of four so the four lateral extrema stay on real
	# vertices — and the encounter's collision bodies are authored separately.
	# Wall subdivision: see `ShipSurfaceDetail.CYLINDER_WALL_RINGS`.
	instance.mesh = StationSurfaceKit.chamfered_cylinder_mesh_cached(
		radius, radius, height,
		ShipGeometryBudget.tube_segments(radius, OPPONENT_CYLINDER_SEGMENTS),
		_chamfered_cylinder_cache,
		ShipSurfaceDetail.CYLINDER_WALL_RINGS, true, true, material
	)
	parent.add_child(instance)
	return instance


func _sphere(
	parent: Node3D,
	node_name: String,
	position_value: Vector3,
	radius: float,
	material: Material,
	shared_mesh: SphereMesh = null
	) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = position_value
	var mesh := shared_mesh
	if mesh == null:
		mesh = SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		# Lenses, beacons and bead fittings run from 6 cm to 20 cm across and
		# were all authored at the same 24x12. The shared sphere rule scales
		# that to the bead's own radius at the opponent's declared flight-only
		# approach, floored at the twelve-meridian recipe, and never above the
		# authored pair.
		var plan := StationSurfaceKit.sphere_tessellation_for(
			radius, OPPONENT_NEAREST_VIEW_METRES,
			OPPONENT_SPHERE_RADIAL_SEGMENTS, OPPONENT_SPHERE_RINGS
		)
		mesh.radial_segments = plan.x
		mesh.rings = plan.y
		mesh.material = material
	instance.mesh = mesh
	parent.add_child(instance)
	return instance


## Creates a crisp, tapered prism with its point toward local negative Z.
func _wedge(parent: Node3D, node_name: String, position_value: Vector3, size: Vector3, material: Material, skew := 0.0) -> MeshInstance3D:
	if node_name not in ["RearCrossDirectionVane", "RouteIntentHead"]:
		var shell := MeshInstance3D.new()
		shell.name = node_name
		shell.position = position_value
		shell.mesh = _armour_mesh(size, material, 0.08, skew)
		parent.add_child(shell)
		return shell
	var half_width := size.x * 0.5
	var half_height := size.y * 0.5
	var half_length := size.z * 0.5
	var nose_x := skew * size.z
	var vertices := PackedVector3Array([
		Vector3(nose_x, -half_height, -half_length),
		Vector3(-half_width, -half_height, half_length),
		Vector3(half_width, -half_height, half_length),
		Vector3(nose_x, half_height, -half_length),
		Vector3(-half_width, half_height, half_length),
		Vector3(half_width, half_height, half_length),
	])
	var indices := PackedInt32Array([
		0, 2, 1,
		3, 4, 5,
		0, 3, 5, 0, 5, 2,
		0, 1, 4, 0, 4, 3,
		1, 2, 5, 1, 5, 4,
	])
	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface_tool.set_material(material)
	for index in indices:
		surface_tool.add_vertex(vertices[index])
	surface_tool.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = position_value
	instance.mesh = surface_tool.commit()
	parent.add_child(instance)
	return instance


## Authored sections are (longitudinal position, half width, half height,
## vertical centre). Broad formed shoulders join the pressure body to its
## machinery; this helper never changes collision or presentation anchors.
## Identical bilateral recipes reuse immutable mesh resources before batching.
func _pressure_body(parent: Node3D, node_name: String, origin: Vector3, sections: Array, material: Material) -> MeshInstance3D:
	return _box_from_mesh(parent, node_name, origin, _pressure_mesh(sections, material))


func _pressure_mesh(sections: Array, material: Material) -> ArrayMesh:
	var key := str(sections) + ":" + str(material.get_instance_id())
	if _pressure_shell_meshes.has(key):
		return _pressure_shell_meshes[key] as ArrayMesh
	# The arrays depend on the sections alone, so every craft that lofts the same
	# stations shares them; the mesh and its per-craft cache entry stay its own.
	var recipe := [&"RangeOpponent.pressure", sections]
	var arrays := ShipMeshRecipes.find(recipe)
	if arrays.is_empty():
		arrays = ShipMeshRecipes.keep(recipe, _pressure_arrays(sections))
	var mesh := ShipMeshRecipes.mesh(arrays, material)
	_pressure_shell_meshes[key] = mesh
	return mesh


func _pressure_arrays(sections: Array) -> Array:
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var profile := PackedVector2Array()
	var tangents := PackedVector2Array()
	# Elliptical shoulders meet the original mounting flats tangentially. Each
	# quarter uses eight real segments so the silhouette also follows the curve.
	# The four long straight spans retain x = +/-1 and y = +/-1 exactly.
	#
	# Deliberately left at eight. `ShipGeometryBudget.arc_segments` answers eight
	# for every shell on these four craft — a quarter turn gets a quarter of the
	# 32-segment floor the project rendered and accepted for a closed circle, and
	# that floor binds at every shoulder radius here — so budgeting this sweep
	# would be a no-op dressed up as a rule.
	for corner in 4:
		var centre := Vector2(0.64 if corner < 2 else -0.64, 0.48 if corner in [0, 3] else -0.48)
		for step in 9:
			var angle := PI * 0.5 - (float(corner) + float(step) / 8.0) * PI * 0.5
			profile.append(centre + Vector2(0.36 * cos(angle), 0.52 * sin(angle)))
			tangents.append(Vector2(0.36 * sin(angle), -0.52 * cos(angle)))
	# Keep coating coordinates in metres. Use one reference perimeter throughout
	# the shell so tapering stations cannot make the finish drift along its axis.
	var reference_size := Vector2.ZERO
	for section: Vector4 in sections:
		reference_size = reference_size.max(Vector2(section.y, section.z))
	var arc_distances := PackedFloat32Array([0.0])
	for j in profile.size():
		var span := (profile[(j + 1) % profile.size()] - profile[j]) * reference_size
		arc_distances.append(arc_distances[-1] + span.length())
	for r in sections.size():
		var section: Vector4 = sections[r]
		var previous: Vector4 = sections[maxi(0, r - 1)]
		var next: Vector4 = sections[mini(sections.size() - 1, r + 1)]
		var slope := (next - previous) / (next.x - previous.x)
		var ring := PackedVector3Array()
		var ring_normals := PackedVector3Array()
		for j in profile.size():
			var point := profile[j]
			ring.append(Vector3(point.x * section.y, point.y * section.z + section.w, section.x))
			var around := Vector3(tangents[j].x * section.y, tangents[j].y * section.z, 0)
			var along := Vector3(point.x * slope.y, point.y * slope.z + slope.w, 1)
			# Shared analytic side normals remove triangle diagonals and continue
			# through authored stations. End caps still have crisp planar normals.
			ring_normals.append(along.cross(around).normalized())
		rings.append(ring)
		normals.append(ring_normals)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rings.size() - 1:
		for j in profile.size():
			var k := (j + 1) % profile.size()
			# Clockwise fronts, matching the armour emitter; the pressure skin
			# alone interpolates vertex normals across each formed shoulder.
			for address: Vector2i in [Vector2i(r, j), Vector2i(r + 1, k), Vector2i(r + 1, j), Vector2i(r, j), Vector2i(r, k), Vector2i(r + 1, k)]:
				var point := rings[address.x][address.y]
				var normal := normals[address.x][address.y]
				surface.set_normal(normal)
				# A continuous wrap avoids projection switches across the shoulder.
				var around_index := profile.size() if address.y == 0 and j == profile.size() - 1 else address.y
				surface.set_uv(Vector2(arc_distances[around_index], point.z))
				surface.add_vertex(point)
	for j in range(1, profile.size() - 1):
		_emit_armour_triangle(surface, rings[0][0], rings[0][j], rings[0][j + 1])
		_emit_armour_triangle(surface, rings[-1][0], rings[-1][j + 1], rings[-1][j])
	surface.generate_tangents()
	return surface.commit_to_arrays()


## Flat armour facets with a narrow edge break. Cross sections retain broad
## planar faces: no smooth loft normals or ballooned corners. Collision remains
## authored by the separate hull builders. UVs carry only fine coating grain.
func _armour_mesh(size: Vector3, material: Material, nose_width := 0.88, skew := 0.0) -> ArrayMesh:
	var recipe := [&"RangeOpponent.armour", size, nose_width, skew]
	var arrays := ShipMeshRecipes.find(recipe)
	if arrays.is_empty():
		arrays = ShipMeshRecipes.keep(recipe, _armour_arrays(size, nose_width, skew))
	return ShipMeshRecipes.mesh(arrays, material)


func _armour_arrays(size: Vector3, nose_width: float, skew: float) -> Array:
	var stations := [Vector3(-0.5, nose_width, 0.7), Vector3(-0.38, 0.96 if nose_width > 0.5 else 0.34, 1.0), Vector3(0.32, 1.0, 1.0), Vector3(0.5, 0.88, 0.76)]
	var rings: Array[PackedVector3Array] = []
	for station: Vector3 in stations:
		var w := size.x * 0.5 * station.y
		var h := size.y * 0.5 * station.z
		var bevel_x := minf(w * 0.22, size.y * 0.18)
		var bevel_y := h * 0.3
		var offset := skew * size.z * maxf(0.0, -station.x * 2.0)
		var ring := PackedVector3Array()
		for point: Vector2 in [Vector2(-w + bevel_x, h), Vector2(w - bevel_x, h), Vector2(w, h-bevel_y), Vector2(w, -h+bevel_y), Vector2(w-bevel_x,-h), Vector2(-w+bevel_x,-h), Vector2(-w,-h+bevel_y), Vector2(-w,h-bevel_y)]:
			ring.append(Vector3(point.x + offset, point.y, station.x * size.z))
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rings.size()-1:
		for j in 8:
			var k := (j+1)%8
			_emit_armour_triangle(surface, rings[r][j], rings[r+1][j], rings[r+1][k])
			_emit_armour_triangle(surface, rings[r][j], rings[r+1][k], rings[r][k])
	for j in range(1,7):
		_emit_armour_triangle(surface, rings[0][0], rings[0][j], rings[0][j+1])
		_emit_armour_triangle(surface, rings[3][0], rings[3][j+1], rings[3][j])
	surface.generate_tangents()
	return surface.commit_to_arrays()


func _emit_armour_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	# Godot uses clockwise fronts; each triangle receives its own planar normal.
	var normal := (b-a).cross(c-a).normalized()
	for point in [a,c,b]:
		surface.set_normal(normal)
		if absf(normal.y) > 0.5:
			surface.set_uv(Vector2(point.x, point.z))
		elif absf(normal.x) > 0.5:
			surface.set_uv(Vector2(point.z, point.y))
		else:
			surface.set_uv(Vector2(point.x, point.y))
		surface.add_vertex(point)


## Recipes are position, dimensions, material index, optional Euler rotation,
## and optional pressure sections (which replace stock dimensions).
## Joining immutable fitted parts keeps this detail to one node/three surfaces.
func _fit_armour(recipes: Array, materials: Array) -> void:
	# The joined surfaces depend on the part recipes and on which material slot
	# each part names, never on the materials themselves, so a second craft with
	# the same fittings reuses the joined arrays instead of rebuilding, uploading
	# and reading back every part.
	var joined_recipe := [&"RangeOpponent.fitted_armour", recipes, materials.size()]
	var joined := ShipMeshRecipes.find(joined_recipe)
	if joined.is_empty():
		for material_index in materials.size():
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			for recipe: Array in recipes:
				if recipe[2] != material_index:
					continue
				var local_basis := Basis.from_euler(recipe[3]) if recipe.size() > 3 else Basis.IDENTITY
				var piece := _pressure_mesh(recipe[4], materials[material_index]) if recipe.size() > 4 else _armour_mesh(recipe[1], materials[material_index])
				surface.append_from(piece, 0, Transform3D(local_basis, recipe[0]))
			joined.append(surface.commit_to_arrays())
		joined = ShipMeshRecipes.keep(joined_recipe, joined)
	var combined := ArrayMesh.new()
	for material_index in materials.size():
		var arrays: Array = joined[material_index]
		# A slot no part names commits nothing, exactly as an empty tool does.
		if arrays[Mesh.ARRAY_VERTEX] == null \
				or (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
			continue
		ShipMeshRecipes.add_surface(combined, arrays, materials[material_index])
	var fittings := MeshInstance3D.new()
	fittings.name = "FittedArmourAndServices"
	fittings.mesh = combined
	_visual_root.add_child(fittings)


func _build_range_fittings() -> void:
	var parts: Array = []
	for side in [-1.0, 1.0]:
		parts.append([Vector3(side * 1.72, 0.05, 1.9), Vector3.ZERO, 0, Vector3(0, side * -0.2, 0), [
			Vector4(-1.65, 0.18, 0.16, 0), Vector4(-0.75, 0.64, 0.37, 0),
			Vector4(0.65, 0.82, 0.45, 0), Vector4(1.35, 0.54, 0.28, -0.04),
		]])
	# The cockpit saddle follows the canopy's tapered footprint and settles
	# directly into the keel shoulders. The dark seal leaves a thin fitted rim.
	parts.append([Vector3.ZERO, Vector3.ZERO, 0, Vector3.ZERO, [
		Vector4(-1.94, 0.18, 0.055, 0.7), Vector4(-1.62, 0.46, 0.085, 0.745),
		Vector4(-1.12, 0.73, 0.105, 0.78), Vector4(-0.3, 0.83, 0.11, 0.79),
		Vector4(0.5, 0.77, 0.105, 0.8), Vector4(1.08, 0.55, 0.095, 0.83),
		Vector4(1.7, 0.36, 0.09, 0.8), Vector4(2.32, 0.17, 0.035, 0.735),
	]])
	parts.append([Vector3.ZERO, Vector3.ZERO, 2, Vector3.ZERO, [
		Vector4(-1.8, 0.16, 0.025, 0.805), Vector4(-1.5, 0.4, 0.035, 0.83),
		Vector4(-1.05, 0.65, 0.035, 0.865), Vector4(-0.3, 0.735, 0.035, 0.875),
		Vector4(0.5, 0.675, 0.035, 0.88), Vector4(1.06, 0.43, 0.035, 0.9),
		Vector4(1.23, 0.23, 0.025, 0.9),
	]])
	for side in [-1.0,1.0]:
		# Stepped shoulder plates, forward intake recess and protective mouth.
		parts.append([Vector3(side*1.02,0.56,1.08),Vector3(0.54,0.16,2.42),0])
		parts.append([Vector3(side*1.62,0.25,2.18),Vector3(1.05,0.36,1.47),2])
		parts.append([Vector3(side*1.62,0.46,2.18),Vector3(1.1,0.09,1.58),0])
		for rib in 5:
			parts.append([Vector3(side*1.62,0.46,1.61+rib*0.25),Vector3(0.82,0.075,0.07),1])
		parts.append([Vector3(side*2.67,0.69,2.81),Vector3(0.72,0.13,1.5),0])
		parts.append([Vector3(side*2.67,-0.62,3.12),Vector3(0.76,0.11,1.35),1])
	# One formed service spine beds into each prong rather than stacking loose
	# square caps above it. Its narrow footprint exposes the cyan inlay as two
	# continuous edge rails; tapered ends run down into the prong top.
	for side in [-1.0,1.0]:
		parts.append([Vector3(side * 2.65, 0, 0), Vector3.ZERO, 1, Vector3.ZERO, [
			Vector4(-3.35, 0.09, 0.035, 0.325), Vector4(-3.04, 0.19, 0.09, 0.385),
			Vector4(-2.75, 0.21, 0.10, 0.39), Vector4(0.65, 0.21, 0.10, 0.39),
			Vector4(0.98, 0.18, 0.075, 0.365), Vector4(1.16, 0.09, 0.03, 0.32),
		]])
		# Two long access lids sit within the housing crown, with a fine dark
		# perimeter and a central service joint instead of a row of raised tiles.
		for z in [-1.99, -0.27]:
			parts.append([Vector3(side * 2.65, 0, z), Vector3.ZERO, 0, Vector3.ZERO, [
				Vector4(-0.79, 0.10, 0.025, 0.458), Vector4(-0.65, 0.165, 0.033, 0.469),
				Vector4(0.65, 0.165, 0.033, 0.469), Vector4(0.79, 0.10, 0.025, 0.458),
			]])
		# The access lid sits inside the tapered fin's broad lower mounting flat.
		# Evaluate every fitting in the fin frame so the narrowed upper chord
		# cannot leave the old rectangular cover hanging beyond its leading edge.
		var vane_rotation := Vector3(0, side * -0.1, side * -0.17)
		var vane_basis := Basis.from_euler(vane_rotation)
		var vane_root := Vector3(side * 3.65, 0.7, 1.95)
		parts.append([vane_root + vane_basis * Vector3(side * 0.127, -0.15, 0.08),
			Vector3(0.025, 0.5, 1.1), 1, vane_rotation])
		parts.append([vane_root + vane_basis * Vector3(side * 0.145, -0.15, 0.08),
			Vector3(0.018, 0.425, 1.02), 2, vane_rotation])
		for local_z in [-0.33, 0.49]:
			parts.append([vane_root + vane_basis * Vector3(side * 0.161, -0.15, local_z),
				Vector3(0.027, 0.2, 0.055), 0, vane_rotation])
		parts.append([Vector3(side*3.51,0.22,2.42),Vector3(0.64,0.35,1.2),1])
	# Aft pressure bulkhead with recessed heat-exchanger slots.
	parts.append([Vector3(0,0.1,3.63),Vector3(1.42,0.62,0.07),2])
	for rib in 5:
		parts.append([Vector3(-0.52+rib*0.26,0.1,3.68),Vector3(0.12,0.47,0.07),1])
	_fit_armour(parts,[_materials.ivory,_materials.frame,_materials.deep])


## Segmented metal petals surround a dark exhaust cavity. The retained core,
## thrust plume and damage anchors remain independently animated at their mounts.
func _add_nozzle_parts(parts: Array, center: Vector3, radius: float, length: float) -> void:
	for index in 12:
		var angle := TAU*float(index)/12.0
		var radial := Vector3(cos(angle),sin(angle),0)
		parts.append([center+radial*radius+Vector3(0,0,length*0.34),Vector3(radius*0.44,0.09,length),1,Vector3(0,0,angle-PI*0.5)])


## Tapered exhaust keeps the metallic nozzle cavity readable from aft.
## Local Y stays the length axis for the inherited thrust/damage animation.
func _exhaust_plume(parent: Node3D, node_name: String, mount: Vector3, radius: float, length: float, material: Material, rotation_value: Vector3) -> MeshInstance3D:
	var plume := MeshInstance3D.new()
	plume.name = node_name
	var cache_key := "plume:%s:%s:%s" % [radius, length, material.get_instance_id()]
	var mesh := _chamfered_cylinder_cache.get(cache_key) as CylinderMesh
	if mesh == null:
		mesh = CylinderMesh.new()
		mesh.top_radius = radius * 0.08
		mesh.bottom_radius = radius * 0.72
		mesh.height = length * 0.62
		# A 30 cm exhaust cone was paying for 32 radial segments and Godot's four
		# default wall rings. The radial count comes from the cone's widest
		# radius through the fleet's tube rule; the wall rings go to
		# `ShipSurfaceDetail.CYLINDER_WALL_RINGS`, which is zero because a
		# frustum wall is planar along its length and its vertex normals are
		# constant there — the intermediate rings resolve nothing and the
		# surface, the silhouette and the AABB are bit-identical without them.
		mesh.radial_segments = ShipGeometryBudget.tube_segments(
			radius * 0.72, EXHAUST_PLUME_RADIAL_SEGMENTS
		)
		mesh.rings = ShipSurfaceDetail.CYLINDER_WALL_RINGS
		mesh.material = material
		_chamfered_cylinder_cache[cache_key] = mesh
	plume.mesh = mesh
	plume.position = mount
	plume.rotation_degrees = rotation_value
	EngineExhaustPresentation.install(plume)
	parent.add_child(plume)
	return plume
