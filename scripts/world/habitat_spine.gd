class_name HabitatSpine
extends Node3D

## Reusable, physically explorable habitat insertion for the station lattice.
##
## The later secondary C1 walkthrough visibly contains a habitat entry, bunks,
## and a chair-lined corridor. Its exact build provenance is not independently
## established, and the 2009 A3 comments describe bunks as requested/planned at
## that snapshot. Consequently this module is a fixed-era-inspired modern
## interpretation, never a claim of recovered launch-era or original geometry.

const SCHEMA_VERSION := 1
const MODULE_ID: StringName = &"habitat-spine"
const EVIDENCE_STATUS: StringName = &"fixed_era_inspired_modern_interpretation"
## Declared station connection slot. `ShipyardWorld` publishes the matching hub
## endpoint; the pair is what `StationRouteRegistry` records as one graph edge.
const HUB_CONNECTION_SLOT: StringName = &"hub-starboard-habitat"
const WORLD_LAYER := PhysicsLayers.WORLD
const STATION_BUNK = preload("res://scripts/interaction/station_bunk.gd")
const STATIC_SHADOW_BATCH = preload("res://scripts/world/static_shadow_batch.gd")
const COMMON_ROOM_DISPLAY_ATLAS := preload("res://assets/signage/habitat_common_room_display.svg")
const COMMON_ROOM_DISPLAY_LABELS := ["COMMON ROOM", "REST", "REFRESHMENTS"]
const COMMON_ROOM_DISPLAY_CENTRE := Vector3(0.0, 1.383, 21.45)
const COMMON_ROOM_DISPLAY_SIZE := Vector2(1.22, 0.59)
const ARCH_SHADOW_BATCH_COUNT := 27
const ARCH_SHADOW_SEGMENTS_PER_BATCH := 14

## Physical size of one station panel plate in this module, in metres of world
## space per texture repeat. Frozen.
const PANEL_SURFACE_SCALE := 0.28

## Distance fade applied to every fixture practical in this module. Measured, not
## chosen — see `_fixture_practical`.
const PRACTICAL_FADE_BEGIN := 60.0
const PRACTICAL_FADE_LENGTH := 25.0
## Authored room-local colour separation. This is a static practical hue and
## does not alter the environment, glow, exposure, or accessibility state.
const COMMON_WARM_SILL_COLOR := Color("ffc17a")

const FLOOR_ELEVATION := 0.0
const CONNECTOR_CLEAR_WIDTH := 4.45
const DOOR_CLEAR_WIDTH := 3.1
const CORRIDOR_CLEAR_WIDTH := 4.6
const MINIMUM_HEAD_CLEARANCE := 4.0
const BUNK_ALCOVE_COUNT := 6
const COMMON_CHAIR_COUNT := 8
## The common room keeps the same five pressure-rib silhouettes and colour renderer
## allocation, but three of them now carry the Habitat's established brass trim
## as route-scale waypoints. From the corridor they read as a warm nested cadence:
## arrival, room centre, observation glazing. The two dark structural ribs between
## them preserve depth separation without adding emission or practical lights.
const COMMON_PRESSURE_RIB_Z_POSITIONS := [18.25, 20.75, 23.25, 25.75, 28.15]
const COMMON_PRESSURE_RIB_WAYPOINT_INDICES := [0, 2, 4]
const COMMON_PRESSURE_RIB_X_MINIMUM := -7.0
const COMMON_PRESSURE_RIB_X_MAXIMUM := 7.0
const COMMON_PRESSURE_RIB_SPRING_HEIGHT := 4.16
const COMMON_PRESSURE_RIB_CROWN_HEIGHT := 4.19
const COMMON_PRESSURE_RIB_RADIUS := 0.13

## Closest a standing player's camera can get to each overhead rib family, used
## by `StationSurfaceKit.radial_segments_for` in place of the hand-reachable
## default. Each is the family's springing height — the lowest point of the arch,
## against the side wall — less a deliberately tall 1.75 m eye, which makes the
## distance short and therefore the tessellation rule strict. Nothing in the
## module is walkable above deck level, so no closer approach exists.
const OVERHEAD_VIEW_EYE_HEIGHT := 1.75
const HABITAT_RIB_NEAREST_VIEW_METRES := 4.65 - OVERHEAD_VIEW_EYE_HEIGHT
const COMMON_RIB_NEAREST_VIEW_METRES := COMMON_PRESSURE_RIB_SPRING_HEIGHT - OVERHEAD_VIEW_EYE_HEIGHT
const CONNECTOR_RIB_NEAREST_VIEW_METRES := 3.65 - OVERHEAD_VIEW_EYE_HEIGHT

## Component-local renderer freeze for four childless visual-only families.
## Their parent hatches, nutrient tanks, pipework and garden column retain
## service/collision authority; the brass fasteners, copper bands, red
## valve-wheel trim and copper column collars have no collider, room, route,
## door, seat, readiness, state or evidence role. The batches retain every
## authored copy through MultiMesh submissions; the stable collar landmark stays
## ordinary while its two anonymous visual siblings share one MultiMesh draw.
const HATCH_FASTENER_RADIUS := 0.03
const HATCH_FASTENER_HEIGHT := 0.025
const HATCH_FASTENER_COPY_COUNT := 12
const NUTRIENT_TANK_BAND_INNER_RADIUS := 0.40
const NUTRIENT_TANK_BAND_OUTER_RADIUS := 0.47
const NUTRIENT_TANK_BAND_RINGS := 48
const NUTRIENT_TANK_BAND_RING_SEGMENTS := 16
## The bands sit at 0.82 m on tanks a player walks up to: from a 1.75 m eye
## beside the 0.47 m tank the nearest band is about a metre away, and the
## 0.435 m sweep meets the tolerance there at 32 rings.
const NUTRIENT_TANK_BAND_NEAREST_VIEW_METRES := 1.0
const NUTRIENT_TANK_BAND_BUDGETED_RINGS := 32
const NUTRIENT_TANK_BAND_BUDGETED_RING_SEGMENTS := 12
const NUTRIENT_TANK_BAND_COPY_COUNT := 3
const NUTRIENT_VALVE_INNER_RADIUS := 0.13
const NUTRIENT_VALVE_OUTER_RADIUS := 0.20
const NUTRIENT_VALVE_RINGS := 48
const NUTRIENT_VALVE_RING_SEGMENTS := 16
## The valves sit at 2.3 m over the tanks; their undersides are 0.35 m above a
## standing eye and the 0.4 m tanks keep that eye at least 0.75 m off the
## valve axis, so the closest read is about 0.8 m. Solved there: 24 rings.
const NUTRIENT_VALVE_NEAREST_VIEW_METRES := 0.8
const NUTRIENT_VALVE_BUDGETED_RINGS := 24
const NUTRIENT_VALVE_BUDGETED_RING_SEGMENTS := 12
const NUTRIENT_VALVE_COPY_COUNT := 3
const GARDEN_COLUMN_COLLAR_INNER_RADIUS := 0.46
const GARDEN_COLUMN_COLLAR_OUTER_RADIUS := 0.62
const GARDEN_COLUMN_COLLAR_AUTHORED_RINGS := 48
const GARDEN_COLUMN_COLLAR_AUTHORED_RING_SEGMENTS := 16
const GARDEN_COLUMN_COLLAR_BUDGETED_RINGS := 40
const GARDEN_COLUMN_COLLAR_BUDGETED_RING_SEGMENTS := 16
const GARDEN_COLUMN_COLLAR_COPY_COUNT := 3
const PIPE_COLLAR_INNER_RADIUS := 0.12
const PIPE_COLLAR_OUTER_RADIUS := 0.19
const PIPE_COLLAR_RINGS := 48
const PIPE_COLLAR_RING_SEGMENTS := 16
## The environmental mains run at 3.6 m to keep every route clear, so the
## nearest a standing eye gets to a collar is its underside: 3.6 m less the
## 0.19 m outer radius less the eye height. The isolation valves hang lower,
## at 3.25 m with a 0.23 m radius. Both figures are the closest case, straight
## below the run; anywhere else on the deck is further.
const ENVIRONMENTAL_MAIN_COLLAR_NEAREST_VIEW_METRES := 3.6 - PIPE_COLLAR_OUTER_RADIUS - OVERHEAD_VIEW_EYE_HEIGHT
const ISOLATION_VALVE_NEAREST_VIEW_METRES := 3.25 - 0.23 - OVERHEAD_VIEW_EYE_HEIGHT
const PIPE_COLLAR_BUDGETED_RINGS := 16
const PIPE_COLLAR_BUDGETED_RING_SEGMENTS := 8

## The eight common-room chair bearings sit at 0.72 m inside the pedestal/seat
## overlap; a standing eye reads one from about a metre. Their tube section is
## already the occluded eight; this only lets the major sweep follow the range.
const COMMON_CHAIR_BEARING_NEAREST_VIEW_METRES := 1.0

## The garden column's head ring is at 5.16 m on a 0.9 m radius, so its lowest
## point is 4.26 m up: the closest a player in the garden gets to it is that
## less the eye height, straight underneath.
const GARDEN_COLUMN_HEAD_RING_NEAREST_VIEW_METRES := 5.16 - 0.90 - OVERHEAD_VIEW_EYE_HEIGHT
const PIPE_COLLAR_COPY_COUNT := 6
const GARDEN_BENCH_LEG_LONGITUDINAL_SIZE := Vector3(0.42, 0.40, 0.14)
const GARDEN_BENCH_LEG_TRANSVERSE_SIZE := Vector3(0.14, 0.40, 0.42)
const GARDEN_BENCH_LEG_COPY_COUNT := 6
const CUPOLA_DOWNLIGHT_COPY_COUNT := 3
const CORRIDOR_DECK_SEAM_COPY_COUNT := 9
const COMMON_CEILING_LIGHT_BODY_COPY_COUNT := 6
const COMMON_CEILING_LIGHT_LENS_COPY_COUNT := 6
const GALLEY_DOOR_PULL_COPY_COUNT := 4
const GALLEY_MUG_COPY_COUNT := 6
const POTTING_PULL_COPY_COUNT := 3
const MESS_BENCH_LEG_COPY_COUNT := 4
const MESS_TRESTLE_FOOT_COPY_COUNT := 2
const GARDEN_RACK_CROWN_COPY_COUNT := 5
const MESS_MUG_COPY_COUNT := 3
const BERTH_BOOT_COPY_COUNT := 8
# Include the independent 27 shadow-only arch renderers in both sides of
# existing family comparisons. Room-local colour batches retire 378 segment
# renderers into 10 exact room/material arc groups, preserving every triangle.
# Each complete arc is one instance; the 27 shadow renderers stay independent.
const PRE_MESS_MUG_GEOMETRY_SUBMISSION_COUNT := 889
const PRE_GALLEY_MUG_GEOMETRY_SUBMISSION_COUNT := 880
const PRE_GARDEN_RACK_CROWN_GEOMETRY_SUBMISSION_COUNT := 893
const PRE_COMMON_CEILING_LIGHT_BODY_GEOMETRY_SUBMISSION_COUNT := 902
const PRE_DECK_SEAM_GEOMETRY_SUBMISSION_COUNT := 910
const PRE_GALLEY_DOOR_PULL_GEOMETRY_SUBMISSION_COUNT := 899
const PRE_MESS_BENCH_LEG_GEOMETRY_SUBMISSION_COUNT := 896
## Each of the two reusable StationDoors owns one two-copy frame-post batch in
## addition to its indicator batch. Those runtime children are part of this
## module's live renderer census even though their implementation is shared.
## The static common-room display adds one quad renderer/mesh/material to this roster.
const RENDER_DESCENDANT_COUNT := 1453
const RENDER_MESH_INSTANCE_COUNT := 778
const RENDER_MULTIMESH_BATCH_COUNT := 44
## One reusable StationDoor renderer owns a shared MultiMesh resource across the
## module's two door instances; all other batches own their component buffer.
const RENDER_UNIQUE_MULTIMESH_RESOURCE_COUNT := 43
const RENDER_DRAWN_COPY_COUNT := 1006
const RENDER_GEOMETRY_SUBMISSION_COUNT := 845
# The shallow, interior-visible common-room ribs resolve through two symmetric
# cached cylinder lengths rather than the former seven-length exterior curve.
# All 70 copies remain, while unique generated mesh recipes fall 345 -> 340.
# Complete colour arcs replace 23 bound stock recipes with 10 exact meshes.
# Chairs retain seven source recipes for inspection and share one baked mesh;
# replacing eight private bearings reduces the retained mesh roster by six.
const RENDER_UNIQUE_MESH_RESOURCE_COUNT := 349
const RENDER_UNIQUE_MATERIAL_RESOURCE_COUNT := 34
const OBSERVATION_BACKREST_COLOR := Color("365c63")
const OBSERVATION_BACKREST_METALLIC := 0.02
const OBSERVATION_BACKREST_ROUGHNESS := 0.80

## Which of the six berths are currently taken, in alcove order.
##
## Read by both the alcove dressing and the common room's berth roster board, so
## a berth cannot say "taken" on the board and stand stripped in the corridor.
## Four of six is a deliberate number: a full habitat has nothing to say, and an
## empty one is the state the module was already in.
##
## This is a *hardware* state in the sense `fleet_dock_comb.gd` means it. A taken
## berth has its curtain half drawn, a blanket on the mattress, boots and a kit
## bag on the deck, a coverall on the hook, a closed locker and a name card in
## its slot. A free berth has the curtain bunched clear, folded linen where the
## blanket was, a bare hook, the locker shutter rolled up on empty shelves and an
## empty card slot. Only the mouth plate and the board tile change colour; every
## other difference is a different object in a different place, which is what
## makes the state legible from the corridor rather than needing a legend.
const BUNK_BERTH_OCCUPANCY := [true, true, false, true, false, true]

## Local z of the inner faces of the two alcove partitions that bound each row.
##
## Derived from the `boundary_z` list in `_build_habitat_corridor`
## (`2.35, 7.3, 7.9, 12.3, 12.9, 17.95`) minus the partitions' 0.12 m half
## thickness, expressed relative to each row's bunk centre (`5.1, 10.1, 15.1`).
## The mouth jambs are sized from these so both ends bury into real plate instead
## of stopping in air; the rows are not symmetric, so one shared number would
## have left a 0.55 m gap at the end of rows 1 and 3.
## Reveal between the bunk mouth's head and the jambs it laps over. Five
## millimetres separates the two finishes by more than the depth buffer can
## resolve at corridor range while still reading as one surround.
const BUNK_MOUTH_HEAD_STANDOFF := 0.005
## Authored (collider) section of the observation common's deferred facade header.
const DEFERRED_FACADE_HEADER_SIZE := Vector3(0.42, 0.72, 3.65)
const BUNK_MOUTH_AFT_FACE := [-2.63, -2.08, -2.08]
const BUNK_MOUTH_FORWARD_FACE := [2.08, 2.08, 2.73]

const CONNECTOR_CENTER := Vector3(0.0, 1.85, -1.7)
const CONNECTOR_HALF_EXTENTS := Vector3(2.55, 1.95, 2.3)
const CORRIDOR_CENTER := Vector3(0.0, 2.25, 10.15)
const CORRIDOR_HALF_EXTENTS := Vector3(2.3, 2.3, 7.55)
const COMMON_CENTER := Vector3(0.0, 2.35, 23.2)
const COMMON_HALF_EXTENTS := Vector3(7.25, 2.4, 5.15)
const BUNK_ROOM_HALF_EXTENTS := Vector3(1.72, 2.3, 1.82)
# The garden's walkable envelope is 30% wider and longer than its original
# 8.10 x 11.40 m occupancy volume. The inner wall stays fixed at the branch
# link, so the extra width grows outward while the extra length grows equally
# at both ends. Height and every interior fixture retain their authored scale.
const GARDEN_CENTER := Vector3(15.615, 2.5, 20.2)
const GARDEN_HALF_EXTENTS := Vector3(5.265, 2.5, 7.41)

const FOOTPRINT_MIN := Vector3(-9.0, -1.6, -4.25)
# `local_max.x` 9.0 -> 21.36 and `local_max.y` 6.8 -> 7.3 for the side branch.
#
# The module's declared envelope is a published contract that
# `habitat_integration_test.gd` checks for overlap against the other modules, so
# it moves in the open and only after measuring.
# `tools/habitat_branch_clearance_probe.gd` swept world x 58..84, y -4..12,
# z -9..8 against every drawn mesh in the live scene and found exactly two: this
# module's own deferred door posts. The station does not move and no other
# module's footprint is touched; the habitat grows a garden bay outward from its
# own starboard flank into vacuum that was already empty.
const FOOTPRINT_MAX := Vector3(21.36, 7.3, 29.25)

const EVIDENCE_REFERENCES := [
	"RESEARCH.md:C1@01:20-02:30 / later secondary habitat entry, bunks, chair-lined corridor, and consoles",
	"RESEARCH.md:Tier C caveat / exact fixed-build provenance is not independently established",
	"RESEARCH.md:A3@2009-11-12 comments / bunks were requested or planned at that snapshot",
	"RESEARCH.md:shipyard structure / compact enclosed insertions remain secondary to the open lattice",
	"RESEARCH.md:B2@07:04-07:22 and B4@04:20-04:30 / chairs, consoles, and broad windows with uncertain station-versus-ship context",
]

const CONTENT_NOTE := (
	"Bunks and a chair-lined habitat route are visible in later secondary material, "
	+ "but the recording's exact build provenance and adjacency are not proven. The "
	+ "Habitat Spine name, dimensions, six-alcove plan, observation/common function, "
	+ "furniture arrangement, service systems, doors, and connector are modern design. "
	+ "No part of this module is represented as recovered original geometry. The side "
	+ "branch garden bay behind the starboard door is wholly modern: no source describes "
	+ "anything beyond that door, and it is offered as invented content rather than as a "
	+ "reconstruction of anything."
)

@onready var _module_anchor: Marker3D = %ModuleAnchor
@onready var _route_approach: Marker3D = %RouteApproach
@onready var _route_threshold: Marker3D = %RouteThreshold
@onready var _route_corridor: Marker3D = %RouteCorridor
@onready var _route_common_entry: Marker3D = %RouteCommonEntry
@onready var _route_observation: Marker3D = %RouteObservation
@onready var _route_deferred_branch: Marker3D = %RouteDeferredBranch
@onready var _main_access: StationDoor = %MainAccess
@onready var _deferred_branch_access: StationDoor = %DeferredBranchAccess

var _materials: Dictionary = {}
var _rounded_box_cache: Dictionary = {}
var _chamfered_cylinder_cache: Dictionary = {}
var _route_markers: Dictionary = {}
var _bunk_markers: Array[Marker3D] = []
var _bunk_nodes: Array[Node3D] = []
var _chair_nodes: Array[Node3D] = []
# Module-local immutable chair geometry; each chair retains its own renderer,
# original backrest mesh, surface bindings, transform, seat and four physical bodies.
var _common_chair_mesh: ArrayMesh
var _common_chair_parts: Array[Dictionary] = []
const COMMON_CHAIR_MATERIAL_KEYS := [
	"structural", "graphite", "copper", "fabric", "fabric_dark",
]
var _service_nodes: Array[Node3D] = []
var _window_panes: Array[Node3D] = []
var _built := false
var _staged_construction := false
var _staged_phase_index := 0
var _staged_needs_settle := false
var _staged_tree_generation := 0
var _staged_run_active := false
var _staged_failed := false

## Ordered existing builders, with room creation attached to its first builder.
## Bunk dressing and its one boot batch stay in the same construction phase.
const STAGED_BUILD_PHASES: Array[Array] = [
	[&"_build_connector", ^"Structure", "Opening the Habitat connector"],
	[&"_build_habitat_corridor", ^"Structure", "Building the Habitat corridor"],
	[&"_build_observation_common", ^"Structure", "Opening the Habitat common room"],
	[&"_build_service_detail", ^"Structure", "Fitting Habitat services"],
	[&"_build_branch_link", ^"Structure/SideBranchGarden", "Connecting the Habitat garden"],
	[&"_build_garden_shell", ^"Structure/SideBranchGarden", "Raising the Habitat garden shell"],
	[&"_build_garden_column", ^"Structure/SideBranchGarden", "Planting the Habitat garden column"],
	[&"_build_garden_racks", ^"Structure/SideBranchGarden", "Fitting Habitat garden racks"],
	[&"_build_garden_service", ^"Structure/SideBranchGarden", "Connecting Habitat garden services"],
	[&"_build_bunk_berth_group", ^"Structure/PressurizedHabitatCorridor", "Dressing the Habitat bunks"],
	[&"_build_entry_vestibule_life", ^"Structure/PressurizedHabitatCorridor", "Fitting the Habitat vestibule"],
	[&"_build_common_galley", ^"Structure/ObservationCommon", "Opening the Habitat galley"],
	[&"_build_common_mess", ^"Structure/ObservationCommon", "Setting the Habitat mess"],
	[&"_build_common_berth_roster", ^"Structure/ObservationCommon", "Posting the Habitat berth roster"],
	[&"_build_common_soft_goods", ^"Structure/ObservationCommon", "Finishing the Habitat common room"],
]
var _module_enabled := true
var _hatch_fastener_mesh: Mesh
# Constructor-owned transient sources; each roster is released only after its
# exact shadow merge succeeds. Each arch retains its own shadow culling bounds.
var _arch_shadow_sources: Array[Array] = []
## One shadow-only proxy mesh per source, built by the same arch loop from the
## same radius and segment length. See `StationSurfaceKit.shadow_proxy_cylinder_mesh_cached`.
var _arch_shadow_proxies: Array[Array] = []
var _arch_shadow_batches: Array[MeshInstance3D] = []
# Colour instances share only within their owning room and exact stock/material.
# Piece records own resources/transforms, never retired MeshInstance3D nodes.
var _arch_visual_pieces: Array[Array] = []
var _arch_visual_batches: Array[MultiMeshInstance3D] = []
var _arch_visual_groups: Dictionary = {}
var _arch_shadow_next_index := 0
var _arch_shadow_needs_settle := false
var _hatch_fastener_batch: MultiMeshInstance3D
var _hatch_fastener_transforms: Array[Transform3D] = []
var _nutrient_tank_band_mesh: TorusMesh
var _nutrient_tank_band_batch: MultiMeshInstance3D
var _nutrient_tank_band_transforms: Array[Transform3D] = []
var _nutrient_valve_mesh: TorusMesh
var _nutrient_valve_batch: MultiMeshInstance3D
var _nutrient_valve_transforms: Array[Transform3D] = []
var _garden_column_collar_mesh: TorusMesh
var _garden_column_collar_batch: MultiMeshInstance3D
var _garden_column_collar_batch_transforms: Array[Transform3D] = []
var _pipe_collar_mesh: TorusMesh
var _garden_bench_leg_longitudinal_transforms: Array[Transform3D] = []
var _garden_bench_leg_transverse_transforms: Array[Transform3D] = []
var _garden_bench_leg_longitudinal_batch: MultiMeshInstance3D
var _garden_bench_leg_transverse_batch: MultiMeshInstance3D
var _corridor_deck_seam_transforms: Array[Transform3D] = []
var _corridor_deck_seam_batch: MultiMeshInstance3D
var _common_ceiling_light_body_transforms: Array[Transform3D] = []
var _common_ceiling_light_body_batch: MultiMeshInstance3D
var _common_ceiling_light_lens_transforms: Array[Transform3D] = []
var _common_ceiling_light_lens_batch: MultiMeshInstance3D
var _galley_door_pull_transforms: Array[Transform3D] = []
var _galley_door_pull_batch: MultiMeshInstance3D
var _galley_mug_transforms: Array[Transform3D] = []
var _galley_mug_batch: MultiMeshInstance3D
var _potting_pull_transforms: Array[Transform3D] = []
var _potting_pull_batch: MultiMeshInstance3D
var _mess_bench_leg_transforms: Array[Transform3D] = []
var _mess_bench_leg_batch: MultiMeshInstance3D
var _mess_trestle_foot_transforms: Array[Transform3D] = []
var _mess_trestle_foot_batch: MultiMeshInstance3D
var _garden_rack_crown_transforms: Array[Transform3D] = []
var _garden_rack_crown_batch: MultiMeshInstance3D
var _mess_mug_transforms: Array[Transform3D] = []
var _mess_mug_batch: MultiMeshInstance3D
var _berth_boot_transforms: Array[Transform3D] = []
var _berth_boot_batch: MultiMeshInstance3D


func _ready() -> void:
	if _staged_construction and not _built:
		return
	if not _built:
		_built = true
		_create_materials()
		_index_semantics()
		_build_structure()
		_style_access_landmarks()
		_build_arch_shadow_batches()
		_apply_metadata()
	# Reconcile the real node state against `_module_enabled` on every ready, so a
	# scene-authored or externally drifted layer/visibility cannot survive.
	_apply_enabled_state()


func prepare_staged_construction() -> void:
	if not _built and not is_inside_tree():
		_staged_construction = true


static func get_staged_construction_stage_count() -> int:
	return STAGED_BUILD_PHASES.size()


func is_construction_complete() -> bool:
	return _built and is_inside_tree() and not is_queued_for_deletion()


func _exit_tree() -> void:
	_staged_tree_generation += 1
	_staged_run_active = false


## A static driver can report a freed/queued module to its still-live world.
## A retained module resumes its next phase/settle without rebuilding any room.
static func run_staged_construction(module_ref: WeakRef, on_stage: Callable = Callable()) -> bool:
	var module := module_ref.get_ref() as HabitatSpine
	if not is_instance_valid(module):
		return false
	if module._built:
		return module.is_construction_complete()
	if not module._staged_construction or module._staged_run_active or module._staged_failed \
			or not module.is_inside_tree() or module.is_queued_for_deletion():
		return false
	var generation := module._staged_tree_generation
	var tree := module.get_tree()
	module._staged_run_active = true
	while module._staged_phase_index < STAGED_BUILD_PHASES.size() or module._staged_needs_settle:
		if not _is_staged_current(module, generation):
			return false
		if module._staged_needs_settle:
			module = null
			await tree.process_frame
			module = module_ref.get_ref() as HabitatSpine
			if not _is_staged_current(module, generation):
				return false
			module._staged_needs_settle = false
			continue
		var phase := module._staged_phase_index
		module._staged_phase_index += 1
		module._staged_needs_settle = true
		if not module._build_staged_phase(phase):
			module._staged_failed = true
			module._staged_run_active = false
			return false
		if not _is_staged_current(module, generation):
			return false
		if on_stage.is_valid():
			on_stage.call(STAGED_BUILD_PHASES[phase][2] as String)
		if not _is_staged_current(module, generation):
			return false
	module._style_access_landmarks()
	# Each exact triangle merge is bounded to one arch. Retain both the next
	# roster and its pending frame across detach/reentry, just like room phases.
	if module._arch_shadow_sources.size() == ARCH_SHADOW_BATCH_COUNT:
		while module._arch_shadow_next_index < ARCH_SHADOW_BATCH_COUNT or module._arch_shadow_needs_settle:
			if not _is_staged_current(module, generation):
				return false
			if module._arch_shadow_needs_settle:
				module = null
				await tree.process_frame
				module = module_ref.get_ref() as HabitatSpine
				if not _is_staged_current(module, generation):
					return false
				module._arch_shadow_needs_settle = false
				continue
			module._arch_shadow_needs_settle = true
			module._build_next_arch_shadow_batch()
	module._apply_metadata()
	module._apply_enabled_state()
	if not _is_staged_current(module, generation):
		return false
	module._built = true
	module._staged_construction = false
	module._staged_run_active = false
	return true


static func _is_staged_current(module: HabitatSpine, generation: int) -> bool:
	return is_instance_valid(module) and generation == module._staged_tree_generation \
		and module.is_inside_tree() and not module.is_queued_for_deletion()


func _build_staged_phase(index: int) -> bool:
	if index == 0:
		_create_materials()
		_index_semantics()
		_create_structure()
	if index == 4:
		var structure := get_node_or_null(^"Structure") as Node3D
		if structure == null or structure.is_queued_for_deletion():
			return false
		_create_side_branch(structure)
	var phase: Array = STAGED_BUILD_PHASES[index]
	var parent := get_node_or_null(phase[1] as NodePath) as Node3D
	if parent == null or parent.is_queued_for_deletion():
		return false
	call(phase[0] as StringName, parent)
	return true


func get_module_id() -> StringName:
	return MODULE_ID


func get_module_anchor() -> Marker3D:
	return _module_anchor


func get_main_access() -> StationDoor:
	return _main_access


func get_deferred_branch_access() -> StationDoor:
	return _deferred_branch_access


func get_route_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for route_id: StringName in _route_markers.keys():
		result.append(route_id)
	result.sort()
	return result


func has_route_marker(route_id: StringName) -> bool:
	return _route_markers.has(route_id)


func get_route_marker(route_id: StringName) -> Marker3D:
	return _route_markers.get(route_id) as Marker3D


func get_route_transform(route_id: StringName) -> Transform3D:
	var marker := get_route_marker(route_id)
	return marker.global_transform if marker != null else Transform3D.IDENTITY


func get_route_transforms() -> Dictionary:
	var result := {}
	for route_id: StringName in _route_markers.keys():
		var marker := _route_markers[route_id] as Marker3D
		result[route_id] = marker.global_transform
	return result


func get_clearance_profile() -> Dictionary:
	return {
		"floor_elevation": FLOOR_ELEVATION,
		"connector_clear_width": CONNECTOR_CLEAR_WIDTH,
		"door_clear_width": DOOR_CLEAR_WIDTH,
		"corridor_clear_width": CORRIDOR_CLEAR_WIDTH,
		"minimum_head_clearance": MINIMUM_HEAD_CLEARANCE,
		"player_capsule_reference_diameter": 0.76,
		"player_capsule_reference_height": 1.94,
	}


func get_room_ids() -> Array[StringName]:
	var result: Array[StringName] = [
		&"connector",
		&"habitat-corridor",
		&"observation-common",
		&"garden-cupola",
	]
	result.append_array(get_bunk_room_ids())
	result.sort()
	return result


func get_bunk_room_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for index in BUNK_ALCOVE_COUNT:
		result.append(StringName("bunk-alcove-%02d" % (index + 1)))
	return result


func has_room(room_id: StringName) -> bool:
	return get_room_ids().has(room_id)


func get_room_volume(room_id: StringName) -> Dictionary:
	var local_center := Vector3.ZERO
	var half_extents := Vector3.ZERO
	var room_class: StringName = &"unknown"
	match room_id:
		&"connector":
			local_center = CONNECTOR_CENTER
			half_extents = CONNECTOR_HALF_EXTENTS
			room_class = &"connector"
		&"habitat-corridor":
			local_center = CORRIDOR_CENTER
			half_extents = CORRIDOR_HALF_EXTENTS
			room_class = &"pressurized-corridor"
		&"observation-common":
			local_center = COMMON_CENTER
			half_extents = COMMON_HALF_EXTENTS
			room_class = &"observation-common"
		&"garden-cupola":
			local_center = GARDEN_CENTER
			half_extents = GARDEN_HALF_EXTENTS
			room_class = &"garden-cupola"
		_:
			var bunk_index := get_bunk_room_ids().find(room_id)
			if bunk_index >= 0:
				local_center = _get_bunk_local_center(bunk_index)
				half_extents = BUNK_ROOM_HALF_EXTENTS
				room_class = &"bunk-alcove"
	if room_class == &"unknown":
		return {}
	return {
		"room_id": room_id,
		"room_class": room_class,
		"local_center": local_center,
		"half_extents": half_extents,
		"world_transform": global_transform * Transform3D(Basis.IDENTITY, local_center),
	}


func get_room_volumes() -> Dictionary:
	var result := {}
	for room_id in get_room_ids():
		result[room_id] = get_room_volume(room_id)
	return result


func contains_room(room_id: StringName, world_position: Vector3) -> bool:
	var volume := get_room_volume(room_id)
	if volume.is_empty():
		return false
	var relative := to_local(world_position) - (volume.local_center as Vector3)
	var half_extents := volume.half_extents as Vector3
	return absf(relative.x) <= half_extents.x \
		and absf(relative.y) <= half_extents.y \
		and absf(relative.z) <= half_extents.z


func get_bunk_count() -> int:
	return _bunk_nodes.size()


func get_bunk_markers() -> Array[Marker3D]:
	return _bunk_markers.duplicate()


func get_chair_count() -> int:
	return _chair_nodes.size()


## Component-local material proof for the eight observation backrests. The
## brighter modern upholstery is deliberately not shared with bunks or arm pads.
func get_observation_chair_material_audit() -> Dictionary:
	var errors := PackedStringArray()
	var backrest_material := _materials.get("observation_backrest") as StandardMaterial3D
	var fabric_material := _materials.get("fabric") as StandardMaterial3D
	var dark_material := _materials.get("fabric_dark") as StandardMaterial3D
	var backrest_count := 0
	var collision_count := 0
	for chair in _chair_nodes:
		var visual := chair.get_node_or_null(^"ChairRenderBatch") as MeshInstance3D
		var back := chair.get_node_or_null(^"Back") as StaticBody3D
		var collision := back.get_node_or_null(^"Collision") as CollisionShape3D if back != null else null
		var back_mesh := back.get_node_or_null(^"Mesh") as MeshInstance3D if back != null else null
		if visual == null or visual.mesh != _common_chair_mesh \
			or visual.mesh.get_surface_count() != COMMON_CHAIR_MATERIAL_KEYS.size():
			errors.append("observation chair renderer scope drift")
			continue
		if back_mesh == null or not StationSurfaceKit.panel_material_matches_source(back_mesh.material_override, backrest_material):
			errors.append("observation backrest material scope drift")
		else:
			backrest_count += 1
		if back == null or collision == null or not collision.shape is BoxShape3D \
			or not (collision.shape as BoxShape3D).size.is_equal_approx(Vector3(0.92, 1.28, 0.2)) \
			or back.position != Vector3(0, 1.43, -0.38) \
			or not back.rotation_degrees.is_equal_approx(Vector3(-6, 0, 0)) \
			or back.collision_layer != (WORLD_LAYER if _module_enabled else 0) or back.collision_mask != 0 \
			or collision.disabled or collision.transform != Transform3D.IDENTITY:
			errors.append("observation backrest collision drift")
		else:
			collision_count += 1
		if back_mesh == null or back_mesh.mesh != _rounded_box_mesh(Vector3(0.92, 1.28, 0.2)) \
			or back_mesh.transform != Transform3D.IDENTITY or not back_mesh.visible \
			or back_mesh.layers != 1 or back_mesh.material_overlay != null \
			or back_mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			errors.append("observation backrest renderer state drift")
		for part: Dictionary in _common_chair_parts:
			if String(part.name) not in ["Pedestal", "Foot", "Seat"]:
				continue
			var body := chair.get_node_or_null(NodePath(String(part.name))) as StaticBody3D
			var shape_node := body.get_node_or_null("Collision") as CollisionShape3D if body != null else null
			var correct := body != null and body.transform == (part.transform as Transform3D) \
				and body.collision_layer == (WORLD_LAYER if _module_enabled else 0) and body.collision_mask == 0 \
				and shape_node != null and not shape_node.disabled and shape_node.transform == Transform3D.IDENTITY
			if correct:
				var expected_size: Vector3 = part.aabb.size
				if shape_node.shape is BoxShape3D:
					correct = (shape_node.shape as BoxShape3D).size.is_equal_approx(expected_size)
				elif shape_node.shape is CylinderShape3D:
					var cylinder := shape_node.shape as CylinderShape3D
					correct = is_equal_approx(cylinder.height, expected_size.y) \
						and is_equal_approx(cylinder.radius * 2.0, expected_size.x)
				else:
					correct = false
			if not correct:
				errors.append("observation chair collider roster drift")
		if not StationSurfaceKit.panel_material_matches_source(visual.get_active_material(3), fabric_material):
			errors.append("observation seat material hierarchy drift")
		var arm_pads := StationDressingBatch.find_authored_child_pieces(chair, "ArmPad*")
		if arm_pads.size() != 2:
			errors.append("observation arm pad roster drift")
		if not StationSurfaceKit.panel_material_matches_source(visual.get_active_material(4), dark_material):
			errors.append("observation arm material hierarchy drift")
		for surface_index in COMMON_CHAIR_MATERIAL_KEYS.size():
			if not StationSurfaceKit.panel_material_matches_source(visual.get_active_material(surface_index), _materials[COMMON_CHAIR_MATERIAL_KEYS[surface_index]]):
				errors.append("observation chair material binding drift")
		if visual.transform != Transform3D.IDENTITY or not visual.visible \
			or visual.layers != 1 or visual.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			errors.append("observation chair renderer state drift")
	if backrest_material == null \
			or not backrest_material.albedo_color.is_equal_approx(OBSERVATION_BACKREST_COLOR) \
			or not is_equal_approx(backrest_material.metallic, OBSERVATION_BACKREST_METALLIC) \
			or not is_equal_approx(backrest_material.roughness, OBSERVATION_BACKREST_ROUGHNESS) \
			or backrest_material.emission_enabled:
		errors.append("observation backrest material recipe drift")
	if dark_material == null or backrest_material == dark_material:
		errors.append("observation backrest material is not locally scoped")
	errors.sort()
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"evidence_status": &"modern_interpretation",
		"backrest_count": backrest_count,
		"collision_count": collision_count,
		"albedo": backrest_material.albedo_color if backrest_material != null else Color.BLACK,
		"roughness": backrest_material.roughness if backrest_material != null else -1.0,
		"node_delta": 0,
		"light_delta": 0,
		"geometry_submission_delta": 0,
		"material_resource_delta": 1,
	}.duplicate(true)


func get_service_detail_count() -> int:
	return _service_nodes.size()


func get_window_pane_count() -> int:
	return _window_panes.size()


func get_negative_space_samples() -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(-8.1, 1.0, 8.0),
		Vector3(8.1, 1.0, 8.0),
		Vector3(-4.1, 1.0, -2.2),
		Vector3(4.1, 1.0, -2.2),
	])


## The origin is the forward connector plane. The built volume extends toward
## local +Z so it can attach to a narrow station arm without mesh inspection.
func get_integration_footprint() -> Dictionary:
	return {
		"anchor_transform": _module_anchor.global_transform,
		"local_min": FOOTPRINT_MIN,
		"local_max": FOOTPRINT_MAX,
		"local_size": FOOTPRINT_MAX - FOOTPRINT_MIN,
		"approach_axis_local": Vector3.FORWARD,
		"module_extends_local": Vector3.BACK,
		"connector_center_local": Vector3(0.0, 0.0, -1.7),
	}


func get_evidence_metadata() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"module_id": MODULE_ID,
		"evidence_status": EVIDENCE_STATUS,
		"source_bounded": true,
		"authenticated_original_geometry": false,
		"fixed_era_provenance_verified": false,
		"references": PackedStringArray(EVIDENCE_REFERENCES),
		"content_note": CONTENT_NOTE,
		"supported_invariants": PackedStringArray([
			"later secondary material visibly contains bunks and a chair-lined habitat route",
			"compact enclosed rooms can sit within the exposed station lattice",
			"chairs, consoles, and broad windows appear in surviving material, with context caveats",
		]),
		"modern_interpretations": PackedStringArray([
			"Habitat Spine name, dimensions, and exact adjacency",
			"six-alcove arrangement and observation/common room function",
			"service systems, furniture layout, pressure shell, connector, and door mechanics",
			"the existence, location and entire contents of the side branch garden bay",
			"the project-original station panel material family mapped across floors, walls, and walking lanes",
		]),
		"explicit_unknowns": PackedStringArray([
			"recording date and exact fixed-build revision",
			"launch-era habitat contents",
			"authoritative floor plan and adjacency",
			"whether every observed chair/window space belongs to the station or a large ship",
		]),
	}


func get_validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if _module_anchor == null:
		errors.append("module integration anchor is missing")
	if _main_access == null:
		errors.append("main reusable StationDoor is missing")
	if _deferred_branch_access == null:
		errors.append("side branch StationDoor is missing")
	elif _deferred_branch_access.locked or _deferred_branch_access.deferred_access:
		# Inverted deliberately. This door was locked and explicitly deferred while
		# there was nothing behind it, and the check said so. There is a room behind
		# it now, so a door that reverted to locked/deferred would be a route the
		# module publishes and the player cannot walk — the same defect in the other
		# direction. The evidence position did not move: the room is
		# `modern_interpretation` and no source is claimed for it.
		errors.append("the side branch now has a built room, so its door must not be locked or deferred")
	if not has_room(&"garden-cupola"):
		errors.append("side branch room is missing from the room registry")
	if _route_markers.size() != 6:
		errors.append("connector-to-observation route registry is incomplete")
	if _bunk_markers.size() != BUNK_ALCOVE_COUNT or _bunk_nodes.size() != BUNK_ALCOVE_COUNT:
		errors.append("exactly six independently addressable bunk alcoves are required")
	if _chair_nodes.size() != COMMON_CHAIR_COUNT:
		errors.append("observation/common area must expose exactly eight chairs")
	if _window_panes.size() < 9:
		errors.append("broad physical glazing requires at least nine independently addressable panes")
	if _service_nodes.size() < 8:
		errors.append("maintenance/service layer is too sparse")
	var clearance := get_clearance_profile()
	if float(clearance.connector_clear_width) < 3.0 or float(clearance.corridor_clear_width) < 3.0:
		errors.append("published circulation width is not player-clear")
	if float(clearance.minimum_head_clearance) < 2.4:
		errors.append("published circulation head clearance is below avatar height")
	# The collision, performance, and lifecycle contracts are only meaningful if
	# this module rejects on them. Without these checks a drifted collision layer
	# or a blown budget is reported in the contract dictionary and validated
	# clean, so `validate_contract` would call the module valid anyway.
	var collision := get_collision_contract()
	if not bool(collision.all_layers_match_lifecycle):
		errors.append("static body collision layers differ from the current lifecycle state")
	if not bool(collision.all_masks_zero):
		errors.append("station structure must not query collision through a mask")
	if not bool(collision.all_shapes_present_and_enabled):
		errors.append("a walkable surface is missing an enabled collision shape")
	errors.append_array(get_observation_chair_material_audit().errors as PackedStringArray)
	if not bool(get_performance_contract().within_budget):
		errors.append("module component counts exceed the declared quality budget")
	var render := get_render_allocation_report()
	if not bool(render.exact_counts):
		print("STATION_HABITAT_CONSTRUCTION_ALLOCATION_REJECTION: ", JSON.stringify({
			"module_path": str(get_path()) if is_inside_tree() else str(name),
			"module_id": str(MODULE_ID),
			"render_allocation_report": render,
		}))
		errors.append("Habitat render allocations drifted from the frozen component-local roster")
	if not bool(render.renderer_buffer_matches_authored):
		errors.append("Habitat hatch-fastener renderer buffer drifted from its authored transforms")
	if not bool(render.bounds_match_authored):
		errors.append("Habitat hatch-fastener culling bounds drifted from its authored copies")
	if not bool(render.mesh_resource_matches_authored) or not bool(render.material_resource_matches_authored):
		errors.append("Habitat hatch-fastener mesh or material identity drifted")
	if not bool(render.nutrient_tank_band_renderer_buffer_matches_authored):
		errors.append("Habitat nutrient-tank-band renderer buffer drifted from its authored transforms")
	if not bool(render.nutrient_tank_band_bounds_match_authored):
		errors.append("Habitat nutrient-tank-band culling bounds drifted from its authored copies")
	if not bool(render.nutrient_tank_band_recipe_matches_authored):
		errors.append("Habitat nutrient-tank-band TorusMesh recipe drifted")
	if not bool(render.nutrient_tank_band_budget_metadata_matches_authored):
		errors.append("Habitat nutrient-tank-band torus-budget metadata drifted")
	if (
		not bool(render.nutrient_tank_band_material_matches_authored)
		or not bool(render.nutrient_tank_band_renderer_state_matches_authored)
	):
		errors.append("Habitat nutrient-tank-band material or renderer state drifted")
	if not bool(render.nutrient_tank_band_authority_clean):
		errors.append("Habitat nutrient-tank-band batch acquired semantic authority")
	if not bool(render.nutrient_valve_renderer_buffer_matches_authored):
		errors.append("Habitat nutrient-valve renderer buffer drifted from its authored transforms")
	if not bool(render.nutrient_valve_bounds_match_authored):
		errors.append("Habitat nutrient-valve culling bounds drifted from its authored copies")
	if not bool(render.nutrient_valve_recipe_matches_authored):
		errors.append("Habitat nutrient-valve TorusMesh recipe drifted")
	if not bool(render.nutrient_valve_budget_metadata_matches_authored):
		errors.append("Habitat nutrient-valve torus-budget metadata drifted")
	if (
		not bool(render.nutrient_valve_material_matches_authored)
		or not bool(render.nutrient_valve_renderer_state_matches_authored)
	):
		errors.append("Habitat nutrient-valve material or renderer state drifted")
	if not bool(render.nutrient_valve_authority_clean):
		errors.append("Habitat nutrient-valve batch acquired semantic authority")
	var collar_sharing := render.garden_column_collar_mesh_sharing as Dictionary
	if not bool(collar_sharing.valid):
		errors.append_array(collar_sharing.errors as PackedStringArray)
	var pipe_collar_sharing := render.pipe_collar_mesh_sharing as Dictionary
	if not bool(pipe_collar_sharing.valid):
		errors.append_array(pipe_collar_sharing.errors as PackedStringArray)
	if not bool(render.mess_trestle_foot_authored):
		errors.append("Habitat mess-trestle-foot batch drifted from its authored visual stock")
	var lifecycle := get_lifecycle_contract()
	if not bool(lifecycle.reversible) \
		or not bool(lifecycle.visible_matches_enabled) \
		or not bool(lifecycle.collision_matches_enabled):
		errors.append("module lifecycle state does not match the enabled flag")
	if not bool(lifecycle.process_matches_lifecycle):
		errors.append("module keeps processing while disabled")
	return errors


func audit() -> Dictionary:
	var errors := get_validation_errors()
	return {
		"schema_version": SCHEMA_VERSION,
		"valid": errors.is_empty(),
		"errors": errors,
		"module_id": MODULE_ID,
		"evidence": get_evidence_metadata(),
		"route_ids": get_route_ids(),
		"room_ids": get_room_ids(),
		"room_volumes": get_room_volumes(),
		"clearance": get_clearance_profile(),
		"bunk_count": get_bunk_count(),
		"chair_count": get_chair_count(),
		"window_pane_count": get_window_pane_count(),
		"service_detail_count": get_service_detail_count(),
		"side_branch_open": _deferred_branch_access != null \
			and not _deferred_branch_access.locked \
			and not _deferred_branch_access.deferred_access,
		"footprint": get_integration_footprint(),
	}


func get_audit_report() -> Dictionary:
	return audit().duplicate(true)


func get_component_roster() -> Dictionary:
	var roster := StationModuleContract.build_component_roster(self)
	roster["schema_version"] = SCHEMA_VERSION
	roster["module_id"] = MODULE_ID
	roster["room_count"] = get_room_ids().size()
	roster["bunk_count"] = get_bunk_count()
	roster["chair_count"] = get_chair_count()
	roster["window_pane_count"] = get_window_pane_count()
	return roster


func get_collision_contract() -> Dictionary:
	var contract := StationModuleContract.build_collision_contract(
		self, WORLD_LAYER, _module_enabled
	)
	contract["schema_version"] = SCHEMA_VERSION
	return contract


func get_authority_contract() -> Dictionary:
	var contract := StationModuleContract.build_authority_contract(self)
	contract["schema_version"] = SCHEMA_VERSION
	return contract


func get_performance_contract() -> Dictionary:
	# Budgets are this module's own policy: declared regression ceilings measured
	# against the built module, not representative-hardware performance evidence.
	# The spine carries the living quarters and garden, so its measured 1,284
	# glazing, bunk, chair, service, and planting meshes need the loosest module
	# ceiling of the four; its original mesh ceiling was 260, a figure no build
	# ever met.
	#
	# Re-frozen in the open for the habitat rooms pass, measured on the built
	# module rather than estimated:
	#
	#   mesh_instances    740 -> 1100 (built 670 -> 1074, +404)
	#   static_bodies     180 ->  165 (built 125 ->  149, +24)
	#   collision_shapes  220 ->  175 (built 131 ->  155, +24)
	#
	# Re-frozen again for the side branch, which is a fourth room rather than more
	# dressing in the existing three:
	#
	#   mesh_instances   1100 -> 1350 (built 1074 -> 1284, +210)
	#   static_bodies     165 ->  260 (built  149 ->  247, +98)
	#   collision_shapes  175 ->  270 (built  155 ->  253, +98)
	#
	# The mesh delta is +210 rather than the +350 the room first cost, because the
	# whole-scene census reached its instance ceiling while this was being built and
	# 116 pieces of repeated visual-only stock were batched into `MultiMeshInstance3D`
	# — see `_multimesh_boxes`. Nothing was removed from the room; the same geometry
	# is drawn in fewer instances.
	#
	# The collision ceilings go back up because a garden bay is unusually solid for
	# its size: a link passage and an 8.6 x 12 m floor, four walled runs with their
	# glazing, eight glazed cupola facets that are a pressure barrier like every
	# other pane in this module, a nutrient column, an eight-segment planting kerb,
	# five grow racks with two uprights and three trays each, three benches, a
	# potting bench and three nutrient tanks. Everything a player can walk into in
	# that room is solid, which is the whole reason the number moved.
	#
	# Collision closure re-measured the built counts while retaining the 260/270
	# ceilings: the clear entry leaves 245 static bodies and 258 shapes. The oculus and soil
	# each add one matching body/shape; the eight batched cap visuals add one sibling
	# body with eight exact shapes. Meshes remain 1,284 and lights remain 35.
	#
	# Re-frozen after batching the nine identical, visual-only cabinet louvres:
	#
	#   all descendant nodes       1930 -> 1922 (-8)
	#   MeshInstance3D nodes       1284 -> 1275 (-9)
	#   MultiMeshInstance3D nodes    10 ->   11 (+1)
	#   static bodies               245 ->  245 (unchanged)
	#   collision shapes            258 ->  258 (unchanged)
	#
	# The authored louvre roster, material, box extent and all nine transforms are
	# unchanged. Nine individual renderer nodes become one existing-path batch;
	# no collidable, service-roster node or evidence boundary is part of it.
	#
	# Re-frozen again after batching the twelve identical brass floor-hatch
	# fasteners. The three registered hatches and every collision/service path stay
	# ordinary nodes; only their childless visual bolt stock moves:
	#
	#   all descendant nodes       1922 -> 1911 (-11)
	#   MeshInstance3D nodes       1275 -> 1263 (-12)
	#   MultiMeshInstance3D nodes    11 ->   12 (+1)
	#   drawn visible copies        1400 -> 1400 (unchanged)
	#   surface submissions         1286 -> 1275 (-11)
	#   unique mesh/materials     359/31 -> 359/31 (unchanged)
	#
	# The mesh delta is where the living quarters went from a fit-out to a place
	# people are in: 6 bunk mouths with jambs, heads, curtains, grab handles and
	# name plates plus the berth dressing behind them (~152), a galley run with a
	# worktop, sink, urn, dispenser, stores and a hanging rail (~72), a mess table
	# with benches and what was left on it (~35), the berth roster board (~28), the
	# window ledge, floor mat and table display content (~46), and the vestibule
	# notice wall (~30). Every one of those is a small object; the module's
	# structural mesh count did not move.
	#
	# The two collision ceilings come *down* even though the built counts went up,
	# because 740/180/220 had never been measured against a build and the two body
	# ceilings had 44% and 68% of unexplained slack in them. Almost none of this
	# pass is collidable: a mug, a name card, a hung coverall and a folded blanket
	# are not things a player can walk into, and giving each one a StaticBody3D
	# would have spent the collision budget on objects nobody can touch. What did
	# get collision is what a player would otherwise walk through — the 12 mouth
	# jambs, the galley carcass, worktop and bin, the mess trestles, table top and
	# two benches, and the four kit bags on the deck.
	#
	# Re-frozen after the three identical, childless mess-table mugs moved from
	# individual renderers into one CommonMess-local batch. Their cached 32-segment
	# cylinder, plastic material and three poses are unchanged; descendants fall
	# 1870 -> 1868, MeshInstances 1211 -> 1208, MultiMeshes 28 -> 29, and geometry
	# submissions 1230 -> 1228. Drawn copies, lights, collision and authority stay
	# fixed.
	#
	# Re-frozen after the six identical galley mug cylinders moved into one
	# CommonGalley-local batch. The cached 32-segment mesh, pale-plastic material
	# and two three-high stack poses are unchanged; descendants 1861 -> 1856,
	# MeshInstances 1200 -> 1194, MultiMeshes 30 -> 31, and geometry submissions
	# 1221 -> 1216. All six visible copies remain, while collision, traversal,
	# galley dressing, its task light, room topology and gameplay authority do not
	# move.
	#
	# Re-frozen after the two identical, childless graphite feet beneath the
	# collidable mess-table trestles moved into one CommonMess-local batch. The
	# cached rounded-box mesh, material, exact poses, shadows and two drawn copies
	# are unchanged; descendants 1856 -> 1855, MeshInstances 1194 -> 1192,
	# MultiMeshes 31 -> 32, and geometry submissions 1216 -> 1215. The trestles
	# retain both collision bodies and all table support/gameplay authority.
	#
	# Re-frozen after the two anonymous garden-column collar renderers moved into
	# one visual-only batch. The first ordinary collar remains the stable capture
	# landmark and all three copies retain one copper TorusMesh. Descendants move
	# 1855 -> 1854, MeshInstances 1192 -> 1190, MultiMeshes 32 -> 33, and geometry
	# submissions 1215 -> 1214; drawn copies, collision and authority stay fixed.
	var contract := StationModuleContract.build_performance_contract(self, {
		"mesh_instances": 1350,
		"static_bodies": 260,
		# Existing 266 shapes plus one discovery shape for each of six usable bunks.
		"collision_shapes": 272,
		"labels": 25,
		# Light ceiling re-frozen in the open, 12 -> 15 -> 21. The module built 6
		# lights against that 12; the fixture pass took it to 15 — one warm
		# practical inside each of the six bunk alcoves, one cool one over the
		# common-room table display, and a wash behind each of the two room
		# legends. All shadowless and distance-faded.
		#
		# 15 -> 21 is the interior legibility pass and all six are in the
		# observation common room: the single row of three ceiling luminaires
		# becomes two rows of three (+3) in a room 10.6 m deep whose front and rear
		# thirds were outside the lamps' range entirely, and the rear glazing gets
		# a sill cove with three lamps (+3) so the window surround is lit and the
		# panes read as openings rather than as panels. Per-lamp energy comes down
		# with the overhead count (0.76 -> 0.66), so the added lights redistribute
		# this room's luminaires across its actual volume rather than adding gain;
		# see the long note in `_build_observation_common`.
		#
		# The ceiling is set at the exact built count rather than left with
		# headroom. Frame cost is unmeasured: this box renders through llvmpipe.
		#
		# 21 -> 28 -> 35. The first delta is +7 for the rooms, the second +7 for the
		# side branch garden: 1 cupola lantern on the drum axis, 3 magenta grow
		# lamps around the five racks; the entry-side rack position is deliberately
		# open, and the remaining lamps maintain the room's perimeter read; 1 spill off
		# the nutrient column's own glow tube, 1 potting-bench task light, and 1 cove
		# in the link passage.
		#
		# The garden was first built with 10 and cut to 7 while the whole-scene light
		# census was at 100% of its ceiling: three cupola downlights became one
		# lantern on the drum axis, which is within 2.70 m of all three housings, and
		# the link's sign wash came out. Three lights recovered, no room left dark.
		#
		# The +7 for the rooms, all of them a fixture that
		# has a housing and a lens drawn at it:
		#   +1 GalleyTaskLight   — the galley worktop, 3.7 m below the ceiling row
		#                          and the only working surface in the habitat.
		#   +1 MessPendantLight  — a pendant on a real 2.04 m drop over the mess
		#                          table, in the room's starboard forward quadrant,
		#                          which both ceiling rows sit on the centreline of
		#                          and reach only with their tails.
		#   +1 RosterBoardLamp   — the berth roster board, same treatment the two
		#                          existing room legends already get.
		#   +1 NoticeBoardLamp   — the vestibule notice wall, likewise.
		#   +3 CabinetStatusWash — one per service cabinet. Found by standing in a
		#                          bunk and looking outboard: the three cabinets sit
		#                          on the port wall 5.5 m off the centreline and the
		#                          corridor pool lights reach 5.4 m from x = 0, so
		#                          the outboard wall of all three port alcoves was
		#                          outside every light in the module. Their emissive
		#                          status lens was lighting nothing, which is the
		#                          exact case the helper below was written for.
		# Still exact, still shadowless, still distance-faded, and all seven are
		# `_fixture_practical` so they carry their own fixture's hue and fall off
		# steeply. None of them raises the room's overall level; each one lights an
		# object that previously had a lit-looking fixture above it casting nothing.
		"lights": 35,
		"process_loops": 1,
		"physics_process_loops": 1,
	})
	contract["schema_version"] = SCHEMA_VERSION
	return contract


func get_render_allocation_report() -> Dictionary:
	var mesh_nodes := find_children("*", "MeshInstance3D", true, false)
	var batch_nodes := find_children("*", "MultiMeshInstance3D", true, false)
	var drawn_copies := 0
	var submissions := 0
	var mesh_resource_ids := {}
	var material_resource_ids := {}
	var multimesh_resource_ids := {}
	for raw_node in mesh_nodes:
		var instance := raw_node as MeshInstance3D
		if instance.mesh == null:
			continue
		mesh_resource_ids[instance.mesh.get_instance_id()] = true
		for surface_index in instance.mesh.get_surface_count():
			var material := instance.get_active_material(surface_index)
			if material != null:
				material_resource_ids[material.get_instance_id()] = true
		if instance.name == &"ChairRenderBatch":
			for part: Dictionary in StationDressingBatch.authored_piece_index(instance):
				var source_mesh := part.get("mesh") as Mesh
				if source_mesh != null:
					mesh_resource_ids[source_mesh.get_instance_id()] = true
		if not instance.visible:
			continue
		drawn_copies += 1
		submissions += instance.mesh.get_surface_count()
	for raw_node in batch_nodes:
		var batch := raw_node as MultiMeshInstance3D
		if batch.multimesh == null or batch.multimesh.mesh == null:
			continue
		var visible_copies := batch.multimesh.visible_instance_count
		if visible_copies < 0:
			visible_copies = batch.multimesh.instance_count
		drawn_copies += visible_copies
		submissions += batch.multimesh.mesh.get_surface_count()
		mesh_resource_ids[batch.multimesh.mesh.get_instance_id()] = true
		multimesh_resource_ids[batch.multimesh.get_instance_id()] = true
		if batch.material_override != null:
			material_resource_ids[batch.material_override.get_instance_id()] = true

	# The world folds anonymous sibling dressing into merged renderers after this
	# module has finished building (`StationDressingBatch`). The roster frozen
	# below is what this module *allocates*, so each batch is put back as the
	# renderers, copies, submissions and resources it stands in for. The delta is
	# zero on a module built without that pass, which is how every module test
	# builds it.
	var authored := StationDressingBatch.authored_render_census_delta(self)
	var mesh_instance_count := mesh_nodes.size() + int(authored.renderer_nodes)
	drawn_copies += int(authored.drawn_copies)
	submissions += int(authored.surface_submissions)
	for retired_id in authored.retired_mesh_resource_ids as PackedInt64Array:
		mesh_resource_ids.erase(retired_id)
	for mesh_id in authored.mesh_resource_ids as PackedInt64Array:
		mesh_resource_ids[mesh_id] = true
	for material_id in authored.material_resource_ids as PackedInt64Array:
		material_resource_ids[material_id] = true

	var expected_buffer := _encode_multimesh_transforms(_hatch_fastener_transforms)
	var buffer_matches := (
		is_instance_valid(_hatch_fastener_batch)
		and _hatch_fastener_batch.multimesh != null
		and _hatch_fastener_batch.multimesh.buffer == expected_buffer
	)
	var bounds_match := false
	var mesh_matches := false
	var material_matches := false
	if is_instance_valid(_hatch_fastener_batch) and _hatch_fastener_batch.multimesh != null:
		var multi := _hatch_fastener_batch.multimesh
		if multi.mesh != null:
			bounds_match = multi.custom_aabb.is_equal_approx(
				_transformed_mesh_bounds(multi.mesh.get_aabb(), _hatch_fastener_transforms)
			)
		mesh_matches = multi.mesh == _hatch_fastener_mesh
		material_matches = StationSurfaceKit.panel_material_matches_source(_hatch_fastener_batch.material_override, _materials.get("brass"))

	var nutrient_expected_buffer := _encode_multimesh_transforms(
		_nutrient_tank_band_transforms
	)
	var nutrient_buffer_matches := (
		is_instance_valid(_nutrient_tank_band_batch)
		and _nutrient_tank_band_batch.multimesh != null
		and _nutrient_tank_band_batch.multimesh.buffer == nutrient_expected_buffer
	)
	var nutrient_bounds_match := false
	var nutrient_recipe_matches := false
	var nutrient_budget_metadata_matches := false
	var nutrient_material_matches := false
	var nutrient_renderer_state_matches := false
	var nutrient_authority_clean := false
	if (
		is_instance_valid(_nutrient_tank_band_batch)
		and _nutrient_tank_band_batch.multimesh != null
	):
		var nutrient_multi := _nutrient_tank_band_batch.multimesh
		if nutrient_multi.mesh != null:
			nutrient_bounds_match = nutrient_multi.custom_aabb.is_equal_approx(
				_transformed_mesh_bounds(
					nutrient_multi.mesh.get_aabb(),
					_nutrient_tank_band_transforms
				)
			)
		var torus := nutrient_multi.mesh as TorusMesh
		nutrient_recipe_matches = (
			torus != null
			and torus == _nutrient_tank_band_mesh
			and is_equal_approx(torus.inner_radius, NUTRIENT_TANK_BAND_INNER_RADIUS)
			and is_equal_approx(torus.outer_radius, NUTRIENT_TANK_BAND_OUTER_RADIUS)
			and torus.rings == NUTRIENT_TANK_BAND_BUDGETED_RINGS
			and torus.ring_segments == NUTRIENT_TANK_BAND_BUDGETED_RING_SEGMENTS
			and torus.get_surface_count() == 1
		)
		if torus != null:
			var nutrient_mesh_metadata := torus.get_meta_list()
			var nutrient_authored_tessellation: Variant = torus.get_meta(
				TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
			)
			nutrient_budget_metadata_matches = (
				nutrient_authored_tessellation is Vector2i
				and nutrient_authored_tessellation == Vector2i(
					NUTRIENT_TANK_BAND_RINGS,
					NUTRIENT_TANK_BAND_RING_SEGMENTS
				)
				and nutrient_mesh_metadata.size() == 1
				and nutrient_mesh_metadata.has(TorusGeometryBudget.AUTHORED_META)
			)
		nutrient_material_matches = (
			StationSurfaceKit.panel_material_matches_source(_nutrient_tank_band_batch.material_override, _materials.get("copper"))
		)
		nutrient_renderer_state_matches = (
			nutrient_multi.instance_count == NUTRIENT_TANK_BAND_COPY_COUNT
			and nutrient_multi.visible_instance_count == -1
			and _nutrient_tank_band_batch.cast_shadow
				== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and _nutrient_tank_band_batch.layers == 1
			and _nutrient_tank_band_batch.visible
		)
		var allowed_metadata := {
			&"visual_detail_only": true,
			&"authored_source_name": true,
			&"authored_instance_transforms": true,
		}
		var metadata_clean := true
		for metadata_key in _nutrient_tank_band_batch.get_meta_list():
			metadata_clean = metadata_clean and allowed_metadata.has(metadata_key)
		nutrient_authority_clean = (
			_nutrient_tank_band_batch.get_script() == null
			and _nutrient_tank_band_batch.get_groups().is_empty()
			and _nutrient_tank_band_batch.get_child_count() == 0
			and metadata_clean
			and bool(_nutrient_tank_band_batch.get_meta("visual_detail_only", false))
			and StringName(_nutrient_tank_band_batch.get_meta("authored_source_name", &""))
				== &"NutrientTankBand"
		)

	var valve_expected_buffer := _encode_multimesh_transforms(_nutrient_valve_transforms)
	var valve_buffer_matches := (
		is_instance_valid(_nutrient_valve_batch)
		and _nutrient_valve_batch.multimesh != null
		and _nutrient_valve_batch.multimesh.buffer == valve_expected_buffer
	)
	var valve_bounds_match := false
	var valve_recipe_matches := false
	var valve_budget_metadata_matches := false
	var valve_material_matches := false
	var valve_renderer_state_matches := false
	var valve_authority_clean := false
	if is_instance_valid(_nutrient_valve_batch) and _nutrient_valve_batch.multimesh != null:
		var valve_multi := _nutrient_valve_batch.multimesh
		if valve_multi.mesh != null:
			valve_bounds_match = valve_multi.custom_aabb.is_equal_approx(
				_transformed_mesh_bounds(
					valve_multi.mesh.get_aabb(),
					_nutrient_valve_transforms
				)
			)
		var valve_torus := valve_multi.mesh as TorusMesh
		valve_recipe_matches = (
			valve_torus != null
			and valve_torus == _nutrient_valve_mesh
			and is_equal_approx(valve_torus.inner_radius, NUTRIENT_VALVE_INNER_RADIUS)
			and is_equal_approx(valve_torus.outer_radius, NUTRIENT_VALVE_OUTER_RADIUS)
			and valve_torus.rings == NUTRIENT_VALVE_BUDGETED_RINGS
			and valve_torus.ring_segments == NUTRIENT_VALVE_BUDGETED_RING_SEGMENTS
			and valve_torus.get_surface_count() == 1
		)
		if valve_torus != null:
			var valve_mesh_metadata := valve_torus.get_meta_list()
			var valve_authored_tessellation: Variant = valve_torus.get_meta(
				TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
			)
			valve_budget_metadata_matches = (
				valve_authored_tessellation is Vector2i
				and valve_authored_tessellation == Vector2i(
					NUTRIENT_VALVE_RINGS,
					NUTRIENT_VALVE_RING_SEGMENTS
				)
				and valve_mesh_metadata.size() == 1
				and valve_mesh_metadata.has(TorusGeometryBudget.AUTHORED_META)
			)
		valve_material_matches = StationSurfaceKit.panel_material_matches_source(_nutrient_valve_batch.material_override, _materials.get("red"))
		valve_renderer_state_matches = (
			valve_multi.instance_count == NUTRIENT_VALVE_COPY_COUNT
			and valve_multi.visible_instance_count == -1
			and _nutrient_valve_batch.cast_shadow
				== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and _nutrient_valve_batch.layers == 1
			and _nutrient_valve_batch.visible
		)
		var allowed_valve_metadata := {
			&"visual_detail_only": true,
			&"authored_source_name": true,
			&"authored_instance_transforms": true,
		}
		var valve_metadata_clean := true
		for metadata_key in _nutrient_valve_batch.get_meta_list():
			valve_metadata_clean = valve_metadata_clean and allowed_valve_metadata.has(
				metadata_key
			)
		valve_authority_clean = (
			_nutrient_valve_batch.get_script() == null
			and _nutrient_valve_batch.get_groups().is_empty()
			and _nutrient_valve_batch.get_child_count() == 0
			and valve_metadata_clean
			and bool(_nutrient_valve_batch.get_meta("visual_detail_only", false))
			and StringName(_nutrient_valve_batch.get_meta("authored_source_name", &""))
				== &"NutrientValve"
		)
	var collar_sharing := _inspect_garden_column_collar_mesh_sharing()
	var pipe_collar_sharing := _inspect_pipe_collar_mesh_sharing()
	var garden_bench_leg_batching := _inspect_garden_bench_leg_batching()
	var garden_rack_crown_authored: bool = (
		is_instance_valid(_garden_rack_crown_batch)
		and _garden_rack_crown_batch.multimesh != null
		and _garden_rack_crown_batch.multimesh.instance_count
			== GARDEN_RACK_CROWN_COPY_COUNT
		and _garden_rack_crown_batch.multimesh.visible_instance_count == -1
		and _garden_rack_crown_batch.multimesh.mesh != null
		and _garden_rack_crown_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.13, 0.12, 1.86)
		)
		and _garden_rack_crown_batch.multimesh.buffer == _encode_multimesh_transforms(
			_garden_rack_crown_transforms
		)
		and _garden_rack_crown_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_garden_rack_crown_batch.multimesh.mesh.get_aabb(),
				_garden_rack_crown_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_garden_rack_crown_batch.material_override, _materials.get("structural"))
		and _garden_rack_crown_batch.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _garden_rack_crown_batch.layers == 1
		and _garden_rack_crown_batch.get_child_count() == 0
		and _garden_rack_crown_batch.get_script() == null
		and _garden_rack_crown_batch.get_groups().is_empty()
		and bool(_garden_rack_crown_batch.get_meta("visual_detail_only", false))
		and StringName(_garden_rack_crown_batch.get_meta("authored_source_name", &""))
			== &"RackCrown"
	)
	var common_ceiling_light_body_authored := false
	if (
		is_instance_valid(_common_ceiling_light_body_batch)
		and _common_ceiling_light_body_batch.multimesh != null
	):
		var common_light_multi := _common_ceiling_light_body_batch.multimesh
		common_ceiling_light_body_authored = (
			common_light_multi.instance_count == COMMON_CEILING_LIGHT_BODY_COPY_COUNT
			and common_light_multi.visible_instance_count == -1
			and common_light_multi.mesh != null
			and common_light_multi.mesh.get_aabb().size.is_equal_approx(
				Vector3(1.95, 0.12, 0.46)
			)
			and common_light_multi.buffer == _encode_multimesh_transforms(
				_common_ceiling_light_body_transforms
			)
			and common_light_multi.custom_aabb.is_equal_approx(
				_transformed_mesh_bounds(
					common_light_multi.mesh.get_aabb(),
					_common_ceiling_light_body_transforms
				)
			)
			and StationSurfaceKit.panel_material_matches_source(_common_ceiling_light_body_batch.material_override, _materials.get("graphite"))
			and _common_ceiling_light_body_batch.cast_shadow
				== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and _common_ceiling_light_body_batch.layers == 1
			and _common_ceiling_light_body_batch.visible
			and _common_ceiling_light_body_batch.get_child_count() == 0
			and _common_ceiling_light_body_batch.get_script() == null
			and _common_ceiling_light_body_batch.get_groups().is_empty()
			and bool(_common_ceiling_light_body_batch.get_meta("visual_detail_only", false))
			and StringName(_common_ceiling_light_body_batch.get_meta("authored_source_name", &""))
				== &"CeilingLightBody"
		)
	var deck_seam_authored: bool = (
		is_instance_valid(_corridor_deck_seam_batch)
		and _corridor_deck_seam_batch.multimesh != null
		and _corridor_deck_seam_batch.multimesh.instance_count == CORRIDOR_DECK_SEAM_COPY_COUNT
		and _corridor_deck_seam_batch.multimesh.mesh != null
		and _corridor_deck_seam_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(4.2, 0.02, 0.045)
		)
		and StationSurfaceKit.panel_material_matches_source(_corridor_deck_seam_batch.material_override, _materials.get("teal_dim"))
		and (_corridor_deck_seam_batch.get_meta("authored_instance_transforms", []) as Array).size()
			== CORRIDOR_DECK_SEAM_COPY_COUNT
		and _corridor_deck_seam_batch.get_child_count() == 0
		and _corridor_deck_seam_batch.get_script() == null
	)
	var galley_door_pull_authored: bool = (
		is_instance_valid(_galley_door_pull_batch)
		and _galley_door_pull_batch.multimesh != null
		and _galley_door_pull_batch.multimesh.instance_count == GALLEY_DOOR_PULL_COPY_COUNT
		and _galley_door_pull_batch.multimesh.visible_instance_count == -1
		and _galley_door_pull_batch.multimesh.mesh != null
		and _galley_door_pull_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.045, 0.045, 0.34)
		)
		and _galley_door_pull_batch.multimesh.buffer == _encode_multimesh_transforms(
			_galley_door_pull_transforms
		)
		and _galley_door_pull_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_galley_door_pull_batch.multimesh.mesh.get_aabb(),
				_galley_door_pull_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_galley_door_pull_batch.material_override, _materials.get("brass"))
		and _galley_door_pull_batch.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _galley_door_pull_batch.layers == 1
		and _galley_door_pull_batch.get_child_count() == 0
		and bool(_galley_door_pull_batch.get_meta("visual_detail_only", false))
		and StringName(_galley_door_pull_batch.get_meta("authored_source_name", &""))
			== &"GalleyDoorPull"
	)
	var galley_mug_authored: bool = (
		is_instance_valid(_galley_mug_batch)
		and _galley_mug_batch.multimesh != null
		and _galley_mug_batch.multimesh.instance_count == GALLEY_MUG_COPY_COUNT
		and _galley_mug_batch.multimesh.visible_instance_count == -1
		and _galley_mug_batch.multimesh.mesh != null
		and _galley_mug_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.10, 0.104, 0.10)
		)
		and _galley_mug_batch.multimesh.buffer == _encode_multimesh_transforms(
			_galley_mug_transforms
		)
		and _galley_mug_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_galley_mug_batch.multimesh.mesh.get_aabb(), _galley_mug_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_galley_mug_batch.material_override, _materials.get("plastic_pale"))
		and _galley_mug_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _galley_mug_batch.layers == 1
		and _galley_mug_batch.visible
		and _galley_mug_batch.get_child_count() == 0
		and _galley_mug_batch.get_script() == null
		and _galley_mug_batch.get_groups().is_empty()
		and bool(_galley_mug_batch.get_meta("visual_detail_only", false))
		and StringName(_galley_mug_batch.get_meta("authored_source_name", &""))
			== &"GalleyMug"
	)
	var potting_pull_authored: bool = (
		is_instance_valid(_potting_pull_batch)
		and _potting_pull_batch.multimesh != null
		and _potting_pull_batch.multimesh.instance_count == POTTING_PULL_COPY_COUNT
		and _potting_pull_batch.multimesh.visible_instance_count == -1
		and _potting_pull_batch.multimesh.mesh != null
		and _potting_pull_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.30, 0.045, 0.045)
		)
		and _potting_pull_batch.multimesh.buffer == _encode_multimesh_transforms(
			_potting_pull_transforms
		)
		and _potting_pull_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_potting_pull_batch.multimesh.mesh.get_aabb(), _potting_pull_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_potting_pull_batch.material_override, _materials.get("brass"))
		and _potting_pull_batch.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _potting_pull_batch.layers == 1
		and _potting_pull_batch.get_child_count() == 0
		and _potting_pull_batch.get_script() == null
		and _potting_pull_batch.get_groups().is_empty()
		and bool(_potting_pull_batch.get_meta("visual_detail_only", false))
		and StringName(_potting_pull_batch.get_meta("authored_source_name", &""))
			== &"PottingPull"
	)
	var mess_bench_leg_authored: bool = (
		is_instance_valid(_mess_bench_leg_batch)
		and _mess_bench_leg_batch.multimesh != null
		and _mess_bench_leg_batch.multimesh.instance_count == MESS_BENCH_LEG_COPY_COUNT
		and _mess_bench_leg_batch.multimesh.visible_instance_count == -1
		and _mess_bench_leg_batch.multimesh.mesh != null
		and _mess_bench_leg_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.38, 0.39, 0.10)
		)
		and _mess_bench_leg_batch.multimesh.buffer == _encode_multimesh_transforms(
			_mess_bench_leg_transforms
		)
		and _mess_bench_leg_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_mess_bench_leg_batch.multimesh.mesh.get_aabb(), _mess_bench_leg_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_mess_bench_leg_batch.material_override, _materials.get("structural"))
		and _mess_bench_leg_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _mess_bench_leg_batch.layers == 1
		and _mess_bench_leg_batch.get_child_count() == 0
		and _mess_bench_leg_batch.get_script() == null
		and _mess_bench_leg_batch.get_groups().is_empty()
		and bool(_mess_bench_leg_batch.get_meta("visual_detail_only", false))
		and StringName(_mess_bench_leg_batch.get_meta("authored_source_name", &""))
			== &"MessBenchLeg"
	)
	var mess_trestle_foot_authored: bool = (
		is_instance_valid(_mess_trestle_foot_batch)
		and _mess_trestle_foot_batch.multimesh != null
		and _mess_trestle_foot_transforms.size() == MESS_TRESTLE_FOOT_COPY_COUNT
		and _mess_trestle_foot_batch.multimesh.instance_count
			== MESS_TRESTLE_FOOT_COPY_COUNT
		and _mess_trestle_foot_batch.multimesh.visible_instance_count == -1
		and _mess_trestle_foot_batch.multimesh.mesh != null
		and _mess_trestle_foot_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.92, 0.07, 0.20)
		)
		and _mess_trestle_foot_batch.multimesh.buffer == _encode_multimesh_transforms(
			_mess_trestle_foot_transforms
		)
		and _mess_trestle_foot_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_mess_trestle_foot_batch.multimesh.mesh.get_aabb(),
				_mess_trestle_foot_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_mess_trestle_foot_batch.material_override, _materials.get("graphite"))
		and _mess_trestle_foot_batch.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _mess_trestle_foot_batch.layers == 1
		and _mess_trestle_foot_batch.get_child_count() == 0
		and _mess_trestle_foot_batch.get_script() == null
		and _mess_trestle_foot_batch.get_groups().is_empty()
		and bool(_mess_trestle_foot_batch.get_meta("visual_detail_only", false))
		and StringName(_mess_trestle_foot_batch.get_meta("authored_source_name", &""))
			== &"MessTrestleFoot"
	)
	var mess_mug_authored: bool = (
		is_instance_valid(_mess_mug_batch)
		and _mess_mug_batch.multimesh != null
		and _mess_mug_batch.multimesh.instance_count == MESS_MUG_COPY_COUNT
		and _mess_mug_batch.multimesh.visible_instance_count == -1
		and _mess_mug_batch.multimesh.mesh != null
		and _mess_mug_batch.multimesh.mesh.get_aabb().size.is_equal_approx(
			Vector3(0.096, 0.105, 0.096)
		)
		and _mess_mug_batch.multimesh.buffer == _encode_multimesh_transforms(
			_mess_mug_transforms
		)
		and _mess_mug_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_mess_mug_batch.multimesh.mesh.get_aabb(), _mess_mug_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_mess_mug_batch.material_override, _materials.get("plastic_pale"))
		and _mess_mug_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _mess_mug_batch.layers == 1
		and _mess_mug_batch.get_child_count() == 0
		and _mess_mug_batch.get_script() == null
		and _mess_mug_batch.get_groups().is_empty()
		and bool(_mess_mug_batch.get_meta("visual_detail_only", false))
		and StringName(_mess_mug_batch.get_meta("authored_source_name", &""))
			== &"MessMug"
	)
	var berth_boot_authored: bool = (
		is_instance_valid(_berth_boot_batch)
		and _berth_boot_batch.multimesh != null
		and _berth_boot_batch.multimesh.instance_count == BERTH_BOOT_COPY_COUNT
		and _berth_boot_batch.multimesh.visible_instance_count == -1
		and _berth_boot_batch.multimesh.mesh != null
		and _berth_boot_batch.multimesh.mesh == _rounded_box_mesh(Vector3(0.14, 0.155, 0.32))
		and _berth_boot_batch.multimesh.buffer == _encode_multimesh_transforms(
			_berth_boot_transforms
		)
		and _berth_boot_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_berth_boot_batch.multimesh.mesh.get_aabb(), _berth_boot_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_berth_boot_batch.material_override, _materials.get("leather"))
		and _berth_boot_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _berth_boot_batch.layers == 1
		and _berth_boot_batch.get_child_count() == 0
		and _berth_boot_batch.get_script() == null
		and _berth_boot_batch.get_groups().is_empty()
		and bool(_berth_boot_batch.get_meta("visual_detail_only", false))
		and StringName(_berth_boot_batch.get_meta("authored_source_name", &"")) == &"BerthBoot"
	)
	var common_ceiling_light_lens_authored: bool = (
		is_instance_valid(_common_ceiling_light_lens_batch)
		and _common_ceiling_light_lens_batch.multimesh != null
		and _common_ceiling_light_lens_batch.multimesh.instance_count == COMMON_CEILING_LIGHT_LENS_COPY_COUNT
		and _common_ceiling_light_lens_batch.multimesh.visible_instance_count == -1
		and _common_ceiling_light_lens_batch.multimesh.mesh == _rounded_box_mesh(Vector3(1.55, 0.035, 0.2))
		and _common_ceiling_light_lens_batch.multimesh.buffer == _encode_multimesh_transforms(
			_common_ceiling_light_lens_transforms
		)
		and _common_ceiling_light_lens_batch.multimesh.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(
				_common_ceiling_light_lens_batch.multimesh.mesh.get_aabb(), _common_ceiling_light_lens_transforms
			)
		)
		and StationSurfaceKit.panel_material_matches_source(_common_ceiling_light_lens_batch.material_override, _materials.get("warm_light"))
		and _common_ceiling_light_lens_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _common_ceiling_light_lens_batch.layers == 1
		and _common_ceiling_light_lens_batch.lod_bias == 1.0
		and _common_ceiling_light_lens_batch.visible
		and _common_ceiling_light_lens_batch.get_child_count() == 0
		and _common_ceiling_light_lens_batch.get_script() == null
		and _common_ceiling_light_lens_batch.get_groups().is_empty()
		and bool(_common_ceiling_light_lens_batch.get_meta("visual_detail_only", false))
		and StringName(_common_ceiling_light_lens_batch.get_meta("authored_source_name", &"")) == &"CeilingLightLens"
	)
	var descendant_count := _render_descendant_count()
	var exact_counts: bool = (
		descendant_count == RENDER_DESCENDANT_COUNT
		and mesh_instance_count == RENDER_MESH_INSTANCE_COUNT
		and batch_nodes.size() == RENDER_MULTIMESH_BATCH_COUNT
		and drawn_copies == RENDER_DRAWN_COPY_COUNT
		and submissions == RENDER_GEOMETRY_SUBMISSION_COUNT
		and mesh_resource_ids.size() == RENDER_UNIQUE_MESH_RESOURCE_COUNT
		and material_resource_ids.size() == RENDER_UNIQUE_MATERIAL_RESOURCE_COUNT
		and multimesh_resource_ids.size() == RENDER_UNIQUE_MULTIMESH_RESOURCE_COUNT
		and _hatch_fastener_transforms.size() == HATCH_FASTENER_COPY_COUNT
		and _nutrient_tank_band_transforms.size() == NUTRIENT_TANK_BAND_COPY_COUNT
		and _nutrient_valve_transforms.size() == NUTRIENT_VALVE_COPY_COUNT
		and bool(garden_bench_leg_batching.valid)
		and _garden_rack_crown_transforms.size() == GARDEN_RACK_CROWN_COPY_COUNT
		and garden_rack_crown_authored
		and _common_ceiling_light_body_transforms.size()
			== COMMON_CEILING_LIGHT_BODY_COPY_COUNT
		and common_ceiling_light_body_authored
		and common_ceiling_light_lens_authored
		and _corridor_deck_seam_transforms.size() == CORRIDOR_DECK_SEAM_COPY_COUNT
		and deck_seam_authored
		and _galley_door_pull_transforms.size() == GALLEY_DOOR_PULL_COPY_COUNT
		and galley_door_pull_authored
		and _galley_mug_transforms.size() == GALLEY_MUG_COPY_COUNT
		and galley_mug_authored
		and _potting_pull_transforms.size() == POTTING_PULL_COPY_COUNT
		and potting_pull_authored
		and _mess_bench_leg_transforms.size() == MESS_BENCH_LEG_COPY_COUNT
		and mess_bench_leg_authored
		and mess_trestle_foot_authored
		and _mess_mug_transforms.size() == MESS_MUG_COPY_COUNT
		and mess_mug_authored
		and _berth_boot_transforms.size() == BERTH_BOOT_COPY_COUNT
		and berth_boot_authored
	)
	if not exact_counts:
		var diagnostic_canonical_ids := {}
		var diagnostic_proxy_ids := {}
		var diagnostic_unresolved_ids := []
		for diagnostic_raw_id in material_resource_ids:
			var diagnostic_actual := instance_from_id(int(diagnostic_raw_id)) as Material
			if diagnostic_actual == null:
				diagnostic_unresolved_ids.append(diagnostic_raw_id)
				continue
			var diagnostic_source := StationSurfaceKit.get_panel_source_material(diagnostic_actual)
			if diagnostic_source == null:
				diagnostic_unresolved_ids.append(diagnostic_raw_id)
				continue
			var diagnostic_source_id := diagnostic_source.get_instance_id()
			if not diagnostic_canonical_ids.has(diagnostic_source_id):
				diagnostic_canonical_ids[diagnostic_source_id] = []
			(diagnostic_canonical_ids[diagnostic_source_id] as Array).append(diagnostic_raw_id)
			if diagnostic_actual != diagnostic_source:
				diagnostic_proxy_ids[diagnostic_raw_id] = true
		var diagnostic_aliases := {}
		for diagnostic_source_id in diagnostic_canonical_ids:
			if (diagnostic_canonical_ids[diagnostic_source_id] as Array).size() > 1:
				diagnostic_aliases[diagnostic_source_id] = diagnostic_canonical_ids[diagnostic_source_id]
		print("STATION_HABITAT_CONSTRUCTION_MATERIAL_IDENTITY_REJECTION: ", JSON.stringify({
			"module_path": str(get_path()) if is_inside_tree() else str(name),
			"observed_material_id_count": material_resource_ids.size(),
			"canonical_native_material_id_count": diagnostic_canonical_ids.size(),
			"distinct_proxy_material_id_count": diagnostic_proxy_ids.size(),
			"canonical_id_to_multiple_raw_ids": diagnostic_aliases,
			"unresolved_material_ids": diagnostic_unresolved_ids,
		}))
	return {
		"schema_version": 1,
		"common_ceiling_light_lens_authored": common_ceiling_light_lens_authored,
		"descendant_nodes": descendant_count,
		"mesh_instances": mesh_instance_count,
		"multimesh_batches": batch_nodes.size(),
		"multimesh_resources": multimesh_resource_ids.size(),
		"drawn_copies": drawn_copies,
		"geometry_submissions": submissions,
		"geometry_submissions_before_common_ceiling_light_body_batch": (
			PRE_COMMON_CEILING_LIGHT_BODY_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_common_ceiling_light_body_batch": (
			COMMON_CEILING_LIGHT_BODY_COPY_COUNT - 1
		),
		"common_ceiling_light_body_legacy_renderer_nodes": (
			COMMON_CEILING_LIGHT_BODY_COPY_COUNT
		),
		"common_ceiling_light_body_renderer_nodes": (
			1 if common_ceiling_light_body_authored else 0
		),
		"common_ceiling_light_body_legacy_submissions": (
			COMMON_CEILING_LIGHT_BODY_COPY_COUNT
		),
		"common_ceiling_light_body_submissions": (
			1 if common_ceiling_light_body_authored else 0
		),
		"common_ceiling_light_body_copies": _common_ceiling_light_body_transforms.size(),
		"common_ceiling_light_body_authored": common_ceiling_light_body_authored,
		"geometry_submissions_before_deck_seam_batch": PRE_DECK_SEAM_GEOMETRY_SUBMISSION_COUNT,
		"geometry_submissions_removed_by_deck_seam_batch": (
			PRE_DECK_SEAM_GEOMETRY_SUBMISSION_COUNT
			- PRE_COMMON_CEILING_LIGHT_BODY_GEOMETRY_SUBMISSION_COUNT
		),
		"corridor_deck_seam_legacy_submissions": CORRIDOR_DECK_SEAM_COPY_COUNT,
		"corridor_deck_seam_submissions": 1 if deck_seam_authored else 0,
		"corridor_deck_seam_copies": _corridor_deck_seam_transforms.size(),
		"corridor_deck_seam_authored": deck_seam_authored,
		"geometry_submissions_before_galley_door_pull_batch": (
			PRE_GALLEY_DOOR_PULL_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_galley_door_pull_batch": (
			GALLEY_DOOR_PULL_COPY_COUNT - 1
		),
		"galley_door_pull_legacy_renderer_nodes": GALLEY_DOOR_PULL_COPY_COUNT,
		"galley_door_pull_renderer_nodes": 1 if galley_door_pull_authored else 0,
		"galley_door_pull_legacy_submissions": GALLEY_DOOR_PULL_COPY_COUNT,
		"galley_door_pull_submissions": 1 if galley_door_pull_authored else 0,
		"galley_door_pull_copies": _galley_door_pull_transforms.size(),
		"galley_door_pull_authored": galley_door_pull_authored,
		"authored_galley_door_pull_transforms": _galley_door_pull_transforms.duplicate(),
		"galley_mug_legacy_renderer_nodes": GALLEY_MUG_COPY_COUNT,
		"galley_mug_renderer_nodes": 1 if galley_mug_authored else 0,
		"galley_mug_legacy_submissions": GALLEY_MUG_COPY_COUNT,
		"galley_mug_submissions": 1 if galley_mug_authored else 0,
		"galley_mug_copies": _galley_mug_transforms.size(),
		"galley_mug_authored": galley_mug_authored,
		"geometry_submissions_before_galley_mug_batch": (
			PRE_GALLEY_MUG_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_galley_mug_batch": GALLEY_MUG_COPY_COUNT - 1,
		"authored_galley_mug_transforms": _galley_mug_transforms.duplicate(),
		"potting_pull_legacy_renderer_nodes": POTTING_PULL_COPY_COUNT,
		"potting_pull_renderer_nodes": 1 if potting_pull_authored else 0,
		"potting_pull_legacy_submissions": POTTING_PULL_COPY_COUNT,
		"potting_pull_submissions": 1 if potting_pull_authored else 0,
		"potting_pull_copies": _potting_pull_transforms.size(),
		"potting_pull_authored": potting_pull_authored,
		"authored_potting_pull_transforms": _potting_pull_transforms.duplicate(),
		"mess_bench_leg_legacy_renderer_nodes": MESS_BENCH_LEG_COPY_COUNT,
		"mess_bench_leg_renderer_nodes": 1 if mess_bench_leg_authored else 0,
		"mess_bench_leg_legacy_submissions": MESS_BENCH_LEG_COPY_COUNT,
		"mess_bench_leg_submissions": 1 if mess_bench_leg_authored else 0,
		"mess_bench_leg_copies": _mess_bench_leg_transforms.size(),
		"mess_bench_leg_authored": mess_bench_leg_authored,
		"geometry_submissions_before_mess_bench_leg_batch": (
			PRE_MESS_BENCH_LEG_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_mess_bench_leg_batch": (
			MESS_BENCH_LEG_COPY_COUNT - 1
		),
		"authored_mess_bench_leg_transforms": _mess_bench_leg_transforms.duplicate(),
		"mess_trestle_foot_legacy_renderer_nodes": MESS_TRESTLE_FOOT_COPY_COUNT,
		"mess_trestle_foot_renderer_nodes": 1 if mess_trestle_foot_authored else 0,
		"mess_trestle_foot_legacy_submissions": MESS_TRESTLE_FOOT_COPY_COUNT,
		"mess_trestle_foot_submissions": 1 if mess_trestle_foot_authored else 0,
		"mess_trestle_foot_copies": _mess_trestle_foot_transforms.size(),
		"mess_trestle_foot_authored": mess_trestle_foot_authored,
		"authored_mess_trestle_foot_transforms": (
			_mess_trestle_foot_transforms.duplicate()
		),
		"mess_mug_legacy_renderer_nodes": MESS_MUG_COPY_COUNT,
		"mess_mug_renderer_nodes": 1 if mess_mug_authored else 0,
		"mess_mug_legacy_submissions": MESS_MUG_COPY_COUNT,
		"mess_mug_submissions": 1 if mess_mug_authored else 0,
		"mess_mug_copies": _mess_mug_transforms.size(),
		"mess_mug_authored": mess_mug_authored,
		"geometry_submissions_before_mess_mug_batch": (
			PRE_MESS_MUG_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_mess_mug_batch": MESS_MUG_COPY_COUNT - 1,
		"authored_mess_mug_transforms": _mess_mug_transforms.duplicate(),
		"garden_rack_crown_legacy_renderer_nodes": GARDEN_RACK_CROWN_COPY_COUNT,
		"garden_rack_crown_renderer_nodes": 1 if garden_rack_crown_authored else 0,
		"garden_rack_crown_legacy_submissions": GARDEN_RACK_CROWN_COPY_COUNT,
		"garden_rack_crown_submissions": 1 if garden_rack_crown_authored else 0,
		"garden_rack_crown_legacy_mesh_resources": GARDEN_RACK_CROWN_COPY_COUNT,
		"garden_rack_crown_mesh_resources": 1 if garden_rack_crown_authored else 0,
		"garden_rack_crown_copies": _garden_rack_crown_transforms.size(),
		"garden_rack_crown_authored": garden_rack_crown_authored,
		"geometry_submissions_before_garden_rack_crown_batch": (
			PRE_GARDEN_RACK_CROWN_GEOMETRY_SUBMISSION_COUNT
		),
		"geometry_submissions_removed_by_garden_rack_crown_batch": (
			GARDEN_RACK_CROWN_COPY_COUNT - 1
		),
		"authored_garden_rack_crown_transforms": (
			_garden_rack_crown_transforms.duplicate()
		),
		"unique_mesh_resources": mesh_resource_ids.size(),
		"unique_material_resources": material_resource_ids.size(),
		"hatch_fastener_copies": _hatch_fastener_transforms.size(),
		"renderer_buffer_floats": expected_buffer.size(),
		"renderer_buffer_matches_authored": buffer_matches,
		"bounds_match_authored": bounds_match,
		"mesh_resource_matches_authored": mesh_matches,
		"material_resource_matches_authored": material_matches,
		"pipe_collar_mesh_sharing": pipe_collar_sharing,
		"nutrient_tank_band_legacy_mesh_instances": NUTRIENT_TANK_BAND_COPY_COUNT,
		"nutrient_tank_band_mesh_instances": 0,
		"nutrient_tank_band_legacy_multimesh_batches": 0,
		"nutrient_tank_band_multimesh_batches": (
			1 if is_instance_valid(_nutrient_tank_band_batch) else 0
		),
		"nutrient_tank_band_legacy_drawn_copies": NUTRIENT_TANK_BAND_COPY_COUNT,
		"nutrient_tank_band_drawn_copies": _nutrient_tank_band_transforms.size(),
		"nutrient_tank_band_legacy_submissions": NUTRIENT_TANK_BAND_COPY_COUNT,
		"nutrient_tank_band_submissions": (
			1
			if is_instance_valid(_nutrient_tank_band_batch)
			and _nutrient_tank_band_batch.multimesh != null
			and _nutrient_tank_band_batch.multimesh.mesh != null
			else 0
		),
		"nutrient_tank_band_legacy_mesh_resources": NUTRIENT_TANK_BAND_COPY_COUNT,
		"nutrient_tank_band_mesh_resources": (
			1
			if is_instance_valid(_nutrient_tank_band_batch)
			and _nutrient_tank_band_batch.multimesh != null
			and _nutrient_tank_band_batch.multimesh.mesh != null
			else 0
		),
		"nutrient_tank_band_renderer_buffer_floats": nutrient_expected_buffer.size(),
		"nutrient_tank_band_renderer_buffer_matches_authored": nutrient_buffer_matches,
		"nutrient_tank_band_bounds_match_authored": nutrient_bounds_match,
		"nutrient_tank_band_recipe_matches_authored": nutrient_recipe_matches,
		"nutrient_tank_band_budget_metadata_matches_authored": (
			nutrient_budget_metadata_matches
		),
		"nutrient_tank_band_authored_tessellation": Vector2i(
			NUTRIENT_TANK_BAND_RINGS, NUTRIENT_TANK_BAND_RING_SEGMENTS
		),
		"nutrient_tank_band_live_tessellation": Vector2i(
			_nutrient_tank_band_mesh.rings,
			_nutrient_tank_band_mesh.ring_segments
		) if _nutrient_tank_band_mesh != null else Vector2i.ZERO,
		"nutrient_tank_band_material_matches_authored": nutrient_material_matches,
		"nutrient_tank_band_renderer_state_matches_authored": nutrient_renderer_state_matches,
		"nutrient_tank_band_authority_clean": nutrient_authority_clean,
		"nutrient_valve_legacy_mesh_instances": NUTRIENT_VALVE_COPY_COUNT,
		"nutrient_valve_mesh_instances": 0,
		"nutrient_valve_legacy_multimesh_batches": 0,
		"nutrient_valve_multimesh_batches": (
			1 if is_instance_valid(_nutrient_valve_batch) else 0
		),
		"nutrient_valve_legacy_drawn_copies": NUTRIENT_VALVE_COPY_COUNT,
		"nutrient_valve_drawn_copies": _nutrient_valve_transforms.size(),
		"nutrient_valve_legacy_submissions": NUTRIENT_VALVE_COPY_COUNT,
		"nutrient_valve_submissions": (
			1
			if is_instance_valid(_nutrient_valve_batch)
			and _nutrient_valve_batch.multimesh != null
			and _nutrient_valve_batch.multimesh.mesh != null
			else 0
		),
		"nutrient_valve_legacy_mesh_resources": NUTRIENT_VALVE_COPY_COUNT,
		"nutrient_valve_mesh_resources": (
			1
			if is_instance_valid(_nutrient_valve_batch)
			and _nutrient_valve_batch.multimesh != null
			and _nutrient_valve_batch.multimesh.mesh != null
			else 0
		),
		"nutrient_valve_renderer_buffer_floats": valve_expected_buffer.size(),
		"nutrient_valve_renderer_buffer_matches_authored": valve_buffer_matches,
		"nutrient_valve_bounds_match_authored": valve_bounds_match,
		"nutrient_valve_recipe_matches_authored": valve_recipe_matches,
		"nutrient_valve_budget_metadata_matches_authored": (
			valve_budget_metadata_matches
		),
		"nutrient_valve_authored_tessellation": Vector2i(
			NUTRIENT_VALVE_RINGS, NUTRIENT_VALVE_RING_SEGMENTS
		),
		"nutrient_valve_live_tessellation": Vector2i(
			_nutrient_valve_mesh.rings,
			_nutrient_valve_mesh.ring_segments
		) if _nutrient_valve_mesh != null else Vector2i.ZERO,
		"nutrient_valve_material_matches_authored": valve_material_matches,
		"nutrient_valve_renderer_state_matches_authored": valve_renderer_state_matches,
		"nutrient_valve_authority_clean": valve_authority_clean,
		"garden_column_collar_mesh_sharing": collar_sharing,
		"garden_bench_leg_batching": garden_bench_leg_batching,
		"exact_counts": exact_counts,
		"authored_hatch_fastener_transforms": _hatch_fastener_transforms.duplicate(),
		"authored_nutrient_tank_band_transforms": (
			_nutrient_tank_band_transforms.duplicate()
		),
		"authored_nutrient_valve_transforms": _nutrient_valve_transforms.duplicate(),
		"authored_corridor_deck_seam_transforms": _corridor_deck_seam_transforms.duplicate(),
		"authored_common_ceiling_light_body_transforms": (
			_common_ceiling_light_body_transforms.duplicate()
		),
	}


func _render_descendant_count() -> int:
	var count := 0
	for candidate in find_children("*", "Node", true, false):
		var cursor := candidate as Node
		var interaction_owned := false
		while cursor != null and cursor != self:
			if cursor is StationSeat:
				interaction_owned = true
				break
			cursor = cursor.get_parent()
		if interaction_owned:
			continue
		# A dressing batch stands in for the nodes the world folded into it, and
		# this count is the roster this module builds. Zero for every other node.
		count += 1 + StationDressingBatch.authored_node_delta(candidate)
	return count


## The six visual-only garden-bench legs retain two exact size families and one
## structural material while their renderer copies are submitted in two batches.
func _inspect_garden_bench_leg_batching() -> Dictionary:
	var errors := PackedStringArray()
	var family_specs := [
		[
			_garden_bench_leg_longitudinal_batch,
			GARDEN_BENCH_LEG_LONGITUDINAL_SIZE,
			_garden_bench_leg_longitudinal_transforms,
		],
		[
			_garden_bench_leg_transverse_batch,
			GARDEN_BENCH_LEG_TRANSVERSE_SIZE,
			_garden_bench_leg_transverse_transforms,
		],
	]
	var drawn_copies := 0
	var submissions := 0
	var mesh_resource_ids := {}
	for family_index in family_specs.size():
		var spec := family_specs[family_index] as Array
		var batch := spec[0] as MultiMeshInstance3D
		var expected_size := spec[1] as Vector3
		var expected_transforms := spec[2] as Array
		if batch == null or batch.multimesh == null or batch.multimesh.mesh == null:
			errors.append("garden bench leg batch missing")
			continue
		drawn_copies += batch.multimesh.instance_count
		submissions += batch.multimesh.mesh.get_surface_count()
		mesh_resource_ids[batch.multimesh.mesh.get_instance_id()] = true
		if (
			batch.multimesh.mesh != _rounded_box_mesh(expected_size)
			or batch.multimesh.instance_count != expected_transforms.size()
			or (batch.get_meta("authored_instance_transforms", []) as Array)
				!= expected_transforms
			or not StationSurfaceKit.panel_material_matches_source(batch.material_override, _materials.get("structural"))
			or not bool(batch.get_meta("visual_detail_only", false))
			or batch.get_script() != null
			or batch.get_child_count() != 0
			or not batch.find_children("*", "CollisionObject3D", true, false).is_empty()
			or not batch.find_children("*", "Area3D", true, false).is_empty()
		):
			errors.append("garden bench leg batch recipe, transform, or authority drift")
	if drawn_copies != GARDEN_BENCH_LEG_COPY_COUNT or submissions != 2:
		errors.append("garden bench leg allocation count drift")
	if mesh_resource_ids.size() != 2:
		errors.append("garden bench leg mesh resource count drift")
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"scope": &"garden_bench_visual_legs",
		"before": {
			"family_nodes": 6,
			"renderer_nodes": 6,
			"geometry_submissions": 6,
			"mesh_resources": 2,
			"material_resources": 1,
			"drawn_copies": 6,
		},
		"current": {
			"family_nodes": 2,
			"renderer_nodes": 2,
			"geometry_submissions": submissions,
			"mesh_resources": mesh_resource_ids.size(),
			"material_resources": 1,
			"drawn_copies": drawn_copies,
		},
		"authored_transforms": (
			_garden_bench_leg_longitudinal_transforms
			+ _garden_bench_leg_transverse_transforms
		).duplicate(),
		"collision_nodes": 0,
		"interaction_nodes": 0,
	}.duplicate(true)


## The first collar remains an ordinary named presentation/capture landmark.
## Its two anonymous siblings share the same immutable TorusMesh through one
## childless visual-only MultiMesh batch.
func _inspect_garden_column_collar_mesh_sharing() -> Dictionary:
	var errors := PackedStringArray()
	var column := get_node_or_null(
		^"Structure/SideBranchGarden/GardenColumn"
	) as Node3D
	var expected_transforms := _garden_column_collar_transforms()
	var landmark: MeshInstance3D = null
	var landmark_path := ""
	if column == null:
		errors.append("garden-column collar parent missing")
	else:
		landmark = column.get_node_or_null(^"ColumnCollar") as MeshInstance3D
		landmark_path = str(column.get_path_to(landmark)) if landmark != null else ""
	if landmark == null or landmark.mesh != _garden_column_collar_mesh:
		errors.append("garden-column collar landmark or shared-mesh identity drift")
	elif not landmark.transform.is_equal_approx(expected_transforms[0]):
		errors.append("garden-column collar landmark transform drift")
	elif not landmark.visible \
			or landmark.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
			or not StationSurfaceKit.panel_material_matches_source(landmark.material_override, _materials.get("copper")) \
			or landmark.material_overlay != null \
			or landmark.layers != 1 \
			or not is_zero_approx(landmark.transparency):
		errors.append("garden-column collar landmark render-state drift")
	elif landmark.get_child_count() != 0 \
			or landmark.get_script() != null \
			or not landmark.get_groups().is_empty() \
			or not landmark.get_meta_list().is_empty():
		errors.append("garden-column collar landmark gained semantic authority")

	var batch_transforms: Array[Transform3D] = []
	batch_transforms.assign(expected_transforms.slice(1))
	var batch_multi := (
		_garden_column_collar_batch.multimesh
		if is_instance_valid(_garden_column_collar_batch)
		else null
	)
	var batch_exact: bool = (
		batch_multi != null
		and batch_multi.mesh == _garden_column_collar_mesh
		and batch_multi.instance_count == GARDEN_COLUMN_COLLAR_COPY_COUNT - 1
		and batch_multi.visible_instance_count == -1
		and batch_multi.buffer == _encode_multimesh_transforms(batch_transforms)
		and batch_multi.custom_aabb.is_equal_approx(
			_transformed_mesh_bounds(_garden_column_collar_mesh.get_aabb(), batch_transforms)
		)
		and StationSurfaceKit.panel_material_matches_source(_garden_column_collar_batch.material_override, _materials.get("copper"))
		and _garden_column_collar_batch.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and _garden_column_collar_batch.layers == 1
		and _garden_column_collar_batch.get_child_count() == 0
		and _garden_column_collar_batch.get_script() == null
		and _garden_column_collar_batch.get_groups().is_empty()
		and bool(_garden_column_collar_batch.get_meta("visual_detail_only", false))
		and StringName(
			_garden_column_collar_batch.get_meta("authored_source_name", &"")
		) == &"ColumnCollar"
		and (_garden_column_collar_batch.get_meta(
			"authored_instance_transforms", []
		) as Array) == batch_transforms
	)
	if not batch_exact:
		errors.append("garden-column collar batch recipe, transforms or render state drift")

	var mesh := _garden_column_collar_mesh
	if mesh == null \
		or not is_equal_approx(mesh.inner_radius, GARDEN_COLUMN_COLLAR_INNER_RADIUS) \
		or not is_equal_approx(mesh.outer_radius, GARDEN_COLUMN_COLLAR_OUTER_RADIUS) \
		or mesh.rings != GARDEN_COLUMN_COLLAR_BUDGETED_RINGS \
		or mesh.ring_segments != GARDEN_COLUMN_COLLAR_BUDGETED_RING_SEGMENTS \
		or mesh.get_surface_count() != 1 \
		or mesh.material != null:
		errors.append("garden-column collar TorusMesh recipe drift")
	else:
		var authored_value: Variant = mesh.get_meta(
			TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
		)
		var mesh_metadata := mesh.get_meta_list()
		if authored_value is not Vector2i \
			or authored_value != Vector2i(
				GARDEN_COLUMN_COLLAR_AUTHORED_RINGS,
				GARDEN_COLUMN_COLLAR_AUTHORED_RING_SEGMENTS
			) \
			or mesh_metadata.size() != 1 \
			or not mesh_metadata.has(TorusGeometryBudget.AUTHORED_META):
			errors.append("garden-column collar torus-budget metadata drift")
		if mesh.resource_local_to_scene:
			errors.append("garden-column collar shared mesh became scene-local")

	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"landmark_path": landmark_path,
		"batch_path": str(column.get_path_to(_garden_column_collar_batch)) \
			if column != null and is_instance_valid(_garden_column_collar_batch) else "",
		"authored_transforms": expected_transforms.duplicate(),
		"geometry_nodes": 2 if landmark != null and batch_multi != null else 0,
		"geometry_submissions": 2 if landmark != null and batch_multi != null else 0,
		"visible_geometry_copies": 1 + batch_multi.instance_count \
			if landmark != null and batch_multi != null else 0,
		"primitive_mesh_allocations": 1 if mesh != null else 0,
		"multimesh_allocations": 1 if batch_multi != null else 0,
		"renderer_buffer_floats": _encode_multimesh_transforms(batch_transforms).size(),
		"renderer_buffer_matches_authored": batch_exact,
		"resource_allocation_reduction": 2,
		"component_retained_mesh_present": mesh != null,
		"resource_local_to_scene": mesh.resource_local_to_scene if mesh != null else true,
		"authored_tessellation": Vector2i(
			GARDEN_COLUMN_COLLAR_AUTHORED_RINGS,
			GARDEN_COLUMN_COLLAR_AUTHORED_RING_SEGMENTS
		),
		"live_tessellation": Vector2i(
			mesh.rings, mesh.ring_segments
		) if mesh != null else Vector2i.ZERO,
		"before": {
			"geometry_nodes": GARDEN_COLUMN_COLLAR_COPY_COUNT,
			"geometry_submissions": GARDEN_COLUMN_COLLAR_COPY_COUNT,
			"visible_geometry_copies": GARDEN_COLUMN_COLLAR_COPY_COUNT,
			"primitive_mesh_allocations": 1,
			"multimesh_allocations": 0,
			"renderer_buffer_floats": 0,
		},
		"delta": {
			"geometry_nodes": -1,
			"geometry_submissions": -1,
			"visible_geometry_copies": 0,
			"primitive_mesh_allocations": 0,
			"multimesh_allocations": 1,
			"renderer_buffer_floats": batch_transforms.size() * 12,
		},
	}.duplicate(true)


static func _garden_column_collar_transforms() -> Array[Transform3D]:
	return [
		Transform3D(Basis.IDENTITY, Vector3(14.4, 1.20, 20.2)),
		Transform3D(Basis.IDENTITY, Vector3(14.4, 2.90, 20.2)),
		Transform3D(Basis.IDENTITY, Vector3(14.4, 4.50, 20.2)),
	]


func _inspect_pipe_collar_mesh_sharing() -> Dictionary:
	var errors := PackedStringArray()
	var collars: Array[MeshInstance3D] = []
	var mesh_ids := {}
	var submissions := 0
	var service := get_node_or_null(^"Structure/MaintenanceServiceLayer") as Node3D
	if service == null:
		errors.append("pipe collar parent missing")
	else:
		for child in service.get_children():
			var collar := child as MeshInstance3D
			if collar == null or StringName(collar.get_meta("service_class", &"")) != &"pipe-collar":
				continue
			var mesh := collar.mesh as TorusMesh
			if mesh == null:
				errors.append("pipe collar mesh missing")
				continue
			collars.append(collar)
			mesh_ids[mesh.get_instance_id()] = true
			submissions += mesh.get_surface_count()
			if mesh != _pipe_collar_mesh:
				errors.append("pipe collar shared-mesh identity drift")
			if not StationSurfaceKit.panel_material_matches_source(collar.material_override, _materials.get("graphite")) \
					or collar.rotation_degrees != Vector3(90, 0, 0) \
					or not bool(collar.get_meta("station_service_detail", false)) \
					or collar.get_child_count() != 0:
				errors.append("pipe collar presentation or service drift")
	var mesh := _pipe_collar_mesh
	if mesh == null \
			or not is_equal_approx(mesh.inner_radius, PIPE_COLLAR_INNER_RADIUS) \
			or not is_equal_approx(mesh.outer_radius, PIPE_COLLAR_OUTER_RADIUS) \
			or mesh.rings != PIPE_COLLAR_BUDGETED_RINGS \
			or mesh.ring_segments != PIPE_COLLAR_BUDGETED_RING_SEGMENTS \
			or mesh.get_surface_count() != 1 \
			or mesh.material != null:
		errors.append("pipe collar primitive recipe drift")
	else:
		var authored_value: Variant = mesh.get_meta(
			TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
		)
		var mesh_metadata := mesh.get_meta_list()
		if authored_value is not Vector2i \
			or authored_value != Vector2i(PIPE_COLLAR_RINGS, PIPE_COLLAR_RING_SEGMENTS) \
			or mesh_metadata.size() != 1 \
			or not mesh_metadata.has(TorusGeometryBudget.AUTHORED_META):
			errors.append("pipe collar torus-budget metadata drift")
		if mesh.resource_local_to_scene:
			errors.append("pipe collar shared mesh became scene-local")
	if collars.size() != PIPE_COLLAR_COPY_COUNT:
		errors.append("pipe collar copy roster drift")
	if mesh_ids.size() != 1:
		errors.append("pipe collar mesh allocation drift")
	if submissions != PIPE_COLLAR_COPY_COUNT:
		errors.append("pipe collar submission drift")
	return {
		"valid": errors.is_empty(), "errors": errors,
		"geometry_nodes": collars.size(), "geometry_submissions": submissions,
		"visible_geometry_copies": collars.size(), "primitive_mesh_allocations": mesh_ids.size(),
		"resource_allocation_reduction": PIPE_COLLAR_COPY_COUNT - mesh_ids.size(),
		"authored_tessellation": Vector2i(PIPE_COLLAR_RINGS, PIPE_COLLAR_RING_SEGMENTS),
		"live_tessellation": Vector2i(
			mesh.rings, mesh.ring_segments
		) if mesh != null else Vector2i.ZERO,
		"legacy": {"geometry_nodes": PIPE_COLLAR_COPY_COUNT, "geometry_submissions": PIPE_COLLAR_COPY_COUNT, "visible_geometry_copies": PIPE_COLLAR_COPY_COUNT, "primitive_mesh_allocations": PIPE_COLLAR_COPY_COUNT},
	}.duplicate(true)


## Applied unconditionally. A no-op guard on the flag made drifted state
## unrepairable: if the nodes lost their layer or visibility while the flag still
## read `true`, the obvious repair call returned immediately and the module
## stayed unwalkable.
func set_module_enabled(enabled: bool) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	_module_enabled = enabled
	_apply_enabled_state()


func is_module_enabled() -> bool:
	return _module_enabled


func get_lifecycle_contract() -> Dictionary:
	# This module hides in place, so its own node is the visibility root.
	var contract := StationModuleContract.build_lifecycle_contract(
		self, WORLD_LAYER, _module_enabled, self
	)
	contract["schema_version"] = SCHEMA_VERSION
	contract["built"] = _built
	contract["build_generation"] = 1
	return contract


func _apply_enabled_state() -> void:
	StationModuleContract.apply_enabled_state(
		StationModuleContract.collect_static_bodies(self), WORLD_LAYER, _module_enabled, self
	)
	for seat in find_children("*", "StationSeat", true, false):
		(seat as StationSeat).set_enabled(_module_enabled)


func _index_semantics() -> void:
	_route_markers = {
		&"approach": _route_approach,
		&"threshold": _route_threshold,
		&"habitat-corridor": _route_corridor,
		&"common-entry": _route_common_entry,
		&"observation": _route_observation,
		&"deferred-branch": _route_deferred_branch,
	}
	for route_id: StringName in _route_markers.keys():
		var marker := _route_markers[route_id] as Marker3D
		marker.set_meta("station_route_marker", true)
		marker.set_meta("route_id", route_id)
	for index in BUNK_ALCOVE_COUNT:
		var marker := get_node_or_null("BunkAlcoveMarker%02d" % (index + 1)) as Marker3D
		if marker == null:
			continue
		marker.set_meta("station_room_marker", true)
		marker.set_meta("room_id", StringName("bunk-alcove-%02d" % (index + 1)))
		_bunk_markers.append(marker)
	# The outward approach face is the only station connection slot. `threshold`
	# sits inside the pressure door and `deferred-branch` is an internal room
	# threshold, so neither may join the station adjacency graph — the graph
	# records module-to-hub attachment, not rooms within a module.
	_route_approach.set_meta(StationModuleContract.CONNECTION_SLOT_META, HUB_CONNECTION_SLOT)
	_route_corridor.set_meta("station_room_marker", true)
	_route_corridor.set_meta("room_id", &"habitat-corridor")
	_route_observation.set_meta("station_room_marker", true)
	_route_observation.set_meta("room_id", &"observation-common")
	# The marker id stays `deferred-branch` because it is a published route id in
	# the topology tables and renaming it would churn every one of them for no
	# gain; what changed is what it points at, which is now a real room.
	_route_deferred_branch.set_meta("station_room_marker", true)
	_route_deferred_branch.set_meta("room_id", &"garden-cupola")


func _get_bunk_local_center(index: int) -> Vector3:
	var side := -1.0 if index < 3 else 1.0
	var row := index if index < 3 else index - 3
	return Vector3(side * 4.25, 2.25, 5.1 + float(row) * 5.0)


func _create_materials() -> void:
	_materials["shell_light"] = _material(Color("cbd2d0"), 0.34, 0.32)
	# Floor-role twin of `shell_light`. Both halves carry the same panel maps, so a
	# deck and the wall above it can no longer differ by hue alone; a walked-on
	# coated deck is markedly rougher and less metallic than the pressed shell.
	_materials["shell_light_floor"] = _material(Color("cbd2d0"), 0.24, 0.50)
	_materials["shell_mid"] = _material(Color("8d9999"), 0.44, 0.38)
	# The module's primary structural grey: pressure ribs, service rails, bunk
	# plinths, window mullions and chair pedestals — the parts an occupant stands
	# and sleeps within arm's reach of. Rendered at eye height in the bunk bay it
	# was the loudest remaining defect: metallic 0.58 at roughness 0.34 under
	# clearcoat made every rib and plinth read as wet black plastic beside a
	# plated wall. Joined to the panel family and pulled back to a machined
	# satin response so it reads as painted structural steel.
	_materials["structural"] = _material(Color("35464a"), 0.52, 0.44)
	_materials["graphite"] = _material(Color("172226"), 0.48, 0.46)
	_materials["rubber"] = _material(Color("101719"), 0.04, 0.88)
	# `floor` is used only by the connector inset, the corridor walking lane and
	# the observation-common inset. Those are the surfaces the player actually
	# walks on, so they belong to the station panel family rather than reading as
	# one flat unmapped plane inside a mapped floor.
	_materials["floor"] = _material(Color("667579"), 0.35, 0.48)
	_materials["teal"] = _material(Color("55d8dc"), 0.14, 0.3, Color("2ab8c0"), 1.4)
	_materials["teal_dim"] = _material(Color("326a70"), 0.32, 0.42, Color("258f96"), 0.35)
	_materials["amber"] = _material(Color("e2b45f"), 0.44, 0.31, Color("d98a2c"), 1.1)
	# Non-emissive structural twin of `amber`, matching the Aft module's `brass`.
	# `amber` is a lit cue — signage, reading lights, cabinet status — and it was
	# also carrying the corridor handrails and hatch fasteners, so a 0.07 m rail
	# read as a flat yellow stick between two plated posts.
	_materials["brass"] = _material(Color("e2b45f"), 0.40, 0.44)
	_materials["red"] = _material(Color("d84d47"), 0.2, 0.39, Color("a9252c"), 1.25)
	_materials["copper"] = _material(Color("9b6848"), 0.76, 0.28)
	_materials["fabric"] = _material(Color("2f5960"), 0.03, 0.91)
	# Albedo #21363c -> #2c5158, roughness 0.95 -> 0.86.
	#
	# The interior lighting pass fixed this room's illumination and then recorded
	# that the remaining darkness on the observation chairs' backrests "is now a
	# material choice rather than a lighting hole — if it still reads badly the fix
	# is the albedo, not another lamp." Rendered from inside the room it still read
	# badly, and the render says exactly why: in the same frame, under the same two
	# lamps, a `fabric` seat cushion reads as pale blue-grey while the `fabric_dark`
	# backrest directly above it reads as flat black — not dark, black, with no
	# form in it at all. That is not a tonal step between two upholstery parts of
	# one chair, it is a hole where the chair back should be, and it is the single
	# loudest thing in the habitat's only glazed room.
	#
	# The arithmetic behind it: #21363c is linear (0.014, 0.037, 0.045) against
	# `fabric`'s (0.028, 0.102, 0.127), so the back was reflecting roughly a third
	# of what the seat did while facing away from both overhead rows. #2c5158 is
	# linear (0.025, 0.084, 0.101), about 80% of the seat — dark enough to stay
	# the chair's shadowed member and read as a different piece of trim, bright
	# enough to hold a gradient across its width so the backrest has a shape. The
	# roughness comes with it: 0.95 was a chalk response that killed the last of
	# the specular term on a vertical face, and 0.86 matches the `fabric` family it
	# is supposed to belong to.
	#
	# Not a lighting change: no lamp moved, no energy changed. This shared step
	# remains on chair arm pads; the away-facing observation
	# backrests receive their own final bounded lift below. Bunk pillows use linen.
	_materials["fabric_dark"] = _material(Color("2c5158"), 0.02, 0.86)
	# Chair-only modern interpretation: a modest reflectance lift keeps the
	# away-facing backrests shaped without relighting the glazed room.
	# Arm pads retain the existing darker upholstery hierarchy.
	_materials["observation_backrest"] = _material(
		OBSERVATION_BACKREST_COLOR,
		OBSERVATION_BACKREST_METALLIC,
		OBSERVATION_BACKREST_ROUGHNESS
	)
	# Emission 1.35 -> 1.05. Measured off `habitat_common_room.png`: the common
	# table display rendered as a solid 255 white rectangle on a table that
	# received nothing from it — the single clearest instance of the bimodal frame
	# in the project. Its practical (`TableDisplayGlow`) now carries the table, so
	# the panel itself no longer has to be clipped white to read as on.
	_materials["screen"] = _material(Color("b4efec"), 0.08, 0.24, Color("51cdd2"), 1.05)
	# Emission 2.3 -> 1.7. This lens was the brightest thing in the habitat and it
	# was lighting nothing: at 2.3 it clips past the AgX shoulder, blooms, and the
	# ceiling plate it is recessed into still sat at structure value. The energy
	# taken out here goes into the pool lights below, which is the trade that
	# turns a bloomed strip into a luminaire.
	_materials["warm_light"] = _material(Color("f4ede0"), 0.02, 0.2, Color("ffe6bd"), 1.7)
	_materials["glass"] = _transparent_material(Color(0.33, 0.67, 0.73, 0.2), 0.06, 0.12)
	_create_habitat_life_materials()
	# Keep the authored cool shell, dark frame and warm service-metal palette, but
	# give each manufactured surface the response its physical role needs. This
	# is deliberately one material-level hierarchy: the same resources still feed
	# every existing mesh and MultiMesh, so no transform, collider, route, label,
	# light or renderer allocation changes with the finish pass.
	var finish_by_key := {
		"shell_light": StationSurfaceKit.PanelFinish.PAINTED_METAL,
		"shell_light_floor": StationSurfaceKit.PanelFinish.WALKED_DECK,
		"shell_mid": StationSurfaceKit.PanelFinish.PAINTED_METAL,
		"floor": StationSurfaceKit.PanelFinish.WALKED_DECK,
		"structural": StationSurfaceKit.PanelFinish.STRUCTURAL_ALLOY,
		"brass": StationSurfaceKit.PanelFinish.METAL_TRIM,
		"steel_bright": StationSurfaceKit.PanelFinish.METAL_TRIM,
	}
	# One call per key into the published kit recipe rather than an inline copy of
	# it, so this module cannot drift from the shared `normal_scale = 1.0` that
	# keeps one relief depth across every module seam.
	for key: String in finish_by_key:
		StationSurfaceKit.apply_panel_triplanar(
			_materials[key] as StandardMaterial3D,
			PANEL_SURFACE_SCALE,
			finish_by_key[key]
		)
		# Packed occlusion, and metal modulation on metal finishes (ORM set).
		StationSurfaceKit.apply_panel_orm(_materials[key] as StandardMaterial3D, finish_by_key[key])


## The soft-goods and small-object palette the living quarters need.
##
## Deliberately split from `_create_materials`, and deliberately *not* panel
## mapped except for `steel_bright`. The station panel family is the right
## surface for pressed shell, decks, ribs, carcasses and worktops — it is the
## wrong surface for a blanket, a boot or a paper card, where a plate-and-rivet
## normal map at 0.28 m per repeat would print rivets across a 0.3 m object. This
## is the same split `station_operations_activity.gd` makes when it maps its six
## structural keys and leaves its painted accents and lenses unmapped.
##
## The colours are the other half of the point. Before this pass every surface a
## crew member touched in this module was one of six greys or one of two teals,
## which is why the rooms read as equipment bays rather than as quarters. Linen,
## blanket russet, coverall green, leather, planting green and the rug's warm
## brown are the only saturated non-signal colours in the habitat, and they are
## all on things people own rather than on things the station owns.
func _create_habitat_life_materials() -> void:
	_materials["linen"] = _material(Color("d8cfc0"), 0.02, 0.90)
	# Bedding and curtains are cloth, without the shell helper's lacquer layer.
	(_materials["linen"] as StandardMaterial3D).clearcoat_enabled = false
	_materials["blanket"] = _material(Color("9c5f3e"), 0.02, 0.88)
	_materials["coverall"] = _material(Color("3f6f5c"), 0.03, 0.86)
	_materials["leather"] = _material(Color("4a3a30"), 0.06, 0.72)
	_materials["plastic_pale"] = _material(Color("d3dbd8"), 0.05, 0.52)
	# Two tones and no clearcoat. At #4f9350 / roughness 0.76 under the module's
	# shared 0.2 clearcoat, a canopy rendered as moulded green plastic — the one
	# material in the build where the standard machined-surface response is exactly
	# wrong. Leaves are matte, they are not all one colour, and they do not have a
	# gloss layer over them.
	_materials["greenery"] = _material(Color("58913f"), 0.0, 0.94)
	_materials["greenery_deep"] = _material(Color("3d6f3a"), 0.0, 0.96)
	for leaf_key in ["greenery", "greenery_deep"]:
		(_materials[leaf_key] as StandardMaterial3D).clearcoat_enabled = false
	# `paper` and `rug` were separate keys and are gone under whole-scene material
	# pressure. `paper` was #e4e0d4 against `linen`'s #d8cfc0 — two off-whites a
	# rendered frame cannot tell apart — and the floor mat now takes `blanket`
	# rather than a second, near-identical brown. Two fewer unique materials for no
	# visible change; the scene census has six left across the whole build.
	# #1b2a2e -> #63706e. The first value was chosen as "dark webbing" and rendered
	# inside a bunk as a 1.18 x 0.44 m black rectangle on a lit wall — the same
	# untextured-void failure as the service cabinet inset, at the same eye height,
	# two objects apart. Webbing seen against a plated wall is a light thing with
	# holes in it, not a dark thing.
	_materials["netting"] = _material(Color("63706e"), 0.05, 0.90)
	# Mapped with the rest of the structure: a galley worktop is a 4 m plate at
	# waist height directly under a task light, which is precisely the case the
	# rendered reviews caught twice — a large flat scalar surface close to the eye
	# reads as an untextured primitive no matter how good its metallic response is.
	_materials["steel_bright"] = _material(Color("a8b3b5"), 0.70, 0.26)
	# The garden's horticultural lamps. Magenta because that is what a real
	# red+blue LED grow array looks like, and because it is the only colour on the
	# station that is neither a warm practical nor a cyan status cue — which is
	# exactly the point of a room meant to read as somewhere else.
	# Emission 1.5 -> 0.95. At 1.5 the strips clipped to flat white through their
	# middles and the magenta only survived at their edges, so the room's signature
	# colour was being destroyed by the object that produces it. The three grow
	# practicals carry the actual light; the lens only has to read as on.
	_materials["grow_light"] = _material(Color("ffb3d8"), 0.02, 0.22, Color("ff5fae"), 0.95)


func _create_structure() -> Node3D:
	var structure := Node3D.new()
	structure.name = "Structure"
	add_child(structure)
	return structure


func _build_structure() -> void:
	var structure := _create_structure()
	_build_connector(structure)
	_build_habitat_corridor(structure)
	_build_observation_common(structure)
	_build_service_detail(structure)
	_build_side_branch(structure)
	_build_habitat_life(structure)


func _build_connector(structure: Node3D) -> void:
	var connector := Node3D.new()
	connector.name = "PlayerClearConnector"
	connector.set_meta("station_connector", true)
	connector.set_meta("clear_width", CONNECTOR_CLEAR_WIDTH)
	structure.add_child(connector)

	_box(connector, "ConnectorFloor", Vector3(0, -0.25, -1.7), Vector3(5.4, 0.5, 4.8), _materials["shell_light_floor"])
	_box(connector, "ConnectorInset", Vector3(0, 0.018, -1.65), Vector3(4.5, 0.035, 4.25), _materials["floor"], false)
	for side in [-1.0, 1.0]:
		var rail_x := float(side) * 2.63
		_add_rail(connector, Vector3(rail_x, 0, -4.0), Vector3(rail_x, 0, -0.2), "ConnectorRail")
		_beam_between(connector, "ConnectorUnderRail", Vector3(rail_x, -0.55, -4.0), Vector3(rail_x, -0.55, 0.55), 0.11, _materials["structural"], false)
	var connector_rib_positions := PackedFloat32Array([-3.65, -1.7, 0.2])
	for rib_index in connector_rib_positions.size():
		_arch_across_x(
			connector,
			"ConnectorPressureRib%02d" % rib_index,
			connector_rib_positions[rib_index],
			-2.75,
			2.75,
			3.65,
			4.35,
			0.1,
			_materials["shell_mid"],
			CONNECTOR_RIB_NEAREST_VIEW_METRES
		)
	# Three existing visual-only floor breadcrumbs now widen toward the pressure
	# door, with the final bar changing to the habitat's amber threshold colour.
	# The old identical teal bars marked the connector but gave a player looking
	# down it no directional or arrival cue. Keeping the same nodes, centres and
	# shallow clearance envelope makes this presentation-only: no floor/rail
	# collision, route marker, door, lifecycle or interaction authority changes.
	var route_cues := [
		[-3.15, 0.52, "teal"],
		[-1.70, 0.72, "teal"],
		[-0.25, 0.92, "amber"],
	]
	for cue_index in route_cues.size():
		var cue: Array = route_cues[cue_index]
		var cue_mesh := _box(
			connector,
			"ConnectorRouteLight%02d" % (cue_index + 1),
			Vector3(0, 0.055, float(cue[0])),
			Vector3(0.72, 0.04, 0.12),
			_materials[str(cue[2])],
			false
		)
		# Scale the retained 0.72 m stock mesh instead of allocating two new mesh
		# resources; the renderer/material allocation contract stays unchanged.
		cue_mesh.scale.x = float(cue[1]) / 0.72

	# The pressure facade is split around the real StationDoor portal.
	_box(connector, "EntryFacadeLeft", Vector3(-4.15, 2.3, 0.72), Vector3(4.1, 4.6, 0.48), _materials["shell_mid"])
	_box(connector, "EntryFacadeRight", Vector3(4.15, 2.3, 0.72), Vector3(4.1, 4.6, 0.48), _materials["shell_mid"])
	_box(connector, "EntryFacadeHeader", Vector3(0, 4.48, 0.72), Vector3(4.2, 0.72, 0.48), _materials["shell_light"])
	_beam_between(connector, "EntryCrownTube", Vector3(-6.15, 4.85, 0.42), Vector3(6.15, 4.85, 0.42), 0.13, _materials["structural"], false)
	# The existing approach-facing legend carries the arrival identity and the
	# destination in one glance. It remains the same visual-only sign, moved only
	# from the far facade shoulder to the centred, approach-side header plane: the
	# sign sits just ahead of the final pressure rib so it stays readable through
	# the normal connector framing. The connector's layout,
	# clearance, route anchors, collision, lighting, node and submission budgets
	# stay untouched. Its 180-degree yaw faces the normal station-side approach.
	_text_sign(connector, "CREW HABITAT // COMMON ROOM AHEAD", Vector3(0.0, 3.85, 0.10), Vector3(0, 180, 0), 0.22, _materials["amber"])
	# Warm wash on the connector legend, matching its amber type. This is the
	# first habitat fixture a player walking in from the station sees, and it is
	# where the module's warmer colour temperature announces itself.
	_fixture_practical(connector, "ConnectorSignWash", Vector3(4.0, 3.6, 0.78), Color("f3c076"), 0.34, 3.0)


func _build_habitat_corridor(structure: Node3D) -> void:
	var habitat := Node3D.new()
	habitat.name = "PressurizedHabitatCorridor"
	habitat.set_meta("station_room", true)
	habitat.set_meta("room_id", &"habitat-corridor")
	habitat.set_meta("clear_width", CORRIDOR_CLEAR_WIDTH)
	structure.add_child(habitat)

	_box(habitat, "HabitatFloor", Vector3(0, -0.25, 10.15), Vector3(12.4, 0.5, 15.7), _materials["shell_light_floor"])
	_box(habitat, "EntryVestibuleFloor", Vector3(0, -0.25, 1.5), Vector3(5.35, 0.5, 1.6), _materials["shell_light_floor"])
	_box(habitat, "HabitatCeiling", Vector3(0, 4.65, 10.15), Vector3(12.4, 0.46, 15.7), _materials["shell_mid"])
	_box(habitat, "CorridorLane", Vector3(0, 0.022, 10.15), Vector3(4.6, 0.04, 15.15), _materials["floor"], false)
	for edge_x in [-2.26, 2.26]:
		_box(habitat, "LaneEdge", Vector3(float(edge_x), 0.052, 10.15), Vector3(0.08, 0.035, 15.0), _materials["teal_dim"], false)
	# The nine shallow deck seams were technically present but disappeared into
	# the dark walking lane, leaving all three bunk rows to read as one long tube.
	# Re-seat those exact nine batched copies as three squared berth gates: two
	# raked shoulders and a short crown at each bunk-row centre. Their cool teal is
	# the corridor's established lane colour, deliberately distinct from the warm
	# curved brass cadence in the common room beyond. Every shoulder meets the real
	# opaque ceiling and its lowest transformed bound remains above the published
	# four-metre head clearance. This is therefore a non-coplanar, production-visible
	# zone landmark without another node, mesh recipe, material, submission, light,
	# collider, route marker, process callback or gameplay authority.
	_corridor_deck_seam_transforms.clear()
	for gate_z in [5.1, 10.1, 15.1]:
		var gate_segments := [
			[Vector3(-2.12, 4.04, float(gate_z)), Vector3(-0.64, 4.415, float(gate_z))],
			[Vector3(-0.65, 4.415, float(gate_z)), Vector3(0.65, 4.415, float(gate_z))],
			[Vector3(0.64, 4.415, float(gate_z)), Vector3(2.12, 4.04, float(gate_z))],
		]
		for segment_index in gate_segments.size():
			var endpoints: Array = gate_segments[segment_index]
			var from := endpoints[0] as Vector3
			var to := endpoints[1] as Vector3
			var direction := to - from
			var gate_anchor := _box(
				habitat,
				"BerthGateBand%02d" % _corridor_deck_seam_transforms.size(),
				(from + to) * 0.5,
				Vector3(4.2, 0.02, 0.045),
				_materials["teal_dim"],
				false
			)
			gate_anchor.quaternion = Quaternion(Vector3.RIGHT, direction.normalized())
			gate_anchor.scale.x = direction.length() / 4.2
			_corridor_deck_seam_transforms.append(gate_anchor.transform)
			# Retain exact transform/material inspection anchors while the one batch
			# continues to own all nine visible copies.
			gate_anchor.visible = false
	_corridor_deck_seam_batch = _multimesh_boxes(
		habitat,
		"BerthGateBands",
		Vector3(4.2, 0.02, 0.045),
		_materials["teal_dim"],
		_corridor_deck_seam_transforms
	)

	# Solid outer pressure walls. Alcoves open inward onto the unobstructed lane.
	for side in [-1.0, 1.0]:
		var wall_x := float(side) * 6.2
		_box(habitat, "OuterPressureWall", Vector3(wall_x, 2.25, 10.15), Vector3(0.48, 4.5, 15.7), _materials["shell_mid"])
		_beam_between(habitat, "OuterServiceRail", Vector3(wall_x - float(side) * 0.32, 4.22, 2.6), Vector3(wall_x - float(side) * 0.32, 4.22, 17.7), 0.09, _materials["structural"], false)
		# Six side-zone partitions create three real alcoves per side while the
		# central corridor remains continuously player-clear.
		for boundary_z in [2.35, 7.3, 7.9, 12.3, 12.9, 17.95]:
			_box(
				habitat,
				"AlcovePartition",
				Vector3(float(side) * 4.25, 2.25, float(boundary_z)),
				Vector3(3.45, 4.5, 0.24),
				_materials["shell_mid"]
			)

	# Repeating curved ribs and luminous cove strips produce a pressure-shell
	# rhythm while keeping collision as simple stable boxes.
	for rib_index in 7:
		var rib_z := 2.65 + float(rib_index) * 2.48
		_arch_across_x(
			habitat,
			"HabitatPressureRib%02d" % rib_index,
			rib_z,
			-6.35,
			6.35,
			4.65,
			5.55,
			0.12,
			_materials["shell_light"],
			HABITAT_RIB_NEAREST_VIEW_METRES
		)
		for side in [-1.0, 1.0]:
			_cylinder(habitat, "RibFoot", Vector3(float(side) * 6.37, 2.25, rib_z), 0.14, 4.5, _materials["structural"], false)
	# The cove strips are `warm_light` — an authored #ffe6bd lens — but the pools
	# beneath them were #e5eee9, a cool near-white. The fixture looked like one
	# kind of lamp and cast another, which is a specific "not real" cue: a viewer
	# does not need to name it to feel the room is tinted rather than lit. The
	# pool now carries the lens colour, so the corridor is warm because its own
	# fixtures are warm. This is the habitat's hue separation from the station and
	# it costs no lights: #e5eee9 -> #ffdfb0, energy 0.44 -> 0.6 to cover the
	# emission taken out of the lens.
	for cove_x in [-2.0, 2.0]:
		_beam_between(habitat, "CorridorCoveLight", Vector3(float(cove_x), 4.35, 2.7), Vector3(float(cove_x), 4.35, 17.6), 0.055, _materials["warm_light"], false)
	for light_z in [4.4, 9.9, 15.4]:
		_omni_light(habitat, "CorridorPoolLight", Vector3(0, 3.8, float(light_z)), Color("ffdfb0"), 0.6, 5.4)

	for index in BUNK_ALCOVE_COUNT:
		_build_bunk_alcove(habitat, index, _get_bunk_local_center(index))


func _build_bunk_alcove(parent: Node3D, index: int, center: Vector3) -> void:
	var side := -1.0 if center.x < 0.0 else 1.0
	var bunk := Node3D.new()
	bunk.name = "BunkAlcove%02d" % (index + 1)
	bunk.position = Vector3(center.x, 0, center.z)
	bunk.set_meta("station_bunk_alcove", true)
	bunk.set_meta("room_id", StringName("bunk-alcove-%02d" % (index + 1)))
	bunk.set_meta("evidence_status", EVIDENCE_STATUS)
	parent.add_child(bunk)
	_bunk_nodes.append(bunk)

	var outer_x := float(side) * 1.02
	_box(bunk, "BunkPlinth", Vector3(outer_x, 0.32, 0), Vector3(1.65, 0.64, 2.75), _materials["structural"])
	_box(bunk, "Mattress", Vector3(outer_x - float(side) * 0.04, 0.72, 0), Vector3(1.42, 0.18, 2.45), _materials["fabric"], true)
	# Existing pale linen separates the pillow from the dark mattress and chair
	# upholstery at corridor range. This is modern rest-space dressing.
	_box(bunk, "Pillow", Vector3(outer_x - float(side) * 0.08, 0.88, 0.88), Vector3(1.0, 0.16, 0.52), _materials["linen"], false, Vector3(0, 0, float(side) * 3.0))
	_box(bunk, "HeadServiceUnit", Vector3(outer_x, 1.42, 1.42), Vector3(1.7, 1.65, 0.22), _materials["shell_light"], true)
	_box(bunk, "ReadingLight", Vector3(outer_x - float(side) * 0.1, 1.85, 1.29), Vector3(0.55, 0.1, 0.06), _materials["amber"], false)
	# Six alcoves, each with an amber reading lamp that lit nothing — six warm
	# stickers on a cool wall. A reading lamp is the most obviously *personal*
	# fixture on the station, and giving each one a genuine 1.7 m pool turns the
	# corridor from a uniformly lit tube into a row of warm pockets with cool
	# structure between them. That rhythm is worth more to the corridor than any
	# further lift of its overall level, and it is a small light: 1.7 m range,
	# steep falloff, faded out well inside the module.
	_fixture_practical(
		bunk,
		"ReadingLightSpill",
		Vector3(outer_x - float(side) * 0.16, 1.7, 1.12),
		Color("ffc98a"),
		0.5,
		1.7
	)
	_box(bunk, "BunkIdentifier", Vector3(-float(side) * 0.7, 1.95, 1.42), Vector3(0.38, 0.16, 0.045), _materials["teal"], false)
	for arch_z in [-1.25, 1.25]:
		_arch_across_x(
			bunk,
			"PrivacyArch",
			float(arch_z),
			-1.55,
			1.55,
			2.55,
			3.0,
			0.06,
			_materials["structural"]
		)
	_box(bunk, "PersonalLocker", Vector3(-float(side) * 1.25, 1.05, -1.25), Vector3(0.72, 2.1, 0.72), _materials["shell_light"], true)
	# `graphite` -> `structural`, same finding and same reason as `CabinetInset`:
	# a 1.72 x 0.48 m panel of #172226 at arm's length inside a bunk reads as a
	# void, not as a recessed door face.
	_box(bunk, "LockerInset", Vector3(-float(side) * 1.25 + float(side) * 0.38, 1.05, -1.25), Vector3(0.035, 1.72, 0.48), _materials["structural"], false)
	# Feet rest just above the real mattress top (.81 m), with the horizontal
	# body extending along +Z toward the pillow. The wake pose sits in the
	# unobstructed shared aisle at module |X| = 2.0, clear of the mouth jambs.
	STATION_BUNK.install_bunk(
		bunk,
		Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(side * 0.98, 0.84, -0.90)),
		Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(-side * 2.25, 0.04, 0.0)),
		"Habitat berth %02d" % (index + 1)
	)



func _build_observation_common(structure: Node3D) -> void:
	var common := Node3D.new()
	common.name = "ObservationCommon"
	common.set_meta("station_room", true)
	common.set_meta("room_id", &"observation-common")
	common.set_meta("evidence_status", EVIDENCE_STATUS)
	structure.add_child(common)

	_box(common, "CommonFloor", Vector3(0, -0.25, 23.2), Vector3(15.0, 0.5, 10.6), _materials["shell_light_floor"])
	_box(common, "CommonCeiling", Vector3(0, 4.85, 23.2), Vector3(15.0, 0.46, 10.6), _materials["shell_mid"])
	_box(common, "CommonFloorInset", Vector3(0, 0.025, 23.2), Vector3(13.8, 0.045, 9.45), _materials["floor"], false)
	# Front partitions retain the compact spine entrance instead of turning the
	# entire habitat band into one undifferentiated room.
	_box(common, "CommonFrontLeft", Vector3(-5.0, 2.35, 17.92), Vector3(5.0, 4.7, 0.38), _materials["shell_mid"])
	_box(common, "CommonFrontRight", Vector3(5.0, 2.35, 17.92), Vector3(5.0, 4.7, 0.38), _materials["shell_mid"])

	# Broad rear glazing: opaque sill/header and four independent physical panes.
	_box(common, "RearWindowSill", Vector3(0, 0.48, 28.5), Vector3(15.0, 0.96, 0.42), _materials["shell_mid"])
	_box(common, "RearWindowHeader", Vector3(0, 4.43, 28.5), Vector3(15.0, 0.84, 0.42), _materials["shell_mid"])
	for mullion_x in [-7.35, -3.72, 0.0, 3.72, 7.35]:
		_box(common, "RearWindowMullion", Vector3(float(mullion_x), 2.48, 28.5), Vector3(0.22, 3.25, 0.44), _materials["structural"])
	for pane_index in 4:
		var pane_x := -5.55 + float(pane_index) * 3.7
		_register_window(_box(common, "RearWindowPane%02d" % (pane_index + 1), Vector3(pane_x, 2.5, 28.48), Vector3(3.42, 3.18, 0.12), _materials["glass"]))

	# Side glazing continues the exterior sightline. The east-front bay remains
	# solid for the explicitly deferred StationDoor landmark.
	_build_side_window_wall(common, -1.0, [19.7, 23.25, 26.75])
	_build_side_window_wall(common, 1.0, [23.25, 26.75], [[18.16, 0.52], [25.04, 6.52]])
	var deferred_header := _box(common, "DeferredFacadeHeader", Vector3(7.5, 4.45, 20.0), DEFERRED_FACADE_HEADER_SIZE, _materials["shell_mid"])
	# The header was exactly as deep as the facade wall it spans, so both of its
	# broad faces lay on the wall's own planes (1.84 m² per side in
	# docs/COPLANAR_SEAM_AUDIT.md). Its drawn section stands
	# `BUNK_MOUTH_HEAD_STANDOFF` proud of both wall faces, as a mounted header
	# would; the collider keeps the authored 0.42 m section.
	var deferred_header_visual := deferred_header.get_node_or_null(^"Mesh") as MeshInstance3D
	if deferred_header_visual != null:
		deferred_header_visual.mesh = _rounded_box_mesh(
			DEFERRED_FACADE_HEADER_SIZE + Vector3(BUNK_MOUTH_HEAD_STANDOFF * 2.0, 0.0, 0.0)
		)

	# Six chairs make a calm, readable observation line. Two transverse chairs
	# and a shared table support a common-room use without asserting provenance.
	for chair_index in 6:
		_build_common_chair(common, chair_index, Vector3(-5.0 + float(chair_index) * 2.0, 0, 25.45), 0.0)
	_build_common_chair(common, 6, Vector3(-3.2, 0, 21.45), -88.0)
	_build_common_chair(common, 7, Vector3(3.2, 0, 21.45), 88.0)
	_cylinder(common, "CommonTablePedestal", Vector3(0, 0.62, 21.45), 0.25, 1.24, _materials["structural"], true)
	_cylinder(common, "CommonTableTop", Vector3(0, 1.26, 21.45), 1.42, 0.16, _materials["shell_light"], true)
	_torus(common, "CommonTableEdge", Vector3(0, 1.34, 21.45), 1.25, 1.45, _materials["copper"])
	_box(common, "TableDisplay", Vector3(0, 1.36, 21.45), Vector3(1.25, 0.035, 0.62), _materials["screen"], false)

	for rib_index in COMMON_PRESSURE_RIB_Z_POSITIONS.size():
		var rib_material: Material = (
			_materials["brass"]
			if COMMON_PRESSURE_RIB_WAYPOINT_INDICES.has(rib_index)
			else _materials["structural"]
		)
		_arch_across_x(
			common,
			"CommonPressureRib%02d" % rib_index,
			float(COMMON_PRESSURE_RIB_Z_POSITIONS[rib_index]),
			COMMON_PRESSURE_RIB_X_MINIMUM,
			COMMON_PRESSURE_RIB_X_MAXIMUM,
			COMMON_PRESSURE_RIB_SPRING_HEIGHT,
			COMMON_PRESSURE_RIB_CROWN_HEIGHT,
			COMMON_PRESSURE_RIB_RADIUS,
			rib_material,
			COMMON_RIB_NEAREST_VIEW_METRES
		)
	# Same correction as the corridor: a warm #ffe6bd lens over a cool #e6f2ec
	# pool. The common room is the module a crew lives in, and warm overheads are
	# both what such a room actually has and the single strongest thing available
	# for breaking the station's monochrome. It also reads from outside — this is
	# the only glazed volume on the station, and warm light through those panes
	# against the cool lattice is what makes the habitat look inhabited in the wide
	# shots. #e6f2ec -> #ffe0b4, energy 0.56 -> 0.76.
	#
	# The regrade follow-up. The hue correction above was right and its warm/cool
	# split is kept exactly as it is — warm overheads with the cool table display
	# as counterpoint is this room's deliberate inversion of the operations room,
	# because a crew lounge is warm and because that is what reads through the
	# station's only glazed wall from outside. What was wrong was reach, and it is
	# the same arithmetic as the operations room: Godot's omni falloff is a
	# windowed inverse power, `(1 - (d/range)^4)^2 * d^(-attenuation)`, and this
	# room is 10.6 m deep and was lit by one row of three lamps at its middle with
	# `omni_range = 5.6`. The rear window sill is 6.2 m from the nearest of them
	# and the front partition 6.2 m from the nearest of them, so both ends of the
	# room lay *outside the lights entirely* — a literal zero, not a dim value —
	# and the chair line at z = 25.45 sat at d/range = 0.70 where the window term
	# has already removed 42%. That is why the chairs went to silhouette when the
	# uniform ambient fill came out: they were never being lit by the room's own
	# fixtures, they were being lit by the fill.
	#
	# Two corrections, neither of them a level raise. The range goes 5.6 -> 9.0,
	# which changes nothing in the near field — at 0.5 m below the lens the window
	# term is 1.00 at either range, so the bright disc on the ceiling plate is
	# untouched — and restores the clipped tail: the deck beneath a lamp goes
	# 0.050 -> 0.078 and the seat of a chair on the observation line goes
	# 0.060 -> 0.118. And the single row of three becomes two rows of three, at
	# z = 20.5 over the shared table and z = 24.3 just in front of the observation
	# line, which are the two places people in this room actually are. Energy comes
	# down 0.76 -> 0.66 with the doubled count.
	#
	# The rear row's z is the single most load-bearing number in this room and it
	# was got wrong once. At z = 25.6 it sat *behind* the observation chairs, whose
	# backrests are at z = 25.07 and lean 6 degrees back. Rendered from the room's
	# doorway — the framing the committed harness uses, and the one the "chairs go
	# to silhouette" complaint was made about — the camera sees the -z face of
	# those backrests, and the surface normal against a lamp behind them gives
	# `n · l = -0.185`. Negative. That face was receiving *nothing*, and no amount
	# of range or energy on a lamp in that position could have changed it, because
	# the geometry was wrong rather than the level. Moved to z = 24.3 the same lamp
	# gives `n · l = +0.402` on the same face. This is the difference between the
	# chairs reading as furniture and reading as cut-outs, and it cost no light and
	# no energy.
	#
	# Neither row is put near the rear glazing: a ceiling lamp within a metre or so
	# of a window lays a sheet of light across the pane and turns the opening back
	# into a panel, which is the defect the sill cove below exists to fix, so the
	# window wall is lit from its own sill instead. The occupants' faces are lit by
	# that sill cove rather than by the ceiling, which is correct for a room whose
	# seating faces the view.
	#
	# Six discrete pools with falloff between them is the opposite of the uniform
	# fill the global pass removed: a fill adds one value to every surface however
	# it faces and wherever it sits, while these put a gradient down the room and
	# let a viewer see where the light comes from. Total lens area is held roughly
	# constant while the count doubles (2.35 x 0.25 -> 1.55 x 0.20, so 1.76 m^2 ->
	# 1.86 m^2) because `warm_light` is shared with the corridor cove strips: its
	# emission cannot be reduced to pay for more lenses here without dimming a
	# corridor that was not the problem, so the lenses are made smaller instead.
	_common_ceiling_light_body_transforms.clear()
	_common_ceiling_light_lens_transforms.clear()
	for light_z in [20.5, 24.3]:
		for light_x in [-4.7, 0.0, 4.7]:
			_common_ceiling_light_body_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(float(light_x), 4.58, float(light_z) - 0.2)
			))
			_common_ceiling_light_lens_transforms.append(Transform3D(
				Basis.IDENTITY, Vector3(float(light_x), 4.5, float(light_z) - 0.2)
			))
			_omni_light(common, "CommonPoolLight", Vector3(float(light_x), 4.1, float(light_z)), Color("ffe0b4"), 0.66, 9.0)
	_common_ceiling_light_body_batch = _multimesh_visual_stock(
		common,
		"CeilingLightBodies",
		_rounded_box_mesh(Vector3(1.95, 0.12, 0.46)),
		_materials["graphite"],
		_common_ceiling_light_body_transforms,
		&"CeilingLightBody"
	)
	# These six childless lenses remain exact copies in their owning room.
	# The world's protected dressing roster leaves this family out of its
	# anonymous merger, so this dedicated batch also removes five live renderers.
	_common_ceiling_light_lens_batch = _multimesh_visual_stock(
		common,
		"CeilingLightLenses",
		_rounded_box_mesh(Vector3(1.55, 0.035, 0.2)),
		_materials["warm_light"],
		_common_ceiling_light_lens_transforms,
		&"CeilingLightLens"
	)
	# The rear glazing, as a fixture.
	#
	# This room's back wall is four 3.4 m panes onto space and they were reading as
	# flat panels, because nothing distinguished a pane from the plate beside it:
	# the sill, header and mullions in front of them were the least-lit structure
	# in the module, so the frame that should tell a viewer this is an opening had
	# no more light on it than the glass. A window reads as a hole when its
	# surround is lit and the hole is not.
	#
	# So the sill gets a real fixture — a shallow warm cove along its top — and
	# three lamps that carry the strip's own hue. The warm edge makes the glazing
	# read as an inhabited room from both sides, while the table display remains
	# the cool counterpoint at working height. They are sited 0.65 m inboard of
	# the glass and below its lower edge, so the panes see them at a grazing angle
	# rather than face-on: a lamp closer than that puts a specular sheet across
	# the glass and
	# turns the window into a lit panel, which is precisely the defect being fixed
	# here and the same mistake `TableDisplayGlow` was first tuned into. This is
	# also a local warm practical at working height rather than anonymous fill.
	var sill_lens := _box(
		common,
		"RearSillCoveLens",
		Vector3(0.0, 0.99, 28.24),
		Vector3(14.2, 0.045, 0.16),
		_materials["warm_light"],
		false
	)
	_mark_authored_interior_warmth(sill_lens, &"common_room_sill_source")
	for glazing_x in [-5.2, 0.0, 5.2]:
		_mark_authored_interior_warmth(
			_fixture_practical(
				common,
				"RearGlazingSpill",
				Vector3(float(glazing_x), 1.18, 27.85),
				COMMON_WARM_SILL_COLOR,
				0.3,
				4.2
			),
			&"common_room_sill_spill"
		)
	# The table display was a lit rectangle lying on an unlit table. Its practical
	# is cool: it is the room's cool counterpoint against the warm overheads, and
	# it puts a gradient on the chair backs and the copper table edge so the
	# seating group reads as a group. Sited 0.8 m above the panel rather than the
	# 0.19 m it was first given — that close, a 0.34 omni made a blown specular
	# hotspot on the deck past the table edge and put the frame's near-blown
	# fraction up 0.43 points, which is the same defect this pass exists to remove.
	# Higher and weaker lights the table and stops there.
	_fixture_practical(common, "TableDisplayGlow", Vector3(0.0, 2.15, 21.45), Color("8fe6ea"), 0.26, 3.0)
	# MAP-004 family, second instance in this module. Yaw 180 -> 0.
	#
	# The connector legend was fixed by yawing it 180 so it faces the approach, and
	# the note left behind said "`OBSERVATION COMMON` in the same module already
	# yaws 180 for its reader." It does yaw 180, but its reader stands on the other
	# side of it, so the same number is the wrong one here.
	#
	# The two numbers that decide it: `TextMesh` renders its readable face toward
	# local +Z, and this legend hangs at z = 18.16 on the room side of
	# `CommonFrontLeft`, whose rear face is z = 18.11. Everyone who can see it is
	# at z > 18.16 looking back toward -z, so the glyph face has to point +z, which
	# is yaw 0. At yaw 180 it pointed -z, into the 0.05 m gap between itself and a
	# solid 5.0 m partition that no player can get behind — the room's own name
	# plate was legible from nowhere in the room. The connector legend keeps its
	# 180 because its reader really does walk in from -z; these are opposite cases
	# that happened to be given the same rotation.
	_text_sign(common, "OBSERVATION COMMON  //  MODERN INTERPRETATION", Vector3(-3.8, 3.95, 18.16), Vector3.ZERO, 0.2, _materials["teal"])
	# Wash behind the room legend, so the bulkhead it hangs on carries the sign's
	# own colour rather than the sign floating on flat plate.
	_fixture_practical(common, "CommonSignWash", Vector3(-3.8, 3.7, 18.5), Color("7fd8dc"), 0.3, 2.6)


## `sill_spans` is `[[centre_z, length], ...]`; empty means one full-length run.
##
## The starboard wall needs two runs rather than one. Its sill was a single
## 10.1 m box from z = 18.2 to 28.3, which crossed the side-branch doorway at
## z = 18.33..21.68 with 0.96 m of solid plate. Nobody had noticed, because the
## door was sealed and there was nothing behind it — but the moment the branch
## opens, that sill is a kerb across the threshold. The header stays continuous:
## it sits at y = 4.01..4.85, well clear of the 3.45 m door.
func _build_side_window_wall(parent: Node3D, side: float, pane_centers: Array, sill_spans: Array = []) -> void:
	var wall_x := side * 7.5
	var runs := sill_spans if not sill_spans.is_empty() else [[23.25, 10.1]]
	for run_variant in runs:
		var run: Array = run_variant
		_box(parent, "SideWindowSill", Vector3(wall_x, 0.48, float(run[0])), Vector3(0.42, 0.96, float(run[1])), _materials["shell_mid"])
	_box(parent, "SideWindowHeader", Vector3(wall_x, 4.43, 23.25), Vector3(0.42, 0.84, 10.1), _materials["shell_mid"])
	for pane_z_variant in pane_centers:
		var pane_z := float(pane_z_variant)
		_register_window(_box(parent, "SideWindowPane", Vector3(wall_x, 2.5, pane_z), Vector3(0.12, 3.18, 3.08), _materials["glass"]))
		# `tests/station_surface_playability_test.gd` freezes the annex
		# connector's clearance against this wall by naming the frame it measures
		# to, and only the first of several identically named siblings keeps a
		# readable name. The marker states that authority outright, so the world's
		# anonymous-dressing pass (`StationDressingBatch`) leaves the frames as
		# the discrete pieces that clearance is measured against instead of
		# reporting one aggregate bound across the whole room.
		_box(parent, "SideWindowFrameA", Vector3(wall_x, 2.5, pane_z - 1.65), Vector3(0.44, 3.25, 0.18), _materials["structural"]) \
			.set_meta("side_window_frame", true)
		_box(parent, "SideWindowFrameB", Vector3(wall_x, 2.5, pane_z + 1.65), Vector3(0.44, 3.25, 0.18), _materials["structural"]) \
			.set_meta("side_window_frame", true)


func _register_window(pane: Node3D) -> void:
	pane.set_meta("station_glazing", true)
	pane.set_meta("physical_pressure_barrier", true)
	_window_panes.append(pane)


func _build_common_chair(parent: Node3D, index: int, chair_position: Vector3, yaw: float) -> void:
	var chair := Node3D.new()
	chair.name = "CommonChair%02d" % (index + 1)
	chair.position = chair_position
	chair.rotation_degrees.y = yaw
	chair.set_meta("station_chair", true)
	chair.set_meta("chair_index", index)
	chair.set_meta("evidence_status", EVIDENCE_STATUS)
	parent.add_child(chair)
	_chair_nodes.append(chair)
	# Preserve the interaction frame and the four independently owned colliders.
	StationSeat.install(chair, 0.22, 180.0, 1.2, 0.0, "COMMON CHAIR %02d" % (index + 1))
	_prepare_common_chair_mesh()
	for part: Dictionary in _common_chair_parts:
		var part_name := String(part.name)
		if part_name not in ["Pedestal", "Foot", "Seat"]:
			continue
		var body := StaticBody3D.new()
		body.name = part_name
		body.transform = part.transform
		body.collision_layer = WORLD_LAYER
		body.collision_mask = 0
		chair.add_child(body)
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		if part_name in ["Pedestal", "Foot"]:
			var shape := CylinderShape3D.new()
			shape.radius = 0.16 if part_name == "Pedestal" else 0.46
			shape.height = 0.84 if part_name == "Pedestal" else 0.14
			collision.shape = shape
		else:
			var shape := BoxShape3D.new()
			shape.size = Vector3(0.94, 0.2, 0.9)
			collision.shape = shape
		body.add_child(collision)
	# Keep the tilted backrest on its original GPU transform and material path.
	_box(chair, "Back", Vector3(0, 1.43, -0.38), Vector3(0.92, 1.28, 0.2), _materials["observation_backrest"], true, Vector3(-6, 0, 0))
	var visual := MeshInstance3D.new()
	visual.name = "ChairRenderBatch"
	visual.mesh = _common_chair_mesh
	for surface_index in COMMON_CHAIR_MATERIAL_KEYS.size():
		visual.set_surface_override_material(surface_index, _materials[COMMON_CHAIR_MATERIAL_KEYS[surface_index]])
	# The established piece index preserves per-part support discovery and named
	# inspection without treating the empty space inside a chair's union as solid.
	visual.set_meta(StationDressingBatch.AUTHORED_PIECE_INDEX_META, _common_chair_parts.duplicate(true))
	chair.add_child(visual)


func _prepare_common_chair_mesh() -> void:
	if _common_chair_mesh != null:
		return
	var bearing := TorusMesh.new()
	bearing.inner_radius = 0.16
	bearing.outer_radius = 0.24
	bearing.rings = 48
	bearing.ring_segments = 16
	TorusGeometryBudget.declare_nearest_view(bearing, COMMON_CHAIR_BEARING_NEAREST_VIEW_METRES)
	# Finalize the existing profile before baking: the later TorusMesh sweep
	# cannot retessellate an ArrayMesh, and the intended recipe is 24 x 8 / 384.
	TorusGeometryBudget.apply_profile(bearing, 1.0, TorusGeometryBudget.PROFILE_OCCLUDED_CHAIR_BEARING)
	_common_chair_parts = [
		_common_chair_part("Pedestal", _common_chair_cylinder(0.16, 0.84), Vector3(0, 0.42, 0), 0),
		_common_chair_part("Foot", _common_chair_cylinder(0.46, 0.14), Vector3(0, 0.08, 0), 1),
		_common_chair_part("Bearing", bearing, Vector3(0, 0.72, 0), 2),
		_common_chair_part("Seat", _rounded_box_mesh(Vector3(0.94, 0.2, 0.9)), Vector3(0, 0.84, 0), 3),
	]
	(_common_chair_parts[2].metadata as Dictionary)[TorusGeometryBudget.PROFILE_META] = TorusGeometryBudget.PROFILE_OCCLUDED_CHAIR_BEARING
	for side: float in [-1.0, 1.0]:
		var suffix := "Port" if side < 0.0 else "Starboard"
		var arm_x := side * 0.54
		var arm_from := Vector3(arm_x, 0.83, -0.05)
		var arm_to := Vector3(arm_x, 1.17, -0.05)
		_common_chair_parts.append(_common_chair_part(
			"ArmSupport" + suffix, _common_chair_cylinder(0.045, (arm_to - arm_from).length()),
			(arm_from + arm_to) * 0.5, 0
		))
		_common_chair_parts.append(_common_chair_part(
			"ArmPad" + suffix, _rounded_box_mesh(Vector3(0.14, 0.1, 0.58)), Vector3(side * 0.54, 1.2, 0), 4
		))
	_common_chair_mesh = ArrayMesh.new()
	_common_chair_mesh.resource_name = "HabitatCommonChairExactFiveFinishes"
	for surface_index in COMMON_CHAIR_MATERIAL_KEYS.size():
		_common_chair_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _common_chair_surface(surface_index))


func _common_chair_cylinder(radius: float, height: float) -> ArrayMesh:
	return StationSurfaceKit.chamfered_cylinder_mesh_cached(
		radius, radius, height, StationSurfaceKit.radial_segments_for(radius), _chamfered_cylinder_cache
	)


func _common_chair_part(
		part_name: String, mesh: Mesh, position: Vector3, surface_index: int,
		rotation_degrees_value: Vector3 = Vector3.ZERO
	) -> Dictionary:
	var placement := Transform3D(Basis.from_euler(rotation_degrees_value * PI / 180.0), position)
	return {
		"name": part_name, "transform": placement, "local_transform": placement,
		"mesh": mesh, "mesh_id": mesh.get_instance_id(), "mesh_retained": true,
		"aabb": mesh.get_aabb(), "metadata": {}, "surfaces": 1,
		"materials": [_materials[COMMON_CHAIR_MATERIAL_KEYS[surface_index]]],
		"surface_index": surface_index, "visible": true,
		"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
		"gi_mode": GeometryInstance3D.GI_MODE_STATIC,
	}


## Same indexed triangle arithmetic as StationDressingBatch, scoped to the
## rigid chair recipe. Source UVs, tangent handedness and triangle order survive.
func _common_chair_surface(surface_index: int) -> Array:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var colors := PackedColorArray()
	var has_uv2 := false
	var has_colors := false
	var indices := PackedInt32Array()
	for part: Dictionary in _common_chair_parts:
		if int(part.surface_index) != surface_index:
			continue
		var mesh := part.mesh as Mesh
		var source := mesh.surface_get_arrays(0)
		var positions: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
		var source_normals: PackedVector3Array = source[Mesh.ARRAY_NORMAL]
		var source_tangents: PackedFloat32Array = source[Mesh.ARRAY_TANGENT]
		var placement: Transform3D = part.transform
		var normal_basis := placement.basis.inverse().transposed()
		var offset := vertices.size()
		for index in positions.size():
			vertices.append(placement * positions[index])
			normals.append((normal_basis * source_normals[index]).normalized())
			var tangent := placement.basis * Vector3(
				source_tangents[index * 4], source_tangents[index * 4 + 1], source_tangents[index * 4 + 2]
			)
			tangents.append_array(PackedFloat32Array([tangent.x, tangent.y, tangent.z, source_tangents[index * 4 + 3]]))
		uvs.append_array(source[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
		var source_uv2 = source[Mesh.ARRAY_TEX_UV2]
		var source_colors = source[Mesh.ARRAY_COLOR]
		for index in positions.size():
			if source_uv2 is PackedVector2Array and source_uv2.size() == positions.size():
				uv2s.append(source_uv2[index])
				has_uv2 = true
			else:
				uv2s.append(Vector2.ZERO)
			if source_colors is PackedColorArray and source_colors.size() == positions.size():
				colors.append(source_colors[index])
				has_colors = true
			else:
				colors.append(Color.WHITE)
		var source_indices := PackedInt32Array()
		if source[Mesh.ARRAY_INDEX] is PackedInt32Array:
			source_indices = source[Mesh.ARRAY_INDEX]
		if source_indices.is_empty():
			for index in positions.size():
				indices.append(offset + index)
		else:
			for index in source_indices:
				indices.append(offset + index)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	if has_uv2:
		arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	if has_colors:
		arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays


func _build_service_detail(structure: Node3D) -> void:
	var service := Node3D.new()
	service.name = "MaintenanceServiceLayer"
	service.set_meta("station_service_layer", true)
	service.set_meta("evidence_status", EVIDENCE_STATUS)
	structure.add_child(service)
	_pipe_collar_mesh = TorusMesh.new()
	_pipe_collar_mesh.inner_radius = PIPE_COLLAR_INNER_RADIUS
	_pipe_collar_mesh.outer_radius = PIPE_COLLAR_OUTER_RADIUS
	_pipe_collar_mesh.rings = PIPE_COLLAR_RINGS
	_pipe_collar_mesh.ring_segments = PIPE_COLLAR_RING_SEGMENTS
	TorusGeometryBudget.apply(_pipe_collar_mesh, 1.0, ENVIRONMENTAL_MAIN_COLLAR_NEAREST_VIEW_METRES)

	# A high-mounted service run keeps every route clear while adding the pipes,
	# cabinets, valves, and maintenance access expected of a modernised facility.
	for side in [-1.0, 1.0]:
		var pipe_x := float(side) * 5.75
		var main_pipe := _beam_between(service, "EnvironmentalMain", Vector3(pipe_x, 3.6, 2.8), Vector3(pipe_x, 3.6, 17.45), 0.12, _materials["copper"], false)
		_register_service(main_pipe, &"environmental-main")
		for valve_z in [4.6, 9.9, 15.2]:
			var collar := _torus(service, "PipeCollar", Vector3(pipe_x, 3.6, float(valve_z)), PIPE_COLLAR_INNER_RADIUS, PIPE_COLLAR_OUTER_RADIUS, _materials["graphite"], Vector3(90, 0, 0), _pipe_collar_mesh)
			_register_service(collar, &"pipe-collar")
			var valve := _torus(service, "IsolationValve", Vector3(pipe_x - float(side) * 0.18, 3.25, float(valve_z)), 0.15, 0.23, _materials["red"], Vector3(0, 90, 0), null, ISOLATION_VALVE_NEAREST_VIEW_METRES)
			_register_service(valve, &"isolation-valve")
	var cabinet_louvre_transforms: Array[Transform3D] = []
	for cabinet_index in 3:
		var cabinet_z := 4.35 + float(cabinet_index) * 5.05
		var cabinet := _box(service, "ServiceCabinet%02d" % (cabinet_index + 1), Vector3(-5.78, 2.05, cabinet_z), Vector3(0.48, 2.25, 1.35), _materials["shell_light"], false)
		_register_service(cabinet, &"service-cabinet")
		# `graphite` -> `structural`, plus a door seam, three louvres and a handle.
		#
		# Found by standing in a bunk alcove and looking at the wall. These three
		# cabinets are on the port outer wall *inside* alcoves 1, 2 and 3, and at
		# 1.76 x 0.98 m of #172226 the inset was not reading as a recessed door, it
		# was reading as a hole punched in the wall of somebody's bedroom — the
		# largest black shape in the habitat and the first thing the eye went to
		# from the bunk. `structural` is the module's painted-steel grey and it
		# carries the panel family, so the recess now reads as a door set back in
		# its frame, which is what it always was.
		_box(service, "CabinetInset", Vector3(-5.52, 2.05, cabinet_z), Vector3(0.035, 1.76, 0.98), _materials["structural"], false)
		_box(service, "CabinetDoorSeam", Vector3(-5.5, 2.05, cabinet_z), Vector3(0.025, 1.72, 0.03), _materials["graphite"], false)
		for louvre_index in 3:
			cabinet_louvre_transforms.append(
				Transform3D(
					Basis.IDENTITY,
					Vector3(-5.5, 1.42 + float(louvre_index) * 0.16, cabinet_z)
				)
			)
		_box(service, "CabinetHandle", Vector3(-5.48, 2.05, cabinet_z + 0.34), Vector3(0.05, 0.30, 0.05), _materials["brass"], false)
		var status_lit := cabinet_index != 1
		_box(service, "CabinetStatus", Vector3(-5.5, 2.55, cabinet_z), Vector3(0.03, 0.16, 0.55), _materials["teal"] if status_lit else _materials["amber"], false)
		# The status lens was emissive and lit nothing, which is the case this
		# module's own `_fixture_practical` note exists for. These three cabinets
		# stand on the port outer wall 5.5 m off the centreline, and the corridor's
		# pool lights have a 5.4 m range from x = 0, so the entire outboard wall of
		# the three port alcoves was outside every light in the module — a literal
		# zero. That is why the inset read black whatever albedo it was given.
		_fixture_practical(
			service,
			"CabinetStatusWash",
			Vector3(-5.18, 2.35, cabinet_z),
			Color("7fd8dc") if status_lit else Color("f3c076"),
			0.26,
			2.4
		)
	_multimesh_boxes(
		service,
		"CabinetLouvres",
		Vector3(0.03, 0.05, 0.62),
		_materials["graphite"],
		cabinet_louvre_transforms
	)
	_hatch_fastener_transforms.clear()
	for hatch_z in [5.1, 10.15, 15.2]:
		var hatch := _box(service, "FloorServiceHatch", Vector3(0, 0.058, float(hatch_z)), Vector3(1.35, 0.025, 0.92), _materials["graphite"], false)
		_register_service(hatch, &"service-hatch")
		for fastener_x in [-0.52, 0.52]:
			for fastener_z in [-0.31, 0.31]:
				_hatch_fastener_transforms.append(
					Transform3D(
						Basis.IDENTITY,
						Vector3(
							float(fastener_x),
							0.08,
							float(hatch_z) + float(fastener_z)
						)
					)
				)
	_hatch_fastener_mesh = StationSurfaceKit.chamfered_cylinder_mesh_cached(
		HATCH_FASTENER_RADIUS,
		HATCH_FASTENER_RADIUS,
		HATCH_FASTENER_HEIGHT,
		StationSurfaceKit.radial_segments_for(HATCH_FASTENER_RADIUS),
		_chamfered_cylinder_cache
	)
	_hatch_fastener_batch = _multimesh_visual_stock(
		service,
		"HatchFasteners",
		_hatch_fastener_mesh,
		_materials["brass"],
		_hatch_fastener_transforms,
		&"HatchFastener"
	)


func _register_service(node: Node3D, service_class: StringName) -> void:
	node.set_meta("station_service_detail", true)
	node.set_meta("service_class", service_class)
	_service_nodes.append(node)


## The side branch, and what is now behind it.
##
## This door was a deliberate closed endpoint: a locked, explicitly deferred
## StationDoor with a 0.32 m graphite backstop behind it, so that "no source
## proves an adjacent room" was true in geometry and not only in a label. That
## was the right call while the module had nothing to put there.
##
## It is now a garden bay, and the evidence position is unchanged by that. Every
## room in this module is modern design — the six-alcove plan, the observation
## common function, the furniture, the doors, the connector — and this one is
## exactly as modern as the rest and is labelled the same way. What must not
## change, and does not, is the record: no source describes anything behind this
## door, the original habitat's contents are unknown, and nothing here is
## represented as recovered geometry. A locked door and an invented room are
## equally honest as long as the ledger says which is which; a room that claimed
## provenance would not be.
##
## What it is. A hydroponic garden under a glazed cupola: a nutrient column on
## the axis, a raised planting bed around its foot, five grow racks around it
## under magenta lamps, a potting bench, a nutrient tank cluster, and a bench ring
## under the perimeter glazing. Greenery is the strongest single statement a
## station interior can make that people live in it, and this module is the one
## place on the station where that is the subject. It is also the only saturated
## colour and the only organic silhouette anywhere in the build.
func _create_side_branch(structure: Node3D) -> Node3D:
	var branch := Node3D.new()
	branch.name = "SideBranchGarden"
	branch.set_meta("station_room", true)
	branch.set_meta("room_id", &"garden-cupola")
	branch.set_meta("content_status", &"modern_interpretation_no_source")
	branch.set_meta("evidence_status", EVIDENCE_STATUS)
	structure.add_child(branch)
	return branch


func _build_side_branch(structure: Node3D) -> void:
	var branch := _create_side_branch(structure)
	_build_branch_link(branch)
	_build_garden_shell(branch)
	_build_garden_column(branch)
	_build_garden_racks(branch)
	_build_garden_service(branch)


## The 3.3 m link between the common room's starboard door and the garden.
##
## The floor starts at x = 7.3 rather than at the door, because `CommonFloor`
## ends at 7.5 and a link starting at 7.7 would have left a 0.2 m hole in the
## deck at the threshold. It overlaps instead.
func _build_branch_link(branch: Node3D) -> void:
	var link := Node3D.new()
	link.name = "BranchLink"
	link.set_meta("clear_width", DOOR_CLEAR_WIDTH)
	branch.add_child(link)

	_box(link, "LinkFloor", Vector3(8.95, -0.25, 20.0), Vector3(3.30, 0.5, 3.20), _materials["shell_light_floor"])
	_box(link, "LinkFloorInset", Vector3(8.98, 0.025, 20.0), Vector3(3.10, 0.045, 2.70), _materials["floor"], false)
	for edge_z in [-1.36, 1.36]:
		_box(link, "LinkLaneEdge", Vector3(8.98, 0.052, 20.0 + float(edge_z)), Vector3(3.10, 0.035, 0.08), _materials["teal_dim"], false)
	_box(link, "LinkCeiling", Vector3(8.95, 4.05, 20.0), Vector3(3.30, 0.42, 3.20), _materials["shell_mid"])
	for wall_z in [18.55, 21.45]:
		var outward := 1.0 if wall_z > 20.0 else -1.0
		_box(link, "LinkSill", Vector3(8.98, 0.48, float(wall_z)), Vector3(3.10, 0.96, 0.36), _materials["shell_mid"])
		_box(link, "LinkHeader", Vector3(8.98, 3.62, float(wall_z)), Vector3(3.10, 0.44, 0.36), _materials["shell_mid"])
		# Pane 0.96..3.40 and mullions 0.95..3.41, so the glazing meets the sill top
		# at 0.96 and the header underside at 3.40 instead of stopping 0.04 m short
		# of the header the way it was first sized.
		_register_window(_box(link, "LinkPane", Vector3(8.98, 2.18, float(wall_z)), Vector3(2.90, 2.44, 0.12), _materials["glass"]))
		for mullion_x in [7.85, 10.05]:
			_box(link, "LinkMullion", Vector3(float(mullion_x), 2.18, float(wall_z)), Vector3(0.20, 2.46, 0.38), _materials["structural"])
		var rail_z := float(wall_z) - outward * 0.14
		_beam_between(link, "LinkGuardRail", Vector3(7.60, 1.06, rail_z), Vector3(10.30, 1.06, rail_z), 0.05, _materials["brass"], false)
	_box(link, "LinkCoveLens", Vector3(8.95, 3.88, 20.0), Vector3(2.40, 0.045, 0.16), _materials["warm_light"], false)
	_fixture_practical(link, "LinkLight", Vector3(8.95, 3.55, 20.0), Color("ffdfb0"), 0.44, 4.2)
	# Reader walks out of the common room in the +x direction, so the glyph face
	# has to point -x: yaw -90 puts the sign's local +Z on module -X.
	_text_sign(link, "GARDEN BAY  //  MODERN INTERPRETATION", Vector3(10.28, 3.12, 18.42), Vector3(0, -90, 0), 0.17, _materials["teal"])


## Floor, walls and the glazed cupola drum over the middle of the bay.
func _build_garden_shell(branch: Node3D) -> void:
	var shell := Node3D.new()
	shell.name = "GardenShell"
	branch.add_child(shell)

	# 8.60 x 12.00 m -> 11.18 x 15.60 m: both horizontal room dimensions grow
	# by exactly 30%. The original x-min remains fixed so the branch-link doorway
	# still meets the pressure shell; only the perimeter envelope changes.
	_box(shell, "GardenFloor", Vector3(15.69, -0.25, 20.2), Vector3(11.18, 0.5, 15.60), _materials["shell_light_floor"])
	_box(shell, "GardenFloorInset", Vector3(15.69, 0.025, 20.2), Vector3(10.48, 0.045, 14.80), _materials["floor"], false)
	_torus(shell, "GardenDeckRing", Vector3(14.4, 0.056, 20.2), 3.02, 3.16, _materials["teal_dim"])
	_torus(shell, "GardenDeckRingInner", Vector3(14.4, 0.056, 20.2), 1.86, 1.96, _materials["teal_dim"])

	# Perimeter: solid sill, glazing, header. The inner wall is solid apart from
	# the link opening, because it backs onto the common room's starboard sill.
	var wall_runs := [
		# [sill centre, sill size, pane centre, pane size]
		[Vector3(21.07, 0.5, 20.2), Vector3(0.42, 1.00, 15.60), Vector3(21.07, 2.55, 20.2), Vector3(0.14, 3.10, 14.70)],
		[Vector3(15.69, 0.5, 27.81), Vector3(11.18, 1.00, 0.42), Vector3(15.69, 2.55, 27.81), Vector3(10.28, 3.10, 0.14)],
		[Vector3(15.69, 0.5, 12.59), Vector3(11.18, 1.00, 0.42), Vector3(15.69, 2.55, 12.59), Vector3(10.28, 3.10, 0.14)],
	]
	for run_index in wall_runs.size():
		var run: Array = wall_runs[run_index]
		var sill_center := run[0] as Vector3
		var sill_size := run[1] as Vector3
		_box(shell, "GardenSill%02d" % (run_index + 1), sill_center, sill_size, _materials["shell_mid"])
		_box(
			shell,
			"GardenHeader%02d" % (run_index + 1),
			Vector3(sill_center.x, 4.40, sill_center.z),
			Vector3(sill_size.x, 0.80, sill_size.z),
			_materials["shell_mid"]
		)
		_register_window(_box(shell, "GardenPane%02d" % (run_index + 1), run[2] as Vector3, run[3] as Vector3, _materials["glass"]))
	# The inner wall backs onto the common room and is plate rather than glass, and
	# the link cuts a real hole through it. Sill *and* plate are both built as two
	# returns: a single full-width sill would lay a 1.0 m kerb straight across the
	# doorway, which is the identical defect the starboard sill in the common room
	# had and the reason that one is two runs now as well. The header stays one
	# piece because it sits at y = 4.00..4.80, clear above the link's 3.84 m soffit.
	_box(shell, "GardenHeader04", Vector3(10.31, 4.40, 20.2), Vector3(0.42, 0.80, 15.60), _materials["shell_mid"])
	for inner_run in [[15.375, 5.99], [24.825, 6.39]]:
		var inner: Array = inner_run
		_box(shell, "GardenSill04", Vector3(10.31, 0.5, float(inner[0])), Vector3(0.42, 1.00, float(inner[1])), _materials["shell_mid"])
		_box(shell, "GardenInnerWall", Vector3(10.31, 2.55, float(inner[0])), Vector3(0.42, 3.10, float(inner[1])), _materials["shell_mid"])
	for mullion_z in [14.80, 20.20, 25.60]:
		_box(shell, "GardenMullionOuter", Vector3(21.07, 2.55, float(mullion_z)), Vector3(0.48, 3.20, 0.24), _materials["structural"])
	for mullion_x in [12.30, 15.69, 19.08]:
		for wall_z in [27.81, 12.59]:
			_box(shell, "GardenMullionEnd", Vector3(float(mullion_x), 2.55, float(wall_z)), Vector3(0.24, 3.20, 0.48), _materials["structural"])
	# The ceiling is a ring, not a lid.
	#
	# Built first as one 8.6 x 12 m slab, which meant the cupola stood on a solid
	# soffit: from inside the bay you saw a flat plate, the drum lit nothing, and
	# the oculus opened onto the back of the ceiling. Rendered, the entire reason
	# for the room's roof was invisible. Four runs leave a 5.8 x 6.0 m opening under
	# the drum, and the 2.94..3.34 m curb torus overlaps the two side runs at
	# x = 11.5 and 17.3 so the opening is framed rather than hanging.
	for ceiling_z in [14.80, 25.60]:
		_box(shell, "GardenCeiling", Vector3(15.69, 5.02, float(ceiling_z)), Vector3(11.18, 0.44, 4.80), _materials["shell_mid"])
	# The inner run stays fixed with the cupola; the outer run extends to the new
	# hull wall. This leaves the original 5.8 x 6.0 m cupola opening untouched.
	for ceiling_run in [[10.80, 1.40], [19.29, 3.98]]:
		_box(shell, "GardenCeiling", Vector3(float(ceiling_run[0]), 5.02, 20.2), Vector3(float(ceiling_run[1]), 0.44, 5.80), _materials["shell_mid"])

	# The cupola. An octagonal glazed drum standing on the ceiling plate, capped
	# by a ring of eight sloped segments around a glass oculus. Its floor opening
	# is the reason the ceiling reads as a soffit rather than a lid.
	_torus(shell, "CupolaCurb", Vector3(14.4, 4.86, 20.2), 2.94, 3.34, _materials["structural"])
	var cupola_post_transforms: Array[Transform3D] = []
	var cupola_cap_transforms: Array[Transform3D] = []
	for facet_index in 8:
		var facet_angle := deg_to_rad(float(facet_index) * 45.0)
		# Position uses (sin(a), cos(a)); a long local-X facet is tangent only at
		# yaw +a. The old -a sign turned diagonal panes/caps into radial spokes.
		var facet_yaw := float(facet_index) * 45.0
		var facet_position := Vector3(14.4 + sin(facet_angle) * 3.16, 5.98, 20.2 + cos(facet_angle) * 3.16)
		_register_window(
			_box(shell, "CupolaPane%02d" % (facet_index + 1), facet_position, Vector3(2.46, 1.76, 0.12), _materials["glass"], true, Vector3(0, facet_yaw, 0))
		)
		# Mullions and cap segments are batched: 16 identical boxes at 16 known
		# transforms. Posts are visual-only; the caps derive one sibling collision
		# body below. The panes stay individual pressure-barrier bodies.
		var post_angle := deg_to_rad(float(facet_index) * 45.0 + 22.5)
		cupola_post_transforms.append(
			Transform3D(
				Basis.from_euler(Vector3(0, deg_to_rad(-float(facet_index) * 45.0 - 22.5), 0)),
				Vector3(14.4 + sin(post_angle) * 3.16, 5.98, 20.2 + cos(post_angle) * 3.16)
			)
		)
		cupola_cap_transforms.append(
			Transform3D(
				Basis.from_euler(Vector3(0, deg_to_rad(facet_yaw), 0)),
				Vector3(14.4 + sin(facet_angle) * 2.42, 6.98, 20.2 + cos(facet_angle) * 2.42)
			)
		)
	_multimesh_boxes(shell, "CupolaPosts", Vector3(0.26, 1.94, 0.26), _materials["structural"], cupola_post_transforms)
	var cupola_caps := _multimesh_boxes(
		shell, "CupolaCaps", Vector3(2.30, 0.24, 1.28), _materials["shell_light"], cupola_cap_transforms
	)
	_multimesh_box_collision(shell, "CupolaCapCollision", cupola_caps)
	_torus(shell, "CupolaCapRing", Vector3(14.4, 6.92, 20.2), 3.02, 3.30, _materials["copper"])
	_register_window(_cylinder(shell, "CupolaOculus", Vector3(14.4, 7.02, 20.2), 1.94, 0.10, _materials["glass"], true))
	# Three lens housings on the drum curb, one light between them.
	#
	# Built first as three lamps, one per housing, and cut to a single lantern at
	# the crown under whole-scene light-budget pressure. The three housings stand on
	# a 2.70 m radius, so a lamp on the axis at the same height is within 2.70 m of
	# every one of them and the pools they would have cast overlap almost
	# completely — the room reads the same and the census is two lights lighter.
	# Same call `aft_junction_stack` makes for its eight-tile arc.
	var cupola_downlight_body_transforms: Array[Transform3D] = []
	var cupola_downlight_lens_transforms: Array[Transform3D] = []
	for downlight_index in CUPOLA_DOWNLIGHT_COPY_COUNT:
		var downlight_angle: float = [30.0, 150.0, 270.0][downlight_index]
		var down_radians := deg_to_rad(float(downlight_angle))
		var down_x := 14.4 + sin(down_radians) * 2.70
		var down_z := 20.2 + cos(down_radians) * 2.70
		var body_transform := Transform3D(Basis.IDENTITY, Vector3(down_x, 4.98, down_z))
		var lens_transform := Transform3D(Basis.IDENTITY, Vector3(down_x, 4.88, down_z))
		var body_anchor := Marker3D.new()
		body_anchor.name = "CupolaDownlightBody%02d" % (downlight_index + 1)
		body_anchor.transform = body_transform
		body_anchor.set_meta("presentation_only", true)
		body_anchor.set_meta("collision_free", true)
		shell.add_child(body_anchor)
		var lens_anchor := Marker3D.new()
		lens_anchor.name = "CupolaDownlightLens%02d" % (downlight_index + 1)
		lens_anchor.transform = lens_transform
		lens_anchor.set_meta("presentation_only", true)
		lens_anchor.set_meta("collision_free", true)
		shell.add_child(lens_anchor)
		cupola_downlight_body_transforms.append(body_transform)
		cupola_downlight_lens_transforms.append(lens_transform)
	var cupola_downlight_bodies := _multimesh_boxes(shell, "CupolaDownlightBodies", Vector3(0.40, 0.14, 0.40), _materials["graphite"], cupola_downlight_body_transforms)
	cupola_downlight_bodies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cupola_downlight_lenses := _multimesh_boxes(shell, "CupolaDownlightLenses", Vector3(0.30, 0.035, 0.30), _materials["warm_light"], cupola_downlight_lens_transforms)
	cupola_downlight_lenses.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fixture_practical(shell, "CupolaDownlight", Vector3(14.4, 4.70, 20.2), Color("ffe0b4"), 0.72, 7.2)

	# Bench ring under the glazing. Three runs, each on its own four legs.
	var bench_runs := [
		[Vector3(17.92, 0.45, 18.30), Vector3(0.56, 0.10, 3.00), true],
		[Vector3(17.92, 0.45, 22.10), Vector3(0.56, 0.10, 3.00), true],
		[Vector3(14.40, 0.45, 14.92), Vector3(3.20, 0.10, 0.56), false],
	]
	_garden_bench_leg_longitudinal_transforms.clear()
	_garden_bench_leg_transverse_transforms.clear()
	for bench_index in bench_runs.size():
		var bench: Array = bench_runs[bench_index]
		var bench_center := bench[0] as Vector3
		var bench_size := bench[1] as Vector3
		var along_z := bool(bench[2])
		_box(shell, "GardenBench%02d" % (bench_index + 1), bench_center, bench_size, _materials["shell_light"])
		for leg_sign in [-1.0, 1.0]:
			var leg_offset := (bench_size.z if along_z else bench_size.x) * 0.5 - 0.26
			var leg_position := bench_center + (
				Vector3(0, 0, float(leg_sign) * leg_offset) if along_z else Vector3(float(leg_sign) * leg_offset, 0, 0)
			)
			leg_position.y = 0.20
			var leg_transform := Transform3D(Basis.IDENTITY, leg_position)
			if along_z:
				_garden_bench_leg_longitudinal_transforms.append(leg_transform)
			else:
				_garden_bench_leg_transverse_transforms.append(leg_transform)
		_box(
			shell,
			"GardenBenchPad",
			bench_center + Vector3(0, 0.09, 0),
			Vector3(bench_size.x - 0.10, 0.08, bench_size.z - 0.10),
			_materials["fabric"],
			false
		)
	_garden_bench_leg_longitudinal_batch = _multimesh_boxes(
		shell,
		"GardenBenchLegsLongitudinal",
		GARDEN_BENCH_LEG_LONGITUDINAL_SIZE,
		_materials["structural"],
		_garden_bench_leg_longitudinal_transforms
	)
	_garden_bench_leg_transverse_batch = _multimesh_boxes(
		shell,
		"GardenBenchLegsTransverse",
		GARDEN_BENCH_LEG_TRANSVERSE_SIZE,
		_materials["structural"],
		_garden_bench_leg_transverse_transforms
	)


## The nutrient column on the room's axis and the planting bed around its foot.
func _build_garden_column(branch: Node3D) -> void:
	var column := Node3D.new()
	column.name = "GardenColumn"
	branch.add_child(column)

	_cylinder(column, "ColumnBase", Vector3(14.4, 0.14, 20.2), 0.86, 0.28, _materials["structural"], true)
	# Core 0.28 -> 0.17 and glow 0.20 -> 0.27. The glow tube was built *inside* the
	# opaque core, so the nutrient column rendered as a black post with a glass
	# sleeve around it and the room's one vertical light source was hidden inside
	# its own structure.
	_cylinder(column, "ColumnCore", Vector3(14.4, 2.60, 20.2), 0.17, 4.64, _materials["structural"], true)
	_cylinder(column, "ColumnGlow", Vector3(14.4, 2.60, 20.2), 0.34, 4.40, _materials["teal"], false)
	_cylinder(column, "ColumnSleeve", Vector3(14.4, 2.60, 20.2), 0.46, 4.64, _materials["glass"], false)
	_garden_column_collar_mesh = TorusMesh.new()
	_garden_column_collar_mesh.inner_radius = GARDEN_COLUMN_COLLAR_INNER_RADIUS
	_garden_column_collar_mesh.outer_radius = GARDEN_COLUMN_COLLAR_OUTER_RADIUS
	_garden_column_collar_mesh.rings = GARDEN_COLUMN_COLLAR_AUTHORED_RINGS
	_garden_column_collar_mesh.ring_segments = GARDEN_COLUMN_COLLAR_AUTHORED_RING_SEGMENTS
	# Eagerly apply the same global budget the collars already received in
	# ShipyardWorld so the retained shared resource is honest even when Habitat is
	# validated synchronously on its own. The first ordinary renderer remains the
	# stable capture landmark; only its two anonymous, authority-free siblings batch.
	TorusGeometryBudget.apply(_garden_column_collar_mesh, 1.0)
	var collar_transforms := _garden_column_collar_transforms()
	_torus(
		column,
		"ColumnCollar",
		collar_transforms[0].origin,
		GARDEN_COLUMN_COLLAR_INNER_RADIUS,
		GARDEN_COLUMN_COLLAR_OUTER_RADIUS,
		_materials["copper"],
		Vector3.ZERO,
		_garden_column_collar_mesh
	)
	_garden_column_collar_batch_transforms.assign(collar_transforms.slice(1))
	_garden_column_collar_batch = _multimesh_visual_stock(
		column,
		"ColumnCollarBatch",
		_garden_column_collar_mesh,
		_materials["copper"],
		_garden_column_collar_batch_transforms,
		&"ColumnCollar"
	)
	_cylinder(column, "ColumnHead", Vector3(14.4, 5.07, 20.2), 0.72, 0.30, _materials["structural"], true)
	_torus(column, "ColumnHeadRing", Vector3(14.4, 5.16, 20.2), 0.72, 0.90, _materials["copper"], Vector3.ZERO, null, GARDEN_COLUMN_HEAD_RING_NEAREST_VIEW_METRES)
	for feed_angle in [45.0, 165.0, 285.0]:
		var feed_radians := deg_to_rad(float(feed_angle))
		# Runs to the cupola curb at 4.86, not out to radius 2.90 at y = 3.42 where
		# it was first drawn, which left three copper feed lines with their outboard
		# ends terminating in open air 1.1 m above the racks.
		_beam_between(
			column,
			"ColumnFeed",
			Vector3(14.4 + sin(feed_radians) * 0.44, 4.90, 20.2 + cos(feed_radians) * 0.44),
			Vector3(14.4 + sin(feed_radians) * 3.02, 4.86, 20.2 + cos(feed_radians) * 3.02),
			0.055,
			_materials["copper"],
			false
		)
	_fixture_practical(column, "ColumnGlowSpill", Vector3(14.4, 2.60, 20.2), Color("8fe6ea"), 0.40, 4.6)

	# Raised planting bed: eight kerb segments on the deck, soil inside, planting
	# whose undersides are the 0.40 m soil surface.
	for kerb_index in 8:
		var kerb_angle := deg_to_rad(float(kerb_index) * 45.0)
		_box(
			column,
			"BedKerb%02d" % (kerb_index + 1),
			Vector3(14.4 + sin(kerb_angle) * 1.52, 0.23, 20.2 + cos(kerb_angle) * 1.52),
			Vector3(1.28, 0.46, 0.30),
			_materials["structural"],
			true,
			# Position uses (sin(a), cos(a)); yaw +a keeps long local X tangent.
			Vector3(0, float(kerb_index) * 45.0, 0)
		)
	_cylinder(column, "BedSoil", Vector3(14.4, 0.20, 20.2), 1.52, 0.40, _materials["graphite"], true)
	var bed_planting := [
		[0.0, 1.18, 0.46, 0.62], [42.0, 0.94, 0.34, 0.44], [88.0, 1.22, 0.52, 0.70],
		[131.0, 0.86, 0.30, 0.38], [176.0, 1.16, 0.44, 0.58], [219.0, 1.00, 0.36, 0.48],
		[262.0, 1.24, 0.50, 0.66], [305.0, 0.90, 0.32, 0.42], [24.0, 0.62, 0.28, 0.34],
		[152.0, 0.58, 0.26, 0.32], [284.0, 0.66, 0.30, 0.36],
	]
	var planting_transforms: Array[Transform3D] = []
	for planting_index in bed_planting.size():
		var plant: Array = bed_planting[planting_index]
		var plant_angle := deg_to_rad(float(plant[0]))
		var plant_radius := float(plant[1])
		var plant_width := float(plant[2])
		var plant_height := float(plant[3])
		planting_transforms.append(
			Transform3D(
				Basis.from_euler(
					Vector3(
						deg_to_rad(float(planting_index % 3) * 5.0 - 5.0),
						deg_to_rad(float(planting_index) * 37.0),
						deg_to_rad(float(planting_index % 4) * 4.0 - 6.0)
					)
				).scaled(Vector3(plant_width / 0.5, plant_height / 0.5, plant_width * 0.88 / 0.5)),
				Vector3(
					14.4 + sin(plant_angle) * plant_radius,
					0.40 + plant_height * 0.5 - 0.04,
					20.2 + cos(plant_angle) * plant_radius
				)
			)
		)
	_multimesh_boxes(column, "BedPlanting", Vector3(0.5, 0.5, 0.5), _materials["greenery_deep"], planting_transforms)
	for stalk_index in 4:
		var stalk_angle := deg_to_rad(float(stalk_index) * 90.0 + 18.0)
		_beam_between(
			column,
			"BedStalk",
			Vector3(14.4 + sin(stalk_angle) * 1.30, 0.34, 20.2 + cos(stalk_angle) * 1.30),
			Vector3(14.4 + sin(stalk_angle) * 1.44, 1.62, 20.2 + cos(stalk_angle) * 1.44),
			0.035,
			_materials["greenery"],
			false
		)


## Five hydroponic grow racks around the column, leaving the entry clear.
##
## Three practicals cover the five racks. The entrance-side position is
## intentionally empty: the old 270-degree rack stood in the doorway's walking
## line, so it is omitted rather than merely having its collision disabled.
func _build_garden_racks(branch: Node3D) -> void:
	var racks := Node3D.new()
	racks.name = "GardenGrowRacks"
	branch.add_child(racks)

	# 45 canopies and 10 grow strips are the single largest block of repeated
	# visual-only stock in the module, so they are batched rather than authored one
	# node at a time. Transforms are composed with each rack's own transform because
	# the batch lives on the ring parent, not inside a rack.
	var canopy_light_transforms: Array[Transform3D] = []
	var canopy_deep_transforms: Array[Transform3D] = []
	var grow_strip_transforms: Array[Transform3D] = []
	_garden_rack_crown_transforms.clear()
	for rack_index in 6:
		# Index four is GrowRack05 at x = 11.35, z = 20.2: directly beyond
		# the branch-link opening at x = 10.31, z = 20.2.
		if rack_index == 4:
			continue
		var rack_angle := float(rack_index) * 60.0 + 30.0
		var rack_radians := deg_to_rad(rack_angle)
		var rack := Node3D.new()
		rack.name = "GrowRack%02d" % (rack_index + 1)
		rack.position = Vector3(14.4 + sin(rack_radians) * 3.05, 0.0, 20.2 + cos(rack_radians) * 3.05)
		# The rack's narrow local X is its face normal and its label sits at -X.
		# `angle - 90` puts +X radially outward and the labelled -X face inward.
		rack.rotation_degrees.y = rack_angle - 90.0
		rack.set_meta("station_grow_rack", true)
		racks.add_child(rack)

		for upright_z in [-0.86, 0.86]:
			_box(rack, "RackUpright", Vector3(0, 1.18, float(upright_z)), Vector3(0.11, 2.36, 0.11), _materials["structural"])
		_box(rack, "RackFoot", Vector3(0, 0.035, 0), Vector3(0.36, 0.07, 1.94), _materials["graphite"], false)
		# The crown is immutable visual trim. Keep the collidable uprights and trays
		# on each rack, but compose this childless stock into the ring-parent batch.
		_garden_rack_crown_transforms.append(
			rack.transform * Transform3D(Basis.IDENTITY, Vector3(0, 2.30, 0))
		)
		for tier_index in 3:
			var tray_y := 0.62 + float(tier_index) * 0.74
			_box(rack, "RackTray", Vector3(0, tray_y, 0), Vector3(0.62, 0.05, 1.82), _materials["steel_bright"])
			_box(rack, "RackTraySoil", Vector3(0, tray_y + 0.055, 0), Vector3(0.54, 0.06, 1.70), _materials["graphite"], false)
			for canopy_index in 3:
				var canopy_transform := rack.transform * Transform3D(
					Basis.from_euler(
						Vector3(0, deg_to_rad(float(tier_index * 3 + canopy_index) * 29.0), deg_to_rad(float(canopy_index) * 6.0 - 6.0))
					),
					Vector3(0, tray_y + 0.085 + 0.09, -0.56 + float(canopy_index) * 0.56)
				)
				if (tier_index + canopy_index) % 2 == 0:
					canopy_light_transforms.append(canopy_transform)
				else:
					canopy_deep_transforms.append(canopy_transform)
			if tier_index == 0:
				continue
			# Strip on the underside of the tray above the tier below it.
			grow_strip_transforms.append(rack.transform * Transform3D(Basis.IDENTITY, Vector3(0, tray_y - 0.0425, 0)))
		# x -0.075 -> -0.058. Found by looking at a render of the working end of the
		# bay: at -0.075 the label's inboard face was 0.005 m clear of the 0.055 m
		# upright it is screwed to, and a lit cyan card hanging 5 mm off a black post
		# reads at eye height as exactly what the standing complaint is about.
		_box(rack, "RackLabel", Vector3(-0.058, 1.72, 0.78), Vector3(0.03, 0.13, 0.36), _materials["teal"], false)
		_beam_between(rack, "RackFeedLine", Vector3(0.24, 2.28, 0.0), Vector3(0.24, 0.62, 0.0), 0.028, _materials["copper"], false)

	_multimesh_boxes(racks, "RackCanopies", Vector3(0.50, 0.22, 0.50), _materials["greenery"], canopy_light_transforms)
	_multimesh_boxes(racks, "RackCanopiesDeep", Vector3(0.50, 0.22, 0.50), _materials["greenery_deep"], canopy_deep_transforms)
	_multimesh_boxes(racks, "RackGrowStrips", Vector3(0.44, 0.035, 1.70), _materials["grow_light"], grow_strip_transforms)
	_garden_rack_crown_batch = _multimesh_visual_stock(
		racks,
		"RackCrowns",
		_rounded_box_mesh(Vector3(0.13, 0.12, 1.86)),
		_materials["structural"],
		_garden_rack_crown_transforms,
		&"RackCrown"
	)
	for lamp_index in 3:
		var lamp_radians := deg_to_rad(float(lamp_index) * 120.0 + 60.0)
		_fixture_practical(
			racks,
			"GrowLampSpill",
			Vector3(14.4 + sin(lamp_radians) * 2.55, 1.72, 20.2 + cos(lamp_radians) * 2.55),
			Color("ff86c4"),
			0.44,
			4.0
		)


## The working half of the bay: a potting bench and a nutrient tank cluster.
func _build_garden_service(branch: Node3D) -> void:
	var service := Node3D.new()
	service.name = "GardenService"
	branch.add_child(service)

	# Potting bench against the aft wall, whose inner face is z = 14.60.
	var bench_z := 14.94
	_box(service, "PottingCarcass", Vector3(12.30, 0.43, bench_z), Vector3(2.60, 0.86, 0.64), _materials["shell_mid"])
	_box(service, "PottingWorktop", Vector3(12.30, 0.89, bench_z), Vector3(2.66, 0.06, 0.70), _materials["steel_bright"])
	_box(service, "PottingSplash", Vector3(12.30, 1.06, 14.63), Vector3(2.66, 0.32, 0.06), _materials["steel_bright"], false)
	_potting_pull_transforms.clear()
	for door_index in 3:
		var door_x := 11.44 + float(door_index) * 0.86
		_box(service, "PottingDoor", Vector3(door_x, 0.47, bench_z + 0.33), Vector3(0.80, 0.70, 0.045), _materials["shell_light"], false)
		_potting_pull_transforms.append(
			Transform3D(Basis.IDENTITY, Vector3(door_x, 0.72, bench_z + 0.356))
		)
	_potting_pull_batch = _multimesh_visual_stock(
		service,
		"PottingPulls",
		_rounded_box_mesh(Vector3(0.30, 0.045, 0.045)),
		_materials["brass"],
		_potting_pull_transforms,
		&"PottingPull"
	)
	for tray_index in 3:
		_box(service, "PottingTray", Vector3(11.42 + float(tray_index) * 0.72, 0.9425, bench_z + 0.02), Vector3(0.58, 0.045, 0.44), _materials["plastic_pale"], false)
		_box(service, "PottingSeedling", Vector3(11.42 + float(tray_index) * 0.72, 1.02, bench_z + 0.02), Vector3(0.48, 0.11, 0.36), _materials["greenery"], false)
	_box(service, "PottingSoilSack", Vector3(13.44, 1.06, bench_z - 0.04), Vector3(0.46, 0.28, 0.40), _materials["leather"], false, Vector3(0, 11, 0))
	# z 14.66 -> 14.62: at 14.66 the rail's 0.024 m radius left it 0.036 m clear of
	# the 14.60 m wall face and the whole tool rack hung on nothing.
	_beam_between(service, "PottingToolRail", Vector3(11.20, 1.44, 14.62), Vector3(13.40, 1.44, 14.62), 0.024, _materials["brass"], false)
	var tool_transforms: Array[Transform3D] = []
	for tool_index in 4:
		var tool_x := 11.40 + float(tool_index) * 0.52
		_beam_between(service, "PottingToolHook", Vector3(tool_x, 1.44, 14.62), Vector3(tool_x, 1.34, 14.74), 0.014, _materials["brass"], false)
		tool_transforms.append(Transform3D(Basis.IDENTITY, Vector3(tool_x, 1.16, 14.74)))
	_multimesh_boxes(service, "PottingTools", Vector3(0.09, 0.40, 0.05), _materials["structural"], tool_transforms)
	_box(service, "PottingTaskHousing", Vector3(12.30, 1.62, 14.68), Vector3(2.10, 0.10, 0.16), _materials["graphite"], false)
	_box(service, "PottingTaskLens", Vector3(12.30, 1.565, 14.72), Vector3(1.80, 0.03, 0.10), _materials["warm_light"], false)
	_fixture_practical(service, "PottingTaskLight", Vector3(12.30, 1.46, 14.98), Color("ffd9a4"), 0.40, 3.2)
	_box(service, "PottingBin", Vector3(14.10, 0.34, 14.96), Vector3(0.46, 0.68, 0.46), _materials["graphite"])
	_box(service, "PottingBinLid", Vector3(14.10, 0.70, 14.96), Vector3(0.48, 0.04, 0.48), _materials["structural"], false)

	# Nutrient tanks against the forward wall, whose inner face is z = 25.80.
	_nutrient_tank_band_mesh = TorusMesh.new()
	_nutrient_tank_band_mesh.inner_radius = NUTRIENT_TANK_BAND_INNER_RADIUS
	_nutrient_tank_band_mesh.outer_radius = NUTRIENT_TANK_BAND_OUTER_RADIUS
	_nutrient_tank_band_mesh.rings = NUTRIENT_TANK_BAND_RINGS
	_nutrient_tank_band_mesh.ring_segments = NUTRIENT_TANK_BAND_RING_SEGMENTS
	# MultiMesh resources are outside the global MeshInstance3D torus sweep.
	# Apply the same budget eagerly so the batch exactly matches the three retired
	# live bands while retaining their 48x16 authored tessellation metadata.
	TorusGeometryBudget.apply(_nutrient_tank_band_mesh, 1.0, NUTRIENT_TANK_BAND_NEAREST_VIEW_METRES)
	_nutrient_tank_band_transforms.clear()
	for tank_index in 3:
		var tank_x := 12.30 + float(tank_index) * 1.00
		_cylinder(service, "NutrientTank", Vector3(tank_x, 0.82, 25.34), 0.40, 1.64, _materials["steel_bright"], true)
		_cylinder(service, "NutrientTankCap", Vector3(tank_x, 1.70, 25.34), 0.30, 0.14, _materials["graphite"], false)
		_nutrient_tank_band_transforms.append(
			Transform3D(Basis.IDENTITY, Vector3(tank_x, 1.16, 25.34))
		)
		_box(service, "NutrientTankGauge", Vector3(tank_x - 0.02, 1.06, 24.99), Vector3(0.16, 0.42, 0.05), _materials["teal"], false)
		_beam_between(service, "NutrientRiser", Vector3(tank_x, 1.62, 25.34), Vector3(tank_x, 2.52, 25.34), 0.05, _materials["copper"], false)
	_nutrient_tank_band_batch = _multimesh_visual_stock(
		service,
		"NutrientTankBands",
		_nutrient_tank_band_mesh,
		_materials["copper"],
		_nutrient_tank_band_transforms,
		&"NutrientTankBand"
	)
	_beam_between(service, "NutrientManifold", Vector3(12.10, 2.52, 25.34), Vector3(14.50, 2.52, 25.34), 0.07, _materials["copper"], false)
	# Runs into the column sleeve at 20.55 rather than stopping at 21.20, where its
	# inboard end was a copper pipe finishing in mid-air over the planting bed.
	_beam_between(service, "NutrientMain", Vector3(14.40, 2.52, 25.34), Vector3(14.40, 2.52, 20.55), 0.07, _materials["copper"], false)
	_nutrient_valve_mesh = TorusMesh.new()
	_nutrient_valve_mesh.inner_radius = NUTRIENT_VALVE_INNER_RADIUS
	_nutrient_valve_mesh.outer_radius = NUTRIENT_VALVE_OUTER_RADIUS
	_nutrient_valve_mesh.rings = NUTRIENT_VALVE_RINGS
	_nutrient_valve_mesh.ring_segments = NUTRIENT_VALVE_RING_SEGMENTS
	TorusGeometryBudget.apply(_nutrient_valve_mesh, 1.0, NUTRIENT_VALVE_NEAREST_VIEW_METRES)
	_nutrient_valve_transforms.clear()
	for valve_x in [12.30, 13.30, 14.30]:
		_nutrient_valve_transforms.append(
			Transform3D(
				Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)),
				Vector3(float(valve_x), 2.30, 25.34)
			)
		)
	_nutrient_valve_batch = _multimesh_visual_stock(
		service,
		"NutrientValves",
		_nutrient_valve_mesh,
		_materials["red"],
		_nutrient_valve_transforms,
		&"NutrientValve"
	)
	_box(service, "NutrientPanel", Vector3(15.60, 1.70, 25.76), Vector3(0.90, 1.10, 0.10), _materials["graphite"], false)
	for readout_index in 3:
		_box(
			service,
			"NutrientReadout",
			Vector3(15.60, 1.34 + float(readout_index) * 0.34, 25.70),
			Vector3(0.66, 0.20, 0.035),
			_materials["screen"] if readout_index == 1 else _materials["teal_dim"],
			false
		)
	# Two watering cans and a stack of spare trays, left where they were used.
	_cylinder(service, "GardenCan", Vector3(16.40, 0.18, 15.10), 0.17, 0.36, _materials["plastic_pale"], false)
	_beam_between(service, "GardenCanSpout", Vector3(16.40, 0.30, 15.10), Vector3(16.70, 0.16, 15.28), 0.035, _materials["plastic_pale"], false)
	var spare_transforms: Array[Transform3D] = []
	for spare_index in 4:
		spare_transforms.append(Transform3D(Basis.IDENTITY, Vector3(16.90, 0.03 + float(spare_index) * 0.055, 24.90)))
	_multimesh_boxes(service, "GardenSpareTrays", Vector3(0.58, 0.055, 0.44), _materials["plastic_pale"], spare_transforms)


## Everything in the habitat that belongs to a person rather than to the station.
##
## This module was the thinnest part of a station that has a crew workpost with a
## nodding weld jig, a dispatch board with one lit tile per registered berth, and
## dock arms whose assigned-versus-deferred state is carried by where the boom is
## stowed. Rendered at eye height, the habitat had six bunk alcoves that were a
## plinth, a slab and a black panel; a 13.8 x 9.45 m common room furnished with
## eight identical chairs in a row, one table, and nothing else on 130 m^2 of
## deck; and a corridor whose whole content was floor markings. It read as a
## fit-out that had been delivered but not moved into.
##
## Three groups, one per room, built after the shell so they can measure it:
## the alcove mouths and their berth dressing, the common room's galley, mess and
## berth roster, and the vestibule's notice wall. Split into their own builders
## rather than grown into the shell functions so the structure of the module and
## the life in it stay separately readable and separately deletable.
func _build_habitat_life(structure: Node3D) -> void:
	var corridor := structure.get_node_or_null("PressurizedHabitatCorridor") as Node3D
	var common := structure.get_node_or_null("ObservationCommon") as Node3D
	if corridor == null or common == null:
		return
	_build_bunk_berth_group(corridor)
	_build_entry_vestibule_life(corridor)
	_build_common_galley(common)
	_build_common_mess(common)
	_build_common_berth_roster(common)
	_build_common_soft_goods(common)


func _build_bunk_berth_group(corridor: Node3D) -> void:
	_berth_boot_transforms.clear()
	for index in _bunk_nodes.size():
		_build_bunk_berth_life(_bunk_nodes[index], index)
	_berth_boot_batch = _multimesh_visual_stock(
		corridor,
		"BerthBoots",
		_rounded_box_mesh(Vector3(0.14, 0.155, 0.32)),
		_materials["leather"],
		_berth_boot_transforms,
		&"BerthBoot"
	)


## One bunk alcove, dressed as somebody's berth.
##
## Two problems, and the first one is architectural. An alcove opens onto the
## lane across its whole 4.16 m width, so from the corridor a bunk was a hole in
## a wall with furniture at the back of it, and the corridor was a row of holes.
## Real quarters have a doorway. The jambs below bring the visual aperture to
## 2.0 m, which is what gives the mouth a head, two cheeks, somewhere to hang a
## curtain, somewhere to bolt a grab handle, and somewhere to put the berth's
## name — none of which had any surface to attach to before.
##
## Seating. The jambs stand on the deck at y = 0 and are sized in z from
## `BUNK_MOUTH_AFT_FACE` / `BUNK_MOUTH_FORWARD_FACE` so each buries 0.04 m into
## the alcove partition beside it. The head spans between the two jambs and sits
## inside them. The curtain rail's ends bury 0.03 m into the jambs, the curtain
## hangs from the rail, the shelf reaches the outer wall's 5.96 m inner face, its
## brackets bury into both the wall and the shelf, the coverall's rail is carried
## on two wall brackets and the coverall's shoulders reach the rail. The blanket's
## underside is the mattress top at 0.81 exactly; boots and kit bag stand on the
## deck.
##
## The jambs are at local x = -side * 1.60 with a 0.30 m section, so their
## innermost face is 2.65 m off the module centreline and the published 4.6 m
## corridor clear width is untouched. Nothing in here enters the lane.
func _build_bunk_berth_life(bunk: Node3D, index: int) -> void:
	var side := 1.0 if index >= 3 else -1.0
	# Inboard, i.e. toward the lane. The alcoves face each other across it, so
	# every offset below is signed off this rather than off `side`.
	var inboard := -side
	var outer_x := side * 1.02
	var wall_x := side * 1.71
	var row := index % 3
	var aft_face := float(BUNK_MOUTH_AFT_FACE[row])
	var forward_face := float(BUNK_MOUTH_FORWARD_FACE[row])
	var occupied := bool(BUNK_BERTH_OCCUPANCY[index])

	var berth := Node3D.new()
	berth.name = "BerthLife"
	berth.set_meta("station_bunk_dressing", true)
	berth.set_meta("berth_occupied", occupied)
	berth.set_meta("evidence_status", EVIDENCE_STATUS)
	bunk.add_child(berth)

	# --- mouth surround -------------------------------------------------------
	var jamb_x := inboard * 1.60
	var aft_jamb_end := aft_face - 0.04
	var forward_jamb_end := forward_face + 0.04
	_box(
		berth,
		"MouthJambAft",
		Vector3(jamb_x, 2.25, (aft_jamb_end - 1.0) * 0.5),
		Vector3(0.30, 4.5, absf(-1.0 - aft_jamb_end)),
		_materials["shell_mid"]
	)
	_box(
		berth,
		"MouthJambForward",
		Vector3(jamb_x, 2.25, (forward_jamb_end + 1.0) * 0.5),
		Vector3(0.30, 4.5, absf(forward_jamb_end - 1.0)),
		_materials["shell_mid"]
	)
	# The head is a lintel: it runs the whole mouth and laps over both jambs, so
	# authored at the jambs' own x it put `shell_light` and `shell_mid` on one
	# plane over the lap and the two finishes fought there from the lane. It now
	# stands `BUNK_MOUTH_HEAD_STANDOFF` proud on the lane side -- a real reveal --
	# which also carries its outboard face inside the jamb, where it cannot fight.
	_box(
		berth,
		"MouthHead",
		Vector3(
			jamb_x + inboard * BUNK_MOUTH_HEAD_STANDOFF,
			2.62,
			(aft_face + forward_face) * 0.5
		),
		Vector3(0.30, 0.64, forward_face - aft_face + 0.08),
		_materials["shell_light"],
		false
	)
	_box(berth, "MouthHeadLip", Vector3(inboard * 1.76, 2.30, (aft_face + forward_face) * 0.5), Vector3(0.05, 0.09, forward_face - aft_face), _materials["brass"], false)

	# --- curtain --------------------------------------------------------------
	var curtain_x := inboard * 1.50
	_beam_between(berth, "CurtainRail", Vector3(curtain_x, 2.22, -1.03), Vector3(curtain_x, 2.22, 1.03), 0.035, _materials["brass"], false)
	# `linen`, and 0.62 m rather than the 1.00 m this was first built at. Rendered
	# from the lane, a 1.00 m `fabric` panel was the largest single surface in the
	# alcove and the darkest thing in the corridor: it filled most of the aperture
	# the jambs had just been added to create, and it turned six berths back into
	# six dark rectangles. Warm off-white at 0.62 m does the opposite of both — it
	# is the brightest thing at eye height in a blue-grey corridor, and the berth
	# behind it stays visible, which is the point of dressing it.
	if occupied:
		_box(berth, "BerthCurtain", Vector3(curtain_x, 1.21, 0.69), Vector3(0.07, 2.02, 0.62), _materials["linen"], false)
		_cylinder(berth, "CurtainLeadEdge", Vector3(curtain_x, 1.21, 0.40), 0.05, 2.02, _materials["linen"], false)
	else:
		_box(berth, "BerthCurtain", Vector3(curtain_x, 1.21, 0.86), Vector3(0.22, 2.02, 0.30), _materials["linen"], false)

	# --- mouth furniture ------------------------------------------------------
	var face_x := inboard * 1.75
	_beam_between(berth, "MouthGrabHandle", Vector3(inboard * 1.80, 0.80, 1.35), Vector3(inboard * 1.80, 1.70, 1.35), 0.028, _materials["brass"], false)
	for stud_y in [0.86, 1.64]:
		_beam_between(berth, "GrabHandleStud", Vector3(face_x, float(stud_y), 1.35), Vector3(inboard * 1.80, float(stud_y), 1.35), 0.022, _materials["brass"], false)
	_box(berth, "BerthPlateBacking", Vector3(inboard * 1.768, 1.98, 1.35), Vector3(0.045, 0.30, 0.50), _materials["graphite"], false)
	_box(
		berth,
		"BerthPlateTile",
		Vector3(inboard * 1.788, 2.06, 1.35),
		Vector3(0.02, 0.11, 0.42),
		_materials["teal"] if occupied else _materials["teal_dim"],
		false
	)
	if occupied:
		_box(berth, "BerthNameCard", Vector3(inboard * 1.792, 1.90, 1.35), Vector3(0.014, 0.13, 0.40), _materials["linen"], false)

	# --- shelf over the bunk --------------------------------------------------
	# 0.60 m deep rather than the 0.72 the alcove would take, so the shelf stays
	# under the 0.65 m minor-axis threshold the walkable-surface discovery sweep
	# uses to find broad flat upward faces. A 1.3 m high shelf inside a bunk is
	# not a floor and should not be presented to that sweep as a candidate.
	_box(berth, "BerthShelf", Vector3(side * 1.41, 1.30, 0.10), Vector3(0.60, 0.055, 1.55), _materials["shell_light"], false)
	for bracket_z in [-0.55, 0.55]:
		_beam_between(berth, "BerthShelfBracket", Vector3(side * 1.68, 1.04, float(bracket_z)), Vector3(side * 1.16, 1.27, float(bracket_z)), 0.025, _materials["structural"], false)
	if occupied:
		_cylinder(berth, "BerthMug", Vector3(side * 1.35, 1.380, 0.55), 0.045, 0.105, _materials["plastic_pale"], false)
		_box(berth, "BerthReader", Vector3(side * 1.32, 1.339, 0.10), Vector3(0.30, 0.022, 0.21), _materials["graphite"], false)
		_box(berth, "BerthReaderScreen", Vector3(side * 1.32, 1.3512, 0.10), Vector3(0.25, 0.006, 0.17), _materials["teal_dim"], false)
		_box(berth, "BerthPhoto", Vector3(side * 1.52, 1.406, -0.36), Vector3(0.016, 0.157, 0.118), _materials["linen"], false, Vector3(0, 0, 0))
		_box(berth, "BerthPhotoFrame", Vector3(side * 1.535, 1.406, -0.36), Vector3(0.014, 0.175, 0.136), _materials["brass"], false)
	else:
		_box(berth, "BerthEmptyTray", Vector3(side * 1.38, 1.3555, 0.10), Vector3(0.44, 0.056, 0.30), _materials["plastic_pale"], false)

	# --- stowage net ----------------------------------------------------------
	for net_rail_y in [1.60, 2.06]:
		_beam_between(berth, "BerthNetRail", Vector3(side * 1.64, float(net_rail_y), -0.60), Vector3(side * 1.64, float(net_rail_y), 0.60), 0.022, _materials["structural"], false)
	# The panel is what reaches the 1.71 wall face, and the two rails sit inside
	# its span. At the 0.11 m width this was first given, the rails cleared the
	# wall by 0.028 m and the whole assembly hung on nothing.
	_box(berth, "BerthStowageNet", Vector3(side * 1.635, 1.83, 0.0), Vector3(0.15, 0.44, 1.18), _materials["netting"], false)
	# Cross straps, so the panel reads as webbing rather than as a filled board.
	for strap_z in [-0.42, 0.0, 0.42]:
		_beam_between(berth, "BerthNetStrap", Vector3(side * 1.555, 1.60, float(strap_z)), Vector3(side * 1.555, 2.06, float(strap_z)), 0.018, _materials["structural"], false)
	if occupied:
		_box(berth, "BerthNetBundle", Vector3(side * 1.62, 1.80, 0.30), Vector3(0.13, 0.28, 0.34), _materials["linen"], false)
		_box(berth, "BerthNetBundleB", Vector3(side * 1.63, 1.74, -0.24), Vector3(0.11, 0.22, 0.30), _materials["coverall"], false)

	# --- bedding --------------------------------------------------------------
	if occupied:
		# Underside 0.810, which is the `Mattress` top exactly (0.72 + 0.18/2).
		_box(berth, "BerthBlanket", Vector3(outer_x - side * 0.04, 0.880, -0.62), Vector3(1.36, 0.14, 1.15), _materials["blanket"], false)
		_box(berth, "BerthBlanketFold", Vector3(outer_x - side * 0.04, 0.955, -0.06), Vector3(1.32, 0.11, 0.30), _materials["blanket"], false)
	else:
		_box(berth, "BerthFoldedLinen", Vector3(outer_x, 0.875, 0.10), Vector3(0.78, 0.13, 0.52), _materials["linen"], false)
		_box(berth, "BerthFoldedLinenB", Vector3(outer_x, 0.985, 0.10), Vector3(0.70, 0.09, 0.46), _materials["linen"], false)

	# --- coverall hook --------------------------------------------------------
	var hook_rail_z := -1.20
	for bracket_z in [-1.50, -0.90]:
		_beam_between(berth, "CoverallBracket", Vector3(wall_x, 2.10, float(bracket_z)), Vector3(side * 1.62, 2.10, float(bracket_z)), 0.024, _materials["structural"], false)
	_beam_between(berth, "CoverallRail", Vector3(side * 1.62, 2.10, -1.55), Vector3(side * 1.62, 2.10, -0.85), 0.026, _materials["brass"], false)
	if occupied:
		_beam_between(berth, "CoverallHanger", Vector3(side * 1.62, 2.09, hook_rail_z - 0.22), Vector3(side * 1.62, 2.09, hook_rail_z + 0.22), 0.018, _materials["brass"], false)
		# Shoulders at 2.095 against a rail whose underside is 2.074, so the
		# garment hangs off the rail instead of hovering under it.
		_box(berth, "BerthCoverall", Vector3(side * 1.55, 1.57, hook_rail_z), Vector3(0.20, 1.05, 0.46), _materials["coverall"], false)
	else:
		for hook_z in [-1.42, -0.98]:
			_beam_between(berth, "BareHook", Vector3(side * 1.62, 2.10, float(hook_z)), Vector3(side * 1.62, 1.92, float(hook_z)), 0.016, _materials["brass"], false)

	# --- personal locker state ------------------------------------------------
	# A roller shutter rather than a swinging door. A hinged 0.70 m leaf on the
	# lane-facing face of this locker sweeps to x = 1.96 local at 30 degrees,
	# which is 2.29 m off the centreline — right on the published lane edge — so
	# the open state would have been built out of a fault. A shutter stows
	# upward into the head of the locker and takes no floor at all.
	var locker_x := inboard * 1.25
	if occupied:
		_box(berth, "LockerShutter", Vector3(inboard * 1.635, 1.02, -1.25), Vector3(0.05, 1.86, 0.66), _materials["shell_light"], false)
		_box(berth, "LockerShutterPull", Vector3(inboard * 1.668, 1.10, -1.05), Vector3(0.05, 0.09, 0.22), _materials["brass"], false)
		_box(berth, "LockerNameCard", Vector3(inboard * 1.655, 1.72, -1.25), Vector3(0.014, 0.11, 0.34), _materials["linen"], false)
	else:
		_box(berth, "LockerShutter", Vector3(inboard * 1.635, 1.86, -1.25), Vector3(0.05, 0.20, 0.66), _materials["shell_light"], false)
		_box(berth, "LockerVoid", Vector3(inboard * 1.585, 0.96, -1.25), Vector3(0.04, 1.66, 0.60), _materials["graphite"], false)
		for shelf_y in [0.72, 1.35]:
			_box(berth, "LockerShelf", Vector3(locker_x, float(shelf_y), -1.25), Vector3(0.60, 0.035, 0.60), _materials["shell_light"], false)

	# --- deck ------------------------------------------------------------------
	if occupied:
		for boot_z in [-0.16, 0.16]:
			_berth_boot_transforms.append(
				bunk.transform * Transform3D(
					Basis.from_euler(Vector3(0, deg_to_rad(inboard * 7.0), 0)),
					Vector3(inboard * 0.42, 0.0775, float(boot_z))
				)
			)
		_box(berth, "BerthKitBag", Vector3(inboard * 0.62, 0.23, -1.05), Vector3(0.44, 0.46, 0.88), _materials["leather"])
		_beam_between(berth, "BerthKitStrap", Vector3(inboard * 0.62, 0.47, -1.42), Vector3(inboard * 0.62, 0.47, -0.68), 0.026, _materials["coverall"], false)
	else:
		for crate_index in 2:
			_box(
				berth,
				"BerthStowedCrate",
				Vector3(inboard * 0.52, 0.135 + float(crate_index) * 0.27, -1.10),
				Vector3(0.46, 0.27, 0.62),
				_materials["shell_mid"],
				false
			)


## The vestibule inside the pressure door, treated as the place people arrive.
##
## Kept small on purpose, and the reason is worth recording because it looks like
## an omission: this corridor has almost no wall. The six alcoves occupy the
## entire length of both sides between z = 2.35 and z = 17.95, so the only
## surfaces a player in the lane can see are the deck, the ceiling, the alcove
## mouths and the 0.24 m partition end faces — and the mouths are where this
## pass put its work. The 1.6 m vestibule between the door and the first
## partition is the one stretch of real corridor wall in the module, and the
## entry facade at z = 0.96 is what the notice wall bolts to.
func _build_entry_vestibule_life(corridor: Node3D) -> void:
	var vestibule := Node3D.new()
	vestibule.name = "EntryVestibuleLife"
	vestibule.set_meta("station_room_dressing", true)
	vestibule.set_meta("evidence_status", EVIDENCE_STATUS)
	corridor.add_child(vestibule)

	# Bolted to the inner face of `EntryFacadeLeft`, which ends at z = 0.96; the
	# board's back face is 0.955 so it shares volume with the facade plate.
	_box(vestibule, "NoticeBoardFrame", Vector3(-2.46, 1.86, 1.015), Vector3(0.62, 1.24, 0.11), _materials["brass"], false)
	_box(vestibule, "NoticeBoardFace", Vector3(-2.46, 1.86, 1.055), Vector3(0.55, 1.14, 0.05), _materials["graphite"], false)
	var notice_layout := [
		[0.16, 2.24, 0.20, 0.26],
		[-0.14, 2.20, 0.24, 0.30],
		[0.13, 1.84, 0.26, 0.22],
		[-0.16, 1.78, 0.22, 0.28],
		[0.02, 1.42, 0.30, 0.20],
	]
	var notice_transforms: Array[Transform3D] = []
	for card_index in notice_layout.size():
		var card: Array = notice_layout[card_index]
		notice_transforms.append(
			Transform3D(
				Basis.from_euler(Vector3(0, 0, deg_to_rad(float(card_index - 2) * 2.5)))
					.scaled(Vector3(float(card[2]) / 0.26, float(card[3]) / 0.26, 1.0)),
				Vector3(-2.46 + float(card[0]), float(card[1]), 1.083)
			)
		)
	_multimesh_boxes(vestibule, "NoticeCards", Vector3(0.26, 0.26, 0.014), _materials["linen"], notice_transforms)
	_fixture_practical(vestibule, "NoticeBoardLamp", Vector3(-2.46, 2.62, 1.30), Color("f3c076"), 0.30, 2.6)
	# Housing z 1.10 -> 1.00 with a 0.24 m section, so its back face is 0.88 and it
	# shares volume with the entry facade it is bolted to. At 1.10 it cleared the
	# facade by 0.03 m and sat 0.075 m above the board, carried by neither.
	_box(vestibule, "NoticeBoardLampHousing", Vector3(-2.46, 2.60, 1.00), Vector3(0.44, 0.09, 0.24), _materials["graphite"], false)
	_box(vestibule, "NoticeBoardLampLens", Vector3(-2.46, 2.545, 1.10), Vector3(0.34, 0.03, 0.15), _materials["warm_light"], false)

	# The arrival shelf on the opposite facade: caps, gloves and a clipped manifest
	# where a crew coming off shift would drop them.
	_box(vestibule, "ArrivalShelf", Vector3(2.46, 1.06, 1.16), Vector3(0.60, 0.055, 0.40), _materials["shell_light"], false)
	for bracket_x in [2.26, 2.66]:
		_beam_between(vestibule, "ArrivalShelfBracket", Vector3(float(bracket_x), 0.82, 0.99), Vector3(float(bracket_x), 1.04, 1.30), 0.022, _materials["structural"], false)
	_box(vestibule, "ArrivalCap", Vector3(2.36, 1.135, 1.16), Vector3(0.22, 0.10, 0.26), _materials["coverall"], false)
	_box(vestibule, "ArrivalGloves", Vector3(2.60, 1.122, 1.16), Vector3(0.19, 0.075, 0.24), _materials["leather"], false)
	# z 1.00 -> 0.98: at 1.00 the rail's 0.024 m radius stopped 0.016 m short of the
	# facade face at 0.96 and the coat rail floated off the wall.
	_beam_between(vestibule, "ArrivalHookRail", Vector3(2.16, 1.72, 0.98), Vector3(2.76, 1.72, 0.98), 0.024, _materials["brass"], false)
	for hook_x in [2.28, 2.64]:
		_beam_between(vestibule, "ArrivalHook", Vector3(float(hook_x), 1.72, 0.98), Vector3(float(hook_x), 1.56, 1.06), 0.016, _materials["brass"], false)
	_box(vestibule, "ArrivalJacket", Vector3(2.28, 1.22, 1.10), Vector3(0.19, 0.72, 0.42), _materials["coverall"], false)


## The common room's galley, along the port wall of its forward half.
##
## The room had 130 m^2 of deck and one round table on it, and the rendered
## framings put an entirely empty 4 m wall and an entirely empty quadrant in the
## middle of the frame. A galley is the right thing there because it is what a
## crew room is actually organised around, and because the port wall's window
## sill is 0.96 m high — a worktop at 0.92 backs straight onto it, so the run
## needs no wall of its own and the crew working at it are silhouetted against
## the glazing.
##
## Seating: the carcass stands on the deck at y = 0 and butts the 18.11 m rear
## face of `CommonFrontLeft`; the worktop's underside is the carcass top at 0.86;
## everything on the run has its underside at the worktop's 0.92; the hanging rail
## is carried on two posts standing on that worktop and the pans reach up to it.
## The carcass back is at x = -7.28 against the sill's -7.29 inner face.
func _build_common_galley(common: Node3D) -> void:
	var galley := Node3D.new()
	galley.name = "CommonGalley"
	galley.set_meta("station_room_dressing", true)
	galley.set_meta("evidence_status", EVIDENCE_STATUS)
	common.add_child(galley)

	var run_center_z := 20.255
	var run_length := 4.29
	_box(galley, "GalleyCarcass", Vector3(-6.94, 0.43, run_center_z), Vector3(0.68, 0.86, run_length), _materials["shell_mid"])
	_box(galley, "GalleyToeRecess", Vector3(-6.66, 0.06, run_center_z), Vector3(0.12, 0.12, run_length), _materials["graphite"], false)
	_box(galley, "GalleyWorktop", Vector3(-6.92, 0.89, run_center_z), Vector3(0.74, 0.06, run_length + 0.04), _materials["steel_bright"])
	_box(galley, "GalleySplashback", Vector3(-7.255, 1.09, run_center_z), Vector3(0.06, 0.34, run_length + 0.04), _materials["steel_bright"], false)
	_galley_door_pull_transforms.clear()
	for door_index in 4:
		var door_z := 18.62 + float(door_index) * 1.06
		_box(galley, "GalleyDoor%02d" % (door_index + 1), Vector3(-6.582, 0.47, door_z), Vector3(0.045, 0.70, 0.96), _materials["shell_light"], false)
		_galley_door_pull_transforms.append(
			Transform3D(Basis.IDENTITY, Vector3(-6.556, 0.72, door_z))
		)
	_galley_door_pull_batch = _multimesh_visual_stock(
		galley,
		"GalleyDoorPulls",
		_rounded_box_mesh(Vector3(0.045, 0.045, 0.34)),
		_materials["brass"],
		_galley_door_pull_transforms,
		&"GalleyDoorPull"
	)

	# Sink, drawn as an inset rim on the worktop rather than a hole through it, so
	# the collidable top stays one unbroken box.
	_box(galley, "GalleySinkRim", Vector3(-6.94, 0.945, 19.30), Vector3(0.56, 0.05, 0.64), _materials["steel_bright"], false)
	_box(galley, "GalleySinkWell", Vector3(-6.94, 0.938, 19.30), Vector3(0.47, 0.036, 0.55), _materials["graphite"], false)
	_beam_between(galley, "GalleyTapRiser", Vector3(-7.20, 0.92, 19.30), Vector3(-7.20, 1.32, 19.30), 0.028, _materials["steel_bright"], false)
	_beam_between(galley, "GalleyTapSpout", Vector3(-7.20, 1.30, 19.30), Vector3(-6.99, 1.23, 19.30), 0.024, _materials["steel_bright"], false)
	_beam_between(galley, "GalleyTapLever", Vector3(-7.22, 1.34, 19.30), Vector3(-7.22, 1.34, 19.13), 0.02, _materials["brass"], false)

	# Hot water urn.
	_cylinder(galley, "GalleyUrnBody", Vector3(-6.90, 1.21, 20.94), 0.17, 0.58, _materials["steel_bright"], false)
	_cylinder(galley, "GalleyUrnCap", Vector3(-6.90, 1.525, 20.94), 0.13, 0.07, _materials["graphite"], false)
	_beam_between(galley, "GalleyUrnTap", Vector3(-6.74, 1.06, 20.94), Vector3(-6.62, 1.02, 20.94), 0.022, _materials["brass"], false)
	_box(galley, "GalleyUrnStatus", Vector3(-6.74, 1.32, 20.94), Vector3(0.03, 0.07, 0.16), _materials["amber"], false)

	# Beverage dispenser.
	_box(galley, "GalleyDispenser", Vector3(-6.96, 1.23, 21.74), Vector3(0.46, 0.62, 0.54), _materials["graphite"], false)
	for tap_z in [21.60, 21.88]:
		_beam_between(galley, "GalleyDispenserTap", Vector3(-6.74, 1.10, float(tap_z)), Vector3(-6.66, 1.02, float(tap_z)), 0.02, _materials["brass"], false)
		_box(galley, "GalleyDispenserLens", Vector3(-6.735, 1.40, float(tap_z)), Vector3(0.03, 0.10, 0.16), _materials["teal"], false)

	# Mugs, trays and stores.
	_galley_mug_transforms.clear()
	for stack_index in 2:
		var stack_z := 21.16 + float(stack_index) * 0.19
		for mug_index in 3:
			_galley_mug_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(-6.76, 0.972 + float(mug_index) * 0.104, stack_z)
			))
	_galley_mug_batch = _multimesh_visual_stock(
		galley,
		"GalleyMugs",
		StationSurfaceKit.chamfered_cylinder_mesh_cached(
			0.05, 0.05, 0.104,
			StationSurfaceKit.radial_segments_for(0.05),
			_chamfered_cylinder_cache
		),
		_materials["plastic_pale"],
		_galley_mug_transforms,
		&"GalleyMug"
	)
	_box(galley, "GalleyTray", Vector3(-6.86, 0.9425, 18.55), Vector3(0.44, 0.045, 0.62), _materials["plastic_pale"], false)
	_box(galley, "GalleyBoard", Vector3(-6.88, 0.9425, 22.05), Vector3(0.40, 0.045, 0.56), _materials["blanket"], false)
	for carton_index in 3:
		_box(
			galley,
			"GalleyRationCarton%02d" % (carton_index + 1),
			Vector3(-6.94 + float(carton_index % 2) * 0.16, 1.02, 18.34 + float(carton_index) * 0.31),
			Vector3(0.26, 0.20, 0.28),
			_materials["copper"] if carton_index == 1 else _materials["plastic_pale"],
			false
		)

	# Hanging rail on two posts standing on the worktop.
	for post_z in [18.92, 21.92]:
		_cylinder(galley, "GalleyRailPost", Vector3(-7.20, 1.23, float(post_z)), 0.026, 0.62, _materials["structural"], false)
	_beam_between(galley, "GalleyHangRail", Vector3(-7.20, 1.53, 18.92), Vector3(-7.20, 1.53, 21.92), 0.022, _materials["brass"], false)
	for pan_index in 3:
		var pan_z := 19.45 + float(pan_index) * 0.62
		_beam_between(galley, "GalleyPanHook", Vector3(-7.20, 1.53, pan_z), Vector3(-7.13, 1.44, pan_z), 0.014, _materials["brass"], false)
		# y 1.30 -> 1.34: the smallest pan is 0.115 m in radius, so at 1.30 its rim
		# topped out 0.011 m below the hook it was supposed to be hanging from.
		_cylinder(galley, "GalleyPan", Vector3(-7.13, 1.34, pan_z), 0.115 + float(pan_index) * 0.018, 0.13, _materials["steel_bright"], false, Vector3(90, 0, 0))

	# Task light. The worktop is the one working surface in the habitat and it sits
	# 3.7 m below the ceiling row, so it gets its own fixture rather than being lit
	# from across the room; the housing hangs off the rail posts, not off nothing.
	_box(galley, "GalleyTaskHousing", Vector3(-7.19, 1.58, 20.42), Vector3(0.13, 0.10, 2.95), _materials["graphite"], false)
	_box(galley, "GalleyTaskLens", Vector3(-7.15, 1.545, 20.42), Vector3(0.09, 0.03, 2.60), _materials["warm_light"], false)
	_fixture_practical(galley, "GalleyTaskLight", Vector3(-6.92, 1.46, 20.42), Color("ffd9a4"), 0.40, 3.4)

	_box(galley, "GalleyBin", Vector3(-6.26, 0.34, 22.86), Vector3(0.44, 0.68, 0.44), _materials["graphite"])
	_box(galley, "GalleyBinLid", Vector3(-6.26, 0.70, 22.86), Vector3(0.46, 0.04, 0.46), _materials["structural"], false)
	_beam_between(galley, "GalleyBinPedal", Vector3(-6.46, 0.09, 22.86), Vector3(-6.06, 0.09, 22.86), 0.022, _materials["brass"], false)


## The mess table, in the starboard half of the room's forward quadrant.
##
## Placed at z = 23.3 rather than further forward because the starboard wall from
## z = 18.33 to 21.67 is the garden branch bay, and nothing in this pass gets to
## crowd its usable internal route. Everything here stands on the deck:
## two trestles at y = 0 carrying a top whose underside is their 0.72 head, two
## benches on their own four legs, and the objects left on the table with their
## undersides on its 0.79 surface.
func _build_common_mess(common: Node3D) -> void:
	var mess := Node3D.new()
	mess.name = "CommonMess"
	mess.set_meta("station_room_dressing", true)
	mess.set_meta("evidence_status", EVIDENCE_STATUS)
	common.add_child(mess)

	var table_x := 5.55
	var table_z := 23.30
	_mess_trestle_foot_transforms.clear()
	for trestle_z in [22.45, 24.15]:
		_box(mess, "MessTrestle", Vector3(table_x, 0.36, float(trestle_z)), Vector3(0.74, 0.72, 0.13), _materials["structural"])
		_mess_trestle_foot_transforms.append(
			Transform3D(Basis.IDENTITY, Vector3(table_x, 0.035, float(trestle_z)))
		)
	_mess_trestle_foot_batch = _multimesh_visual_stock(
		mess,
		"MessTrestleFeet",
		_rounded_box_mesh(Vector3(0.92, 0.07, 0.20)),
		_materials["graphite"],
		_mess_trestle_foot_transforms,
		&"MessTrestleFoot"
	)
	_beam_between(mess, "MessTrestleTie", Vector3(table_x, 0.58, 22.45), Vector3(table_x, 0.58, 24.15), 0.042, _materials["structural"], false)
	_box(mess, "MessTableTop", Vector3(table_x, 0.755, table_z), Vector3(1.12, 0.07, 2.32), _materials["shell_light"])
	_box(mess, "MessTableEdge", Vector3(table_x, 0.755, table_z), Vector3(1.18, 0.045, 2.38), _materials["copper"], false)

	_mess_bench_leg_transforms.clear()
	for bench_side in [-1.0, 1.0]:
		var bench_x := table_x + float(bench_side) * 0.83
		_box(mess, "MessBench", Vector3(bench_x, 0.435, table_z), Vector3(0.44, 0.09, 2.12), _materials["shell_light"])
		for leg_z in [22.52, 24.08]:
			_mess_bench_leg_transforms.append(
				Transform3D(Basis.IDENTITY, Vector3(bench_x, 0.195, float(leg_z)))
			)
	_mess_bench_leg_batch = _multimesh_visual_stock(
		mess,
		"MessBenchLegs",
		_rounded_box_mesh(Vector3(0.38, 0.39, 0.10)),
		_materials["structural"],
		_mess_bench_leg_transforms,
		&"MessBenchLeg"
	)

	# Left on the table.
	_box(mess, "MessTray", Vector3(table_x - 0.10, 0.812, 22.76), Vector3(0.46, 0.045, 0.62), _materials["plastic_pale"], false)
	_cylinder(mess, "MessBowl", Vector3(table_x - 0.18, 0.879, 22.76), 0.13, 0.09, _materials["plastic_pale"], false)
	_mess_mug_transforms.clear()
	for mug_offset in [Vector2(-0.19, 0.26), Vector2(0.08, 0.44), Vector2(0.24, 0.12)]:
		_mess_mug_transforms.append(Transform3D(
			Basis.IDENTITY,
			Vector3(table_x + mug_offset.x, 0.8425, table_z + mug_offset.y)
		))
	_mess_mug_batch = _multimesh_visual_stock(
		mess,
		"MessMugs",
		StationSurfaceKit.chamfered_cylinder_mesh_cached(
			0.048, 0.048, 0.105,
			StationSurfaceKit.radial_segments_for(0.048),
			_chamfered_cylinder_cache
		),
		_materials["plastic_pale"],
		_mess_mug_transforms,
		&"MessMug"
	)
	_cylinder(mess, "MessThermos", Vector3(table_x + 0.30, 0.930, 22.92), 0.062, 0.28, _materials["steel_bright"], false)
	_box(mess, "MessCloth", Vector3(table_x - 0.25, 0.8075, 24.05), Vector3(0.30, 0.035, 0.24), _materials["linen"], false)
	_box(mess, "MessCardDeck", Vector3(table_x + 0.17, 0.800, 24.12), Vector3(0.10, 0.025, 0.14), _materials["linen"], false, Vector3(0, 14, 0))

	# Left around it.
	_box(mess, "MessJacket", Vector3(table_x - 0.83, 0.60, 22.52), Vector3(0.26, 0.44, 0.36), _materials["coverall"], false)
	for boot_z in [23.02, 23.36]:
		_box(mess, "MessBoot", Vector3(table_x + 0.83, 0.0775, float(boot_z)), Vector3(0.14, 0.155, 0.32), _materials["leather"], false, Vector3(0, -9, 0))

	# A pendant over the table, hung on a real drop from the 4.62 m ceiling
	# underside. The room's ceiling rows are at z = 20.5 and 24.3 and both are on
	# the centreline, so this corner was lit only by their tails.
	# Drop ends at 2.40, inside the shade, not at 2.58 where it stopped 0.01 m above
	# it. Top end is the 4.62 m ceiling underside.
	_beam_between(mess, "MessPendantDrop", Vector3(table_x, 4.62, table_z), Vector3(table_x, 2.40, table_z), 0.026, _materials["structural"], false)
	_cylinder(mess, "MessPendantShade", Vector3(table_x, 2.44, table_z), 0.34, 0.26, _materials["copper"], false)
	_box(mess, "MessPendantLens", Vector3(table_x, 2.32, table_z), Vector3(0.44, 0.03, 0.44), _materials["warm_light"], false)
	_fixture_practical(mess, "MessPendantLight", Vector3(table_x, 2.20, table_z), Color("ffd2a0"), 0.42, 3.8)


## The berth roster board, on the rear face of `CommonFrontRight`.
##
## The same idea as the registry's dispatch board — one tile per registered
## thing, driven off the same list the real thing is built from — applied to the
## only registry this module has, which is who is in which bunk. The tile count
## is `BUNK_ALCOVE_COUNT` and the state is `BUNK_BERTH_OCCUPANCY`, so a board that
## disagrees with the corridor is a code change rather than silent drift.
##
## State is hardware first: a taken berth's tile stands proud of the board with a
## name card slotted into it and a coverall on the peg below; a free berth's tile
## is recessed into the board with the slot empty and the peg bare. The lit/unlit
## lens is the confirmation, not the message.
func _build_common_berth_roster(common: Node3D) -> void:
	var roster := Node3D.new()
	roster.name = "CrewBerthRoster"
	roster.set_meta("station_room_dressing", true)
	roster.set_meta("evidence_status", EVIDENCE_STATUS)
	common.add_child(roster)

	var board_x := 5.10
	_box(roster, "RosterBoardFrame", Vector3(board_x, 1.98, 18.145), Vector3(2.78, 1.46, 0.08), _materials["brass"], false)
	_box(roster, "RosterBoardFace", Vector3(board_x, 1.98, 18.190), Vector3(2.62, 1.32, 0.05), _materials["graphite"], false)
	for tile_index in BUNK_ALCOVE_COUNT:
		var occupied := bool(BUNK_BERTH_OCCUPANCY[tile_index])
		var tile_x := board_x + (float(tile_index) - 2.5) * 0.42
		_box(
			roster,
			"RosterTile%02d" % (tile_index + 1),
			Vector3(tile_x, 2.20, 18.222 if occupied else 18.186),
			Vector3(0.34, 0.24, 0.040 if occupied else 0.030),
			_materials["teal"] if occupied else _materials["graphite"],
			false
		)
		if occupied:
			_box(roster, "RosterNameCard%02d" % (tile_index + 1), Vector3(tile_x, 1.90, 18.226), Vector3(0.30, 0.20, 0.016), _materials["linen"], false)
		else:
			_box(roster, "RosterEmptySlot%02d" % (tile_index + 1), Vector3(tile_x, 1.90, 18.186), Vector3(0.30, 0.20, 0.028), _materials["graphite"], false)
	_beam_between(roster, "RosterPegRail", Vector3(board_x - 1.24, 1.50, 18.20), Vector3(board_x + 1.24, 1.50, 18.20), 0.024, _materials["brass"], false)
	for peg_index in BUNK_ALCOVE_COUNT:
		var peg_x := board_x + (float(peg_index) - 2.5) * 0.42
		_beam_between(roster, "RosterPeg", Vector3(peg_x, 1.50, 18.20), Vector3(peg_x, 1.44, 18.34), 0.016, _materials["brass"], false)
	_box(roster, "RosterHungCoverall", Vector3(board_x - 1.05, 1.02, 18.34), Vector3(0.44, 0.86, 0.18), _materials["coverall"], false)
	_box(roster, "RosterHungCap", Vector3(board_x + 0.21, 1.40, 18.34), Vector3(0.24, 0.11, 0.26), _materials["coverall"], false)
	# Reader stands in the room at z > 18.2 looking back toward -z, so the glyph
	# face has to point +z: yaw 0, the same correction made to the room legend.
	_text_sign(roster, "BERTH ROSTER", Vector3(board_x, 2.56, 18.212), Vector3.ZERO, 0.15, _materials["amber"])
	_fixture_practical(roster, "RosterBoardLamp", Vector3(board_x, 2.74, 18.66), Color("f3c076"), 0.30, 2.8)
	# Housing z 18.42 -> 18.22, so it overlaps the 18.11 m partition face it is
	# bolted to. At 18.42 it shared volume with nothing at all: 0.24 m clear of the
	# wall and 0.04 m above the top of the board.
	_box(roster, "RosterLampHousing", Vector3(board_x, 2.80, 18.22), Vector3(1.30, 0.10, 0.26), _materials["graphite"], false)
	_box(roster, "RosterLampLens", Vector3(board_x, 2.74, 18.26), Vector3(1.05, 0.03, 0.17), _materials["warm_light"], false)
	# The board is a stack of 5 cm plates standing off the partition at slightly
	# different depths, 1.3 m up a wall the common-room floor runs right past.
	# Merged they become one 30 cm-thick, 1.32 m-tall board face that reaches into
	# the standing capsule of the cells in front of it, which
	# `tools/station_walkability_sweep.gd` correctly reports as a piece the player
	# strolls through — a defect the merge would invent, not one the module built.
	# Marking the family keeps the world's anonymous-dressing pass
	# (`StationDressingBatch`) out of it; the sweep is unchanged end to end.
	for piece in roster.get_children():
		piece.set_meta("crew_berth_roster_piece", true)


## The last of it: what the room's seating group and its glazing wall carry.
##
## The mat is the only large warm surface in the module and it exists because the
## deck is 13.8 x 9.45 m of the same plate as every other deck on the station,
## and because a seating group with nothing under it reads as chairs parked on a
## floor rather than as a place to sit. It lies on the collidable `CommonFloor`,
## so the walkable-surface sweep finds World collision 0.06 m under it.
##
## The window ledge items are on the 0.96 m top of `RearWindowSill`. That ledge
## is the one horizontal surface in the habitat with the view behind it, and it
## was bare.
func _build_common_soft_goods(common: Node3D) -> void:
	var goods := Node3D.new()
	goods.name = "CommonSoftGoods"
	goods.set_meta("station_room_dressing", true)
	goods.set_meta("evidence_status", EVIDENCE_STATUS)
	common.add_child(goods)

	_box(goods, "CommonFloorMat", Vector3(0.0, 0.058, 22.60), Vector3(4.60, 0.026, 4.20), _materials["blanket"], false)
	_box(goods, "CommonFloorMatBorder", Vector3(0.0, 0.054, 22.60), Vector3(4.90, 0.020, 4.50), _materials["copper"], false)

	# The table display was a lit white rectangle with nothing drawn on it. Three
	# panels and a border cost four meshes and stop it reading as a blown highlight
	# lying on a table.
	_box(goods, "TableDisplayBezel", Vector3(0.0, 1.352, 21.45), Vector3(1.36, 0.030, 0.72), _materials["structural"], false)
	for panel_index in 2:
		_box(
			goods,
			"TableDisplayPanel%02d" % (panel_index + 1),
			Vector3(-0.42 + float(panel_index) * 0.84, 1.3775, 21.45),
			Vector3(0.34, 0.007, 0.44),
			_materials["teal_dim"],
			false
		)
	_box(goods, "TableDisplayCursor", Vector3(0.0, 1.3775, 21.32), Vector3(0.52, 0.007, 0.06), _materials["teal"], false)
	_build_common_room_display(goods)

	# Window ledge. Underside 0.96, which is the sill top exactly.
	var frond_transforms: Array[Transform3D] = []
	for planter_x in [-6.20, 6.20]:
		_box(goods, "LedgePlanter", Vector3(float(planter_x), 1.07, 28.48), Vector3(0.46, 0.22, 0.38), _materials["copper"], false)
		_box(goods, "LedgePlanterSoil", Vector3(float(planter_x), 1.165, 28.48), Vector3(0.40, 0.04, 0.32), _materials["graphite"], false)
		for frond_index in 5:
			var frond_lean := (float(frond_index) - 2.0) * 11.0
			frond_transforms.append(
				Transform3D(
					Basis.from_euler(
						Vector3(deg_to_rad(frond_lean * 0.5), deg_to_rad(float(frond_index) * 31.0), deg_to_rad(frond_lean))
					),
					Vector3(
						float(planter_x) + (float(frond_index) - 2.0) * 0.075,
						1.30 + absf(float(frond_index) - 2.0) * -0.035,
						28.48 + (float(frond_index) - 2.0) * 0.045
					)
				)
			)
	_multimesh_boxes(goods, "LedgeFronds", Vector3(0.055, 0.34, 0.13), _materials["greenery"], frond_transforms)
	for mug_z in [28.44, 28.54]:
		_cylinder(goods, "LedgeMug", Vector3(-3.95 + (float(mug_z) - 28.44) * 3.0, 1.0125, float(mug_z)), 0.048, 0.105, _materials["plastic_pale"], false)
	_box(goods, "LedgeReader", Vector3(2.60, 0.9725, 28.48), Vector3(0.32, 0.025, 0.24), _materials["graphite"], false)
	_box(goods, "LedgeReaderScreen", Vector3(2.60, 0.987, 28.48), Vector3(0.27, 0.006, 0.19), _materials["teal_dim"], false)
	# Centre 1.015, not 1.028: laid on its side this cylinder is 0.11 m tall, so at
	# 1.028 its underside was 0.013 m above the 0.96 m sill top.
	_cylinder(goods, "LedgeScopeBody", Vector3(0.95, 1.015, 28.48), 0.055, 0.136, _materials["steel_bright"], false, Vector3(90, 0, 0))
	_cylinder(goods, "LedgeScopeEye", Vector3(0.95, 1.015, 28.56), 0.035, 0.06, _materials["graphite"], false, Vector3(90, 0, 0))

	# A blanket left over the end of the observation line, which is the cheapest
	# possible statement that people sit here.
	_box(goods, "ObservationThrow", Vector3(5.0, 1.14, 25.20), Vector3(0.86, 0.62, 0.30), _materials["blanket"], false, Vector3(-6, 0, 0))


func _build_arch_shadow_batches() -> void:
	if _arch_shadow_sources.size() != ARCH_SHADOW_BATCH_COUNT:
		return
	while _arch_shadow_next_index < ARCH_SHADOW_BATCH_COUNT:
		_build_next_arch_shadow_batch()


func _build_next_arch_shadow_batch() -> void:
	var sources: Array[MeshInstance3D] = _arch_shadow_sources[_arch_shadow_next_index]
	var proxies: Array[ArrayMesh] = _arch_shadow_proxies[_arch_shadow_next_index]
	_arch_shadow_next_index += 1
	if sources.size() != ARCH_SHADOW_SEGMENTS_PER_BATCH \
			or proxies.size() != ARCH_SHADOW_SEGMENTS_PER_BATCH:
		return
	var batch := STATIC_SHADOW_BATCH.build(
		sources[0].get_parent() as Node3D, sources, proxies
	)
	if batch != null:
		_arch_shadow_batches.append(batch)
		_batch_arch_colour_sources(sources)
		# Clear the module-owned roster before releasing any source. Deferred
		# deletion would retain invisible renderers through the parent's census.
		_arch_shadow_sources[_arch_shadow_next_index - 1] = []
		for source in sources:
			source.free()
		if _arch_shadow_next_index == ARCH_SHADOW_BATCH_COUNT:
			_arch_visual_groups.clear()


## One exact arc recipe keeps every source triangle and its shading attributes.
## Matching arcs share a renderer only inside their owning room, so private bunk
## visibility, room culling and the staged shadow-settle lifecycle remain local.
func _batch_arch_colour_sources(sources: Array[MeshInstance3D]) -> void:
	var arch := sources[0].get_parent() as Node3D
	var room := arch.get_parent() as Node3D
	var placement := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, sources[0].position.z))
	var recipe: Array = []
	for source in sources:
		recipe.append([source.mesh, placement.affine_inverse() * source.transform,
			source.material_override, source.lod_bias, source.layers])
	var group: Dictionary = {}
	for candidate: Dictionary in _arch_visual_groups.values():
		var visual: MultiMeshInstance3D = candidate.batch
		var diagnostic_same_room := visual.get_parent() == room
		var diagnostic_same_lod := visual.lod_bias == sources[0].lod_bias
		var diagnostic_same_layers := visual.layers == sources[0].layers
		var diagnostic_raw_recipe_match: bool = candidate.recipe == recipe
		var diagnostic_raw_material_match := visual.material_override == sources[0].material_override
		var diagnostic_visual_source := StationSurfaceKit.get_panel_source_material(visual.material_override)
		var diagnostic_input_source := StationSurfaceKit.get_panel_source_material(sources[0].material_override)
		var diagnostic_canonical_material_match := diagnostic_visual_source != null and diagnostic_visual_source == diagnostic_input_source
		var diagnostic_canonical_recipe_match: bool = candidate.recipe.size() == recipe.size()
		var diagnostic_recipe_material_pairs := []
		if diagnostic_canonical_recipe_match:
			for diagnostic_index in recipe.size():
				var diagnostic_left: Array = candidate.recipe[diagnostic_index]
				var diagnostic_right: Array = recipe[diagnostic_index]
				var diagnostic_left_material := diagnostic_left[2] as Material
				var diagnostic_right_material := diagnostic_right[2] as Material
				var diagnostic_left_source := StationSurfaceKit.get_panel_source_material(diagnostic_left_material)
				var diagnostic_right_source := StationSurfaceKit.get_panel_source_material(diagnostic_right_material)
				diagnostic_canonical_recipe_match = diagnostic_canonical_recipe_match \
					and diagnostic_left[0] == diagnostic_right[0] and diagnostic_left[1] == diagnostic_right[1] \
					and diagnostic_left[3] == diagnostic_right[3] and diagnostic_left[4] == diagnostic_right[4] \
					and diagnostic_left_source != null and diagnostic_left_source == diagnostic_right_source
				diagnostic_recipe_material_pairs.append({
					"cached_class": diagnostic_left_material.get_class() if diagnostic_left_material != null else "null",
					"cached_raw_id": diagnostic_left_material.get_instance_id() if diagnostic_left_material != null else 0,
					"cached_canonical_id": diagnostic_left_source.get_instance_id() if diagnostic_left_source != null else 0,
					"input_class": diagnostic_right_material.get_class() if diagnostic_right_material != null else "null",
					"input_raw_id": diagnostic_right_material.get_instance_id() if diagnostic_right_material != null else 0,
					"input_canonical_id": diagnostic_right_source.get_instance_id() if diagnostic_right_source != null else 0,
				})
		if diagnostic_same_room and diagnostic_same_lod and diagnostic_same_layers \
				and diagnostic_canonical_recipe_match and diagnostic_canonical_material_match \
				and not (diagnostic_raw_recipe_match and diagnostic_raw_material_match):
			print("STATION_HABITAT_ARCH_CANONICAL_ONLY_GROUP_MATCH: ", JSON.stringify({
				"batch_path": str(visual.get_path()),
				"room_matches": diagnostic_same_room, "lod_matches": diagnostic_same_lod, "layers_match": diagnostic_same_layers,
				"actual_recipe_matches": diagnostic_raw_recipe_match, "canonical_recipe_matches": diagnostic_canonical_recipe_match,
				"actual_material_matches": diagnostic_raw_material_match, "canonical_material_matches": diagnostic_canonical_material_match,
				"batch_material_class": visual.material_override.get_class(), "batch_material_raw_id": visual.material_override.get_instance_id(),
				"batch_material_canonical_id": diagnostic_visual_source.get_instance_id(),
				"input_material_class": sources[0].material_override.get_class(), "input_material_raw_id": sources[0].material_override.get_instance_id(),
				"input_material_canonical_id": diagnostic_input_source.get_instance_id(),
				"recipe_material_pairs": diagnostic_recipe_material_pairs,
			}))
		if visual.get_parent() == room and candidate.recipe == recipe \
				and visual.material_override == sources[0].material_override \
				and visual.lod_bias == sources[0].lod_bias and visual.layers == sources[0].layers:
			group = candidate
			break
	if group.is_empty():
		var empty_transforms: Array[Transform3D] = []
		var visual := _multimesh_visual_stock(
			room, "ArchColourArc%02d" % _arch_visual_batches.size(),
			_arch_colour_arc_mesh(recipe), sources[0].material_override,
			empty_transforms, &"TubeSegment"
		)
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual.lod_bias = sources[0].lod_bias
		visual.layers = sources[0].layers
		group = {"batch": visual, "recipe": recipe, "transforms": empty_transforms}
		_arch_visual_groups[_arch_visual_batches.size()] = group
		_arch_visual_batches.append(visual)
	var visual: MultiMeshInstance3D = group.batch
	var transforms: Array[Transform3D] = group.transforms
	var pieces: Array[Dictionary] = []
	for source_index in sources.size():
		var source := sources[source_index]
		pieces.append({
			"mesh": source.mesh, "transform": source.transform,
			"material_override": source.material_override,
			"batch": visual, "instance_index": transforms.size(),
			"arc_piece_transform": recipe[source_index][1],
		})
	transforms.append(arch.transform * placement)
	visual.multimesh.instance_count = transforms.size()
	visual.multimesh.buffer = _encode_multimesh_transforms(transforms)
	visual.multimesh.custom_aabb = _transformed_mesh_bounds(visual.multimesh.mesh.get_aabb(), transforms)
	visual.set_meta("authored_instance_transforms", transforms.duplicate())
	_arch_visual_pieces.append(pieces)


func _arch_colour_arc_mesh(recipe: Array) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var tangents := PackedFloat32Array()
	for piece: Array in recipe:
		var mesh: ArrayMesh = piece[0]
		var placement: Transform3D = piece[1]
		var arrays := mesh.surface_get_arrays(0)
		var source_vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var source_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var source_uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var source_tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		var normal_basis := placement.basis.inverse().transposed()
		for vertex_index in source_vertices.size():
			vertices.append(placement * source_vertices[vertex_index])
			normals.append((normal_basis * source_normals[vertex_index]).normalized())
		uvs.append_array(source_uvs)
		for tangent_index in source_vertices.size():
			var offset := tangent_index * 4
			var tangent := placement.basis * Vector3(
				source_tangents[offset], source_tangents[offset + 1], source_tangents[offset + 2]
			)
			tangents.append_array(PackedFloat32Array([
				tangent.x, tangent.y, tangent.z, source_tangents[offset + 3]
			]))
	var merged_arrays := []
	merged_arrays.resize(Mesh.ARRAY_MAX)
	merged_arrays[Mesh.ARRAY_VERTEX] = vertices
	merged_arrays[Mesh.ARRAY_NORMAL] = normals
	merged_arrays[Mesh.ARRAY_TEX_UV] = uvs
	merged_arrays[Mesh.ARRAY_TANGENT] = tangents
	var arc_mesh := ArrayMesh.new()
	arc_mesh.resource_name = "HabitatExactColourArc"
	arc_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, merged_arrays)
	return arc_mesh


func _style_access_landmarks() -> void:
	if _main_access != null:
		_apply_door_material(_main_access, _materials["teal"], _materials["teal"])
		_finalize_host_coloured_door(_main_access)
	if _deferred_branch_access != null:
		# Was red for a locked, deferred landmark. The branch is open, so it takes
		# the module's usable-route cyan like the main access does.
		_apply_door_material(_deferred_branch_access, _materials["teal"], _materials["teal"])
		_finalize_host_coloured_door(_deferred_branch_access)


func _finalize_host_coloured_door(door: StationDoor) -> void:
	# StationDoor normally defers this bind so its host can colour the authored
	# leaf first. Habitat has just completed that host-owned colour step, while
	# ShipyardWorld will validate this module synchronously in its parent `_ready`.
	# Finalizing now prevents that parent from seeing the temporary pre-bind
	# material roster and rejecting the entire station route graph. The door's
	# already-queued bind is idempotent over the same live leaf and remains safe.
	door.call(&"_bind_panel_surface_family")


func _apply_door_material(door: StationDoor, panel_material: Material, indicator_material: Material) -> void:
	var panel := door.get_node_or_null("SlidingPanel/PanelMesh") as MeshInstance3D
	if panel != null:
		panel.material_override = panel_material
	var left_indicator := door.get_node_or_null("SlidingPanel/LeftIndicator") as MeshInstance3D
	var right_indicator := door.get_node_or_null("SlidingPanel/RightIndicator") as MeshInstance3D
	if left_indicator != null:
		left_indicator.material_override = indicator_material
	if right_indicator != null:
		right_indicator.material_override = indicator_material


func _apply_metadata() -> void:
	set_meta("station_module", true)
	set_meta("module_id", MODULE_ID)
	set_meta("evidence_status", EVIDENCE_STATUS)
	set_meta("source_bounded", true)
	set_meta("authenticated_original_geometry", false)
	set_meta("fixed_era_provenance_verified", false)
	set_meta("content_note", CONTENT_NOTE)
	set_meta("integration_footprint_min", FOOTPRINT_MIN)
	set_meta("integration_footprint_max", FOOTPRINT_MAX)
	add_to_group("station_modules")


func _material(
		color: Color,
		metallic: float,
		roughness: float,
		emission_color: Color = Color.TRANSPARENT,
		emission_energy: float = 0.0
	) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	result.clearcoat_enabled = true
	result.clearcoat = 0.2
	result.clearcoat_roughness = 0.42
	if emission_energy > 0.0:
		result.emission_enabled = true
		result.emission = emission_color
		result.emission_energy_multiplier = emission_energy
	return result


func _transparent_material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var result := _material(color, metallic, roughness)
	result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	result.cull_mode = BaseMaterial3D.CULL_DISABLED
	result.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	result.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	return result


## A calm table placard gives the existing screen a readable common-room use.
## The original bezel, screen, strips and light retain their identities and poses;
## an opaque quad covers the generic strip artwork, leaving a narrow cyan rim.
## It reads from the entry side (-Z). This is static dressing, not an interaction.
func _build_common_room_display(goods: Node3D) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := Vector3.LEFT * COMMON_ROOM_DISPLAY_SIZE.x
	var down := Vector3.FORWARD * COMMON_ROOM_DISPLAY_SIZE.y
	var top_left := COMMON_ROOM_DISPLAY_CENTRE - across * 0.5 - down * 0.5
	var corners := [top_left, top_left + across, top_left + across + down, top_left + down]
	var uvs := [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]
	for index in [0, 1, 2, 0, 2, 3]:
		tool.set_normal(Vector3.UP)
		tool.set_uv(uvs[index])
		tool.add_vertex(corners[index])
	var material := StandardMaterial3D.new()
	material.resource_name = "HabitatCommonRoomDisplay"
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = COMMON_ROOM_DISPLAY_ATLAS
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var display := MeshInstance3D.new()
	display.name = "CommonRoomTableDisplay"
	display.mesh = tool.commit()
	display.material_override = material
	display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	display.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	display.set_meta("visual_detail_only", true)
	display.set_meta("evidence_status", &"modern_interpretation")
	display.set_meta("common_room_display_labels", COMMON_ROOM_DISPLAY_LABELS)
	goods.add_child(display)


func _box(
		parent: Node3D,
		node_name: String,
		box_position: Vector3,
		size: Vector3,
		material: Material,
		collidable: bool = true,
		box_rotation_degrees: Vector3 = Vector3.ZERO
	) -> Node3D:
	var container: Node3D
	if collidable:
		var body := StaticBody3D.new()
		body.collision_layer = WORLD_LAYER
		body.collision_mask = 0
		container = body
	else:
		container = MeshInstance3D.new()
	container.name = node_name
	container.position = box_position
	container.rotation_degrees = box_rotation_degrees
	parent.add_child(container)
	var mesh := _rounded_box_mesh(size)
	if collidable:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		mesh_instance.mesh = mesh
		mesh_instance.material_override = material
		container.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		container.add_child(collision)
	else:
		var mesh_instance := container as MeshInstance3D
		mesh_instance.mesh = mesh
		mesh_instance.material_override = material
	return container


## Box with softly chamfered edges, at this module's frozen bevel rule.
##
## The rule stays `clamp(shortest_side * 0.22, 0.003, 0.18)` and is *not* the
## kit's own `bevel_for_size`. Measured over every live chamfered box in this
## module, adopting the kit rule would move 13 of 45 distinct sizes by up
## to 0.0058 m, so the shared code is the builder, not the rule. The outer extent
## along each axis is preserved exactly, so `get_aabb()` still returns the
## requested size and no footprint, collider or published envelope moves.
func _rounded_box_mesh(size: Vector3) -> ArrayMesh:
	return StationSurfaceKit.rounded_box_mesh_with_bevel_cached(
		size,
		StationSurfaceKit.proportional_bevel_for_size(size, 0.18),
		_rounded_box_cache,
		StationSurfaceKit.BevelUV.UNIT_PER_QUAD
	)


## One draw call for repeated identical stock.
##
## Added under whole-scene budget pressure: the live scene census is at its mesh
## instance ceiling, and this module's living quarters and garden bay are full of
## items that are literally the same box drawn many times — 45 canopies on five
## grow racks, 10 grow strips, 11 planting clumps, 10 fronds, 16 cupola facets
## and caps, 5 notice cards, 4 hand tools, 4 spare trays. Batching those into
## `MultiMeshInstance3D` is pixel-identical and takes 106 mesh instances out.
##
## Two rules, both load-bearing:
##
## 1. **Never put collision inside the batch.** A solid repeated assembly keeps
##    its visual draw batched and owns one sibling StaticBody whose BoxShape3D
##    transforms and extents are derived from that live MultiMesh. The station
##    inverse sweep indexes both drawn node types, and the component regression
##    holds every sibling shape to its exact instance. The cupola caps are the
##    first such assembly; every other batch remains visual-only.
## 2. **Never batch anything in a seated roster.** The presentation witness
##    resolves node paths, and a batched piece has no node of its own to name. The
##    rack trays, jambs, worktops and benches the roster does name all stay as
##    individual bodies.
##
## Transforms are given in `parent` space, so callers that batch across child
## nodes must compose the child transform themselves.
func _multimesh_boxes(
		parent: Node3D,
		node_name: String,
		size: Vector3,
		material: Material,
		transforms: Array[Transform3D]
	) -> MultiMeshInstance3D:
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _rounded_box_mesh(size)
	multi.instance_count = transforms.size()
	for transform_index in transforms.size():
		multi.set_instance_transform(transform_index, transforms[transform_index])
	instance.multimesh = multi
	instance.material_override = material
	instance.set_meta("visual_detail_only", true)
	# RenderingServer owns the MultiMesh buffer. Under `--headless`, reading it
	# back yields identity transforms even though Forward+ renders the authored
	# transforms correctly. Keep the authored roster beside the batch so collision
	# and audits consume the same authority in both environments.
	instance.set_meta("authored_instance_transforms", transforms.duplicate())
	parent.add_child(instance)
	return instance


## Batches one repeated, childless, non-colliding mesh family. Unlike the older
## box helper above, this path bulk-authors the raw renderer buffer and its exact
## transformed bounds so the new component-local audit can catch payload or
## culling drift under both headless and Forward+.
func _multimesh_visual_stock(
		parent: Node3D,
		node_name: String,
		mesh: Mesh,
		material: Material,
		transforms: Array[Transform3D],
		authored_source_name: StringName
	) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	multi.visible_instance_count = -1
	multi.buffer = _encode_multimesh_transforms(transforms)
	multi.custom_aabb = _transformed_mesh_bounds(mesh.get_aabb(), transforms)
	var batch := MultiMeshInstance3D.new()
	batch.name = node_name
	batch.multimesh = multi
	batch.material_override = material
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	batch.layers = 1
	batch.set_meta("visual_detail_only", true)
	batch.set_meta("authored_source_name", authored_source_name)
	batch.set_meta("authored_instance_transforms", transforms.duplicate())
	parent.add_child(batch)
	return batch


func _encode_multimesh_transforms(transforms: Array[Transform3D]) -> PackedFloat32Array:
	var buffer := PackedFloat32Array()
	buffer.resize(transforms.size() * 12)
	for index in transforms.size():
		var value := transforms[index]
		var offset := index * 12
		buffer[offset + 0] = value.basis.x.x
		buffer[offset + 1] = value.basis.y.x
		buffer[offset + 2] = value.basis.z.x
		buffer[offset + 3] = value.origin.x
		buffer[offset + 4] = value.basis.x.y
		buffer[offset + 5] = value.basis.y.y
		buffer[offset + 6] = value.basis.z.y
		buffer[offset + 7] = value.origin.y
		buffer[offset + 8] = value.basis.x.z
		buffer[offset + 9] = value.basis.y.z
		buffer[offset + 10] = value.basis.z.z
		buffer[offset + 11] = value.origin.z
	return buffer


func _transformed_mesh_bounds(mesh_bounds: AABB, transforms: Array[Transform3D]) -> AABB:
	var result := AABB()
	var first := true
	for value in transforms:
		var transformed := (value * mesh_bounds).abs()
		if first:
			result = transformed
			first = false
		else:
			result = result.merge(transformed)
	return result


## One collision body for a solid box MultiMesh, derived from the live visual.
##
## Shapes are not built from a duplicate caller roster: their transforms come
## from the authored roster stored on the visual batch and their extent comes from
## its live mesh. MultiMesh transform buffers read back as identity under headless,
## so treating that renderer-owned buffer as build-time authority would stack every
## shape at the origin. One roster fills both the renderer and physics instead.
func _multimesh_box_collision(
		parent: Node3D,
		node_name: String,
		visual: MultiMeshInstance3D
	) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = WORLD_LAYER
	body.collision_mask = 0
	parent.add_child(body)
	body.set_meta("multimesh_visual_path", body.get_path_to(visual))
	var multi := visual.multimesh
	var authored_transforms := visual.get_meta("authored_instance_transforms", []) as Array
	var box_size := multi.mesh.get_aabb().size
	for instance_index in authored_transforms.size():
		var collision := CollisionShape3D.new()
		collision.name = "Collision%02d" % instance_index
		collision.transform = authored_transforms[instance_index] as Transform3D
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		body.add_child(collision)
	return body


func _cylinder(
		parent: Node3D,
		node_name: String,
		cylinder_position: Vector3,
		radius: float,
		height: float,
		material: Material,
		collidable: bool,
		rotation_degrees_value: Vector3 = Vector3.ZERO,
		nearest_view_metres: float = TorusGeometryBudget.NEAR_EYE_METRES
	) -> Node3D:
	var container: Node3D
	if collidable:
		var body := StaticBody3D.new()
		body.collision_layer = WORLD_LAYER
		body.collision_mask = 0
		container = body
	else:
		container = MeshInstance3D.new()
	container.name = node_name
	container.position = cylinder_position
	container.rotation_degrees = rotation_degrees_value
	parent.add_child(container)
	# Chamfered rims, radially tessellated by `StationSurfaceKit`'s screen-space
	# rule rather than the module's old flat 32. Outer radius and overall height
	# are unchanged, so no footprint moves, the silhouette vertices stay on the
	# same circle, and the collision cylinder below is built from the same
	# untouched arguments.
	var mesh := StationSurfaceKit.chamfered_cylinder_mesh_cached(
		radius,
		radius,
		height,
		StationSurfaceKit.radial_segments_for(radius, nearest_view_metres),
		_chamfered_cylinder_cache
	)
	if collidable:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		mesh_instance.mesh = mesh
		mesh_instance.material_override = material
		container.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		collision.shape = shape
		container.add_child(collision)
	else:
		var mesh_instance := container as MeshInstance3D
		mesh_instance.mesh = mesh
		mesh_instance.material_override = material
	return container


func _beam_between(
		parent: Node3D,
		node_name: String,
		from: Vector3,
		to: Vector3,
		radius: float,
		material: Material,
		collidable: bool,
		nearest_view_metres: float = TorusGeometryBudget.NEAR_EYE_METRES
	) -> Node3D:
	var direction := to - from
	var beam := _cylinder(
		parent, node_name, (from + to) * 0.5, radius, direction.length(), material,
		collidable, Vector3.ZERO, nearest_view_metres
	)
	beam.quaternion = Quaternion(Vector3.UP, direction.normalized())
	return beam


func _arch_across_x(
		parent: Node3D,
		node_name: String,
		z_position: float,
		x_minimum: float,
		x_maximum: float,
		spring_height: float,
		crown_height: float,
		radius: float,
		material: Material,
		nearest_view_metres: float = TorusGeometryBudget.NEAR_EYE_METRES
	) -> Node3D:
	var arch := Node3D.new()
	arch.name = node_name
	arch.set_meta("visual_detail_only", true)
	parent.add_child(arch)
	var half_width := (x_maximum - x_minimum) * 0.5
	var center_x := (x_minimum + x_maximum) * 0.5
	var segment_count := ARCH_SHADOW_SEGMENTS_PER_BATCH
	var shadow_sources: Array[MeshInstance3D] = []
	var shadow_proxies: Array[ArrayMesh] = []
	var previous := Vector3(x_minimum, spring_height, z_position)
	for segment_index in segment_count:
		var progress := float(segment_index + 1) / float(segment_count)
		var x_position := lerpf(x_minimum, x_maximum, progress)
		var normalized_x := (x_position - center_x) / half_width
		var curve_height := spring_height + (crown_height - spring_height) * sqrt(maxf(0.0, 1.0 - normalized_x * normalized_x))
		var current := Vector3(x_position, curve_height, z_position)
		shadow_sources.append(_beam_between(
			arch, "TubeSegment%02d" % segment_index, previous, current, radius, material,
			false, nearest_view_metres
		) as MeshInstance3D)
		shadow_proxies.append(StationSurfaceKit.shadow_proxy_cylinder_mesh_cached(
			radius, (current - previous).length(), _chamfered_cylinder_cache
		))
		previous = current
	# These four authored families are static pressure-shell or privacy ribs.
	# No glass, seats, fixtures, hidden anchors or pre-existing batch is included.
	if node_name == "PrivacyArch" or node_name.begins_with("ConnectorPressureRib") \
			or node_name.begins_with("HabitatPressureRib") \
			or node_name.begins_with("CommonPressureRib"):
		_arch_shadow_sources.append(shadow_sources)
		_arch_shadow_proxies.append(shadow_proxies)
	return arch


func _torus(
		parent: Node3D,
		node_name: String,
		torus_position: Vector3,
		inner_radius: float,
		outer_radius: float,
		material: Material,
		rotation_degrees_value: Vector3 = Vector3.ZERO,
		shared_mesh: TorusMesh = null,
		nearest_view_metres: float = TorusGeometryBudget.NEAR_EYE_METRES
	) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = torus_position
	instance.rotation_degrees = rotation_degrees_value
	var mesh := shared_mesh
	if mesh == null:
		mesh = TorusMesh.new()
		mesh.inner_radius = inner_radius
		mesh.outer_radius = outer_radius
		mesh.rings = 48
		mesh.ring_segments = 16
	# The authored recipe stays as built; the startup sweep solves it at the
	# declared range. A shared mesh is only ever declared closer, never further.
	if nearest_view_metres > TorusGeometryBudget.NEAR_EYE_METRES:
		TorusGeometryBudget.declare_nearest_view(mesh, nearest_view_metres)
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _add_rail(parent: Node3D, from: Vector3, to: Vector3, rail_name: String) -> void:
	for endpoint in [from, to]:
		_cylinder(parent, rail_name + "Post", endpoint + Vector3.UP * 0.68, 0.055, 1.36, _materials["shell_mid"], true)
	_beam_between(parent, rail_name, from + Vector3.UP * 1.34, to + Vector3.UP * 1.34, 0.07, _materials["brass"], true)


func _omni_light(
		parent: Node3D,
		node_name: String,
		light_position: Vector3,
		color: Color,
		energy: float,
		range_value: float
	) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = light_position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_value
	light.omni_attenuation = 1.45
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 12.0
	light.set_meta("localized_practical_light", true)
	parent.add_child(light)
	return light


## A luminaire's spill, as an actual light. See the long note on the identical
## helper in `aft_junction_stack.gd`: `emission` is a local surface term and glow
## is a screen-space convolution of the finished image, so no amount of emission
## makes a fixture light the plate it is bolted to. Only a Light3D does. These
## are small, shadowless and steeply attenuated, and each carries its own
## fixture's hue so the spill identifies the source. The fade distance is
## measured — at the 16 m/8 m it was first given, every one of these was off in
## every framing except the two room interiors and the pass measured as a net
## loss on structural sigma.
func _fixture_practical(
		parent: Node3D,
		node_name: String,
		light_position: Vector3,
		color: Color,
		energy: float,
		range_value: float
	) -> OmniLight3D:
	var light := _omni_light(parent, node_name, light_position, color, energy, range_value)
	light.omni_attenuation = 2.1
	light.distance_fade_begin = PRACTICAL_FADE_BEGIN
	light.distance_fade_length = PRACTICAL_FADE_LENGTH
	light.set_meta("fixture_practical", true)
	return light


## Presentation-only declaration for the bounded static warmth slice. These
## nodes have no animation or process path, so the same authored state is safe
## under the reduced-flash accessibility setting.
func _mark_authored_interior_warmth(node: Node, role: StringName) -> Node:
	node.set_meta("station_interior_warmth", role)
	node.set_meta("evidence_status", &"modern_interpretation")
	node.set_meta("reduced_flash_safe", true)
	node.set_meta("presentation_only", true)
	return node


func _text_sign(
		parent: Node3D,
		text_value: String,
		text_position: Vector3,
		text_rotation_degrees: Vector3,
		scale_value: float,
		material: Material
	) -> MeshInstance3D:
	var mesh := TextMesh.new()
	mesh.text = text_value
	mesh.font_size = 64
	mesh.pixel_size = 0.012
	mesh.depth = 0.02
	mesh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mesh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Finish the existing world sign budget before the renderer first consumes
	# the mesh, so it never tessellates the discarded extruded lettering.
	SignGeometryBudget.apply(mesh, float(mesh.font_size) * mesh.pixel_size)
	var instance := MeshInstance3D.new()
	instance.name = "Sign_%s" % text_value.replace(" ", "_").replace("/", "")
	instance.position = text_position
	instance.rotation_degrees = text_rotation_degrees
	instance.scale = Vector3.ONE * scale_value
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance
