class_name HalyardCrewTransport
extends HeroShip

## Halyard Crew Transport — an original modern craft.
##
## `modern_interpretation`, and specifically **not** a remake. The Halyard has no
## entry in the source ledger, is named after nothing in it, and is registered as
## `ShipDefinition.EvidenceStatus.NEW` with no evidence references. Every metre,
## colour, fitting and handling value below is this project's own design. Nothing
## here is a claim about the original game, and nothing here may be cited as one.
##
## **The role it fills.** The implemented fleet had three fighters and one
## freighter. It had nothing that carries people. The Halyard is a pressurised
## crew carrier: a long, narrow, faceted pressure hull with a two-station flight
## deck, six forward-facing crew seats, an aft systems bay with two bunks, and a
## port-side airstair. It is the second craft in the fleet whose pilot may leave
## the seat and walk the hull while it is under way (see
## [method get_in_flight_cabin_report]), and the first one built for that from
## the outset rather than around a cargo hold.
##
## **The lateral trade it makes.** The Halyard alone owns the fleet's highest
## sustained top speed (108 m/s). It pays for that everywhere else: it owns the
## fleet's *lowest* thrust acceleration, brake acceleration, throttle response,
## boost multiplier, turn rates and landing gate, and the fleet's *longest*
## engine spool and weapon cadence. Its boost is the weakest in the fleet, so
## every fighter still out-sprints it — it is fast only once it is already fast,
## and it commits to a vector long before it arrives on one. Its hull (190) sits
## second in the fleet, below the freighter and above every fighter. See
## `docs/design/FLEET_VISUAL_GRAMMAR.md` §8 and
## `tests/fleet_role_differentiation_test.gd` for the rule this satisfies, and
## `tests/halyard_crew_transport_test.gd` for the regression that holds it.
##
## **The silhouette.** A long pressure tube with a pressed crown — the only craft in
## the fleet whose dominant mass is a tube rather than a plate, wedge, delta or
## slab — carrying a proud open bow docking arch on two struts, a lit
## band of ten cabin windows down each flank, a dorsal service spine, and a
## transverse tail yoke with four engines in a single row. Span-to-length is
## 0.34, well clear of Torrent 0.80, Arrow 0.91, Jovian 0.71 and Zenith 1.38. It
## borrows neither Zenith's wide-delta/strake/pod language nor Torrent's aft
## rails and paired round housings; both are evidence-bounded reads and are not
## available to a modern design.

const ShipFitoutBatch := preload("res://scripts/rendering/ship_fitout_batch.gd")
const ShipCabinHatchType := preload("res://scripts/interaction/ship_cabin_hatch.gd")
const ShipBunkType := preload("res://scripts/interaction/ship_bunk.gd")

const ConstructionSurfaceData := preload("res://scripts/rendering/construction_surface_data.gd")
const SCHEMA_VERSION := 1
const EVIDENCE_STATUS: StringName = &"modern_interpretation"
const EVIDENCE_SCOPE: StringName = &"original_design"
const NAME_TO_MODEL_STATUS: StringName = &"not_applicable"
const COMBAT_SOURCE_ID := 1105
const INTERIOR_SCHEMA_VERSION := 1
const CrewSeatRoleAuthorityType := preload("res://scripts/ships/crew_seat_role_authority.gd")
const CrewRoleGameplayProfileType := preload("res://scripts/fleet/crew_role_gameplay_profile.gd")
const RepairAuthorityType := preload("res://scripts/combat/repair_authority.gd")
const HalyardCrewStatusDisplayType := preload("res://scripts/ships/halyard_crew_status_display.gd")
const ShipPerspectiveAudioBindingType := preload("res://scripts/audio/ship_perspective_audio_binding.gd")
const HalyardLoadmasterAudioBindingType := preload("res://scripts/audio/halyard_loadmaster_audio_binding.gd")
const HALYARD_CREW_WEAPON_ID: StringName = &"halyard_long_range_defensive_lance"
const HALYARD_CREW_FACTION_ID: StringName = &"shipyard_flight_test"
const PASSENGER_PING_COOLDOWN_SECONDS := 1.0
const MAX_PASSENGER_PING_MARKERS := 8
const MAX_GUNNER_TARGET_GENERATION := 1_000_000
const ENGINEER_SEAT_ID: StringName = &"crew_port_01"
const LOADMASTER_STATION_SEAT_ID: StringName = &"crew_port_00"
const LOADMASTER_MANIFEST_GENERATION_MAX := 1_000_000
## Normal aisle-to-seat reading distance for the first port-row role plaque.
## This is presentation scale only; it grants no interaction or route reach.
const LOADMASTER_WAYFINDING_READABILITY_DISTANCE_M := 4.5
const LOADMASTER_WAYFINDING_PANEL_SIZE := Vector3(1.06, 0.58, 0.04)
const LOADMASTER_WAYFINDING_ROLE_KEY_SIZE := Vector3(0.075, 0.58, 0.055)
const LOADMASTER_WAYFINDING_LOCAL_OFFSET := Vector3(-0.22, 2.13, 0.66)
const LOADMASTER_WAYFINDING_TEXT_OFFSET := Vector3(0.055, 0.0, 0.034)
const LOADMASTER_WAYFINDING_ROLE_KEY_OFFSET := Vector3(-0.492, 0.0, 0.012)
const ENGINEER_POWER_ROUTE_BONUS := 0.15
const ENGINEER_REPAIR_DURATION_SECONDS := 0.4
const ENGINEER_REPAIR_COOLDOWN_SECONDS := 0.75
const ENGINEER_REPAIR_RESOURCE_ID: StringName = &"halyard_repair_tool"
const ENGINEER_REPAIR_RESOURCE_CAPACITY := 6
const CREW_ROLE_GAMEPLAY_SNAPSHOT_SCHEMA_VERSION := 1
const HALYARD_CREW_ROLE_OCCUPANT_META: StringName = &"_halyard_crew_role_occupant"


class HalyardPilotCommandSource:
	extends ShipCommandSource

	var _held_controls: Dictionary = {}


	func set_held_controls(controls: Dictionary) -> void:
		_held_controls = controls.duplicate(true)


	func clear_held_controls() -> void:
		_held_controls.clear()


	func _sample_controls() -> Dictionary:
		return _held_controls.duplicate(true)

signal passenger_cabin_ping_emitted(
	marker_id: StringName,
	channel: StringName,
	world_position: Vector3,
	receipt: Dictionary
)
signal passenger_cabin_ping_cleared(
	marker_id: StringName,
	reason: StringName,
	occupant_peer_id: int,
	avatar_id: StringName
)
signal gunner_target_selected(
	target_id: StringName,
	target_generation: int,
	receipt: Dictionary
)
signal gunner_target_cleared(
	target_id: StringName,
	target_generation: int,
	reason: StringName
)
signal engineer_component_selected(
	component_id: StringName,
	component_generation: int,
	receipt: Dictionary
)
signal engineer_component_cleared(
	component_id: StringName,
	component_generation: int,
	reason: StringName
)
signal engineer_power_route_changed(
	component_id: StringName,
	route: StringName,
	bonus: float,
	receipt: Dictionary
)
signal engineer_repair_state_changed(snapshot: Dictionary)
signal loadmaster_manifest_intent_accepted(receipt: Dictionary)
signal loadmaster_manifest_cleared(generation: int, reason: StringName)

const DESIGN_NOTE := (
	"The Halyard is an original modern design created for this remake. It is not "
	+ "a reconstruction, candidate, or interpretation of any historical Keth ship; "
	+ "its name appears in no registered source and is deliberately not one of the "
	+ "reserved ledger names. Its silhouette, dimensions, colours, cabin, crew "
	+ "stations, systems, materials, handling and berth are all modern design and "
	+ "authenticate nothing."
)

## Ship-local envelope of the connected walkable interior. Drives the occupancy
## Area3D that registers a crew member with the moving-interior coordinator.
const INTERIOR_BOUNDS := AABB(Vector3(-2.60, 0.0, -13.40), Vector3(5.20, 3.60, 22.70))

## Ship-local envelope a crew member may occupy while the transport is under way.
##
## This is the anti-stranding box, not the room plan — real walls do the
## room-by-room work. It is the bounding box of the craft's three walkable deck
## collision footprints (`CockpitDeckCollision`, `CabinDeckCollision`,
## `AftBayDeckCollision`), grown upward to head height and outward to the hull
## walls, so nothing outside the pressure hull is inside it. `PlayerController`
## confines the occupant to this box, so the only way out of a flying Halyard is
## back into the pilot seat.
const CABIN_MOVEMENT_BOUNDS := AABB(Vector3(-2.62, 0.30, -13.40), Vector3(5.24, 3.30, 22.70))

## Standing pose the pilot arrives at when leaving the seat under way: on the
## cabin deck immediately aft of the flight-deck portal, facing aft down the
## aisle into the cabin they have just been given.
const CABIN_STAND_LOCAL_ORIGIN := Vector3(0.0, 0.52, -8.90)
const CABIN_STAND_LOCAL_YAW := PI

const PARKED_RENDER_BOUNDS := AABB(Vector3(-4.95, -1.13, -13.90), Vector3(9.90, 5.70, 28.50))
const FLIGHT_COLLISION_BOUNDS := AABB(Vector3(-4.85, -1.10, -13.85), Vector3(9.70, 5.65, 28.40))

# --------------------------------------------------------------- palette ----
#
# Muted olive pressure-hull paint with graphite machinery and plum seals.
# Role recognition comes from the long crew hull and lit window band. The
# former high-chroma CIE swatch freeze is intentionally retired by the modern
# art pass; painted metal must not look like fluorescent plastic in daylight.
const HULL_OLIVE := Color("59665b")
const HULL_SHADE := Color("35413a")
const HALYARD_ACCENT := Color("3e3035")
const HALYARD_STRUCTURE := Color("2f3a33")
const HALYARD_STRUCTURE_DARK := Color("17201c")
const DECK_PLATE := Color("3d443c")
const CABIN_TRIM := Color("4a5348")
const SEAT_CLOTH := Color("24312c")
const LOCKER_FACE := Color("46503f")
const CABIN_LIGHT := Color("a9bda4")
const WINDOW_INTERIOR := Color("33403a")
const BOARDING_ROUTE_AMBER := Color("d5a552")
# Shared fleet layer, unchanged and deliberately not differentiating: cyan
# engine emission, red to port, green to starboard.
# (`docs/design/FLEET_VISUAL_GRAMMAR.md` §2, layer 1.)
const ENGINE_CYAN := Color("68f0ef")
const HALYARD_NAV_RED := Color("ff5f58")
const HALYARD_NAV_GREEN := Color("74ec97")
const ENGINE_DAMAGE_VANE_AMBER := Color("e89a3c")
const ENGINE_DAMAGE_VANE_RED := Color("c94b38")

# ------------------------------------------------------------- surfacing ----
#
# Hull and walked structure retain the registered object-local normal texture,
# with restrained relief over continuous paint. The old high-contrast tile
# albedo and roughness maps made the small pressure hull read as a station wall.
# Cabin liners and moulded seat backs use a separate matte composite finish.
const HULL_PANEL_UV_SCALE := 0.26
const STRUCTURE_PANEL_UV_SCALE := 0.30
const WALKED_PANEL_UV_SCALE := 0.22
const HULL_NORMAL_SCALE := 0.18
const STRUCTURE_NORMAL_SCALE := 0.12
const HULL_CLEARCOAT := 0.04

# ---------------------------------------------------------------- layout ----
#
# One place to read the craft's dimensions. Ship-local, -Z forward, y = 0 is the
# ship root plane; the walkable deck surface is at y = 0.50 and the parked
# landing contact plane is at y = -1.30.
const DECK_SURFACE_Y := 0.50
## Parked contact plane. Set from the dock rather than from taste: Fleet Dock
## 02's slab surface is 1.08 m below the berth origin the world publishes, so
## this is the craft-local y at which its four feet actually meet the deck.
const LANDING_CONTACT_Y := -1.08
const HULL_HALF_WIDTH := 2.62
const TUBE_FORWARD_Z := -10.60
const TUBE_AFT_Z := 8.20
## Soft-goods lattice per berth-fabric kind.
##
## The bunk cloth is not a circle and the sagitta rule does not describe it, so
## these were solved directly: for each kind the authored 32 x 24 surface was
## evaluated on a 64 x 48 reference lattice and compared against the bilinear
## reconstruction of every coarser candidate, and the coarsest grid whose worst
## departure stayed inside this project's angular tolerance at walk-up range
## (1.26 mm) was taken.
##
## Four of the five kinds keep the authored grid, and that is the honest result:
## the pillow wrinkle, the curtain's five fold periods and the blanket and fold
## ripples all carry real high-frequency shape that 32 columns barely resolves,
## and every coarser candidate aliases them by more than a centimetre. Only the
## tie comes down, because it is a 5 cm strap cut from an 8% slice of the
## curtain's v range, over which the surface is all but linear: three rows
## reproduce the authored twenty-four to 0.75 mm.
const BERTH_FABRIC_AUTHORED_GRID := Vector2i(32, 24)
const BERTH_FABRIC_GRIDS: Dictionary = {
	&"tie": Vector2i(32, 3),
}

## Authored tessellation of the fitted ring stock, kept as the ceiling the
## budget reduces from and never raises.
const FITOUT_RING_SWEEP_SEGMENTS := 48
const FITOUT_RING_TUBE_SEGMENTS := 8

const BOW_RING_Z := -13.55
const BOW_RING_RADIUS := 2.45
const BOW_RING_CENTRE_Y := 1.85
## Shift applied to the whole inherited `CockpitInterior` / canopy hierarchy so
## the common cockpit lands on the Halyard's forward flight deck. The internal
## seat-anchor and camera offsets are never touched, which is what preserves the
## frozen fleet-wide 1.76 m feet-frame-to-eye-point rise
## (`SEAT_TO_COCKPIT_CAMERA_RISE` in `tests/fleet_role_differentiation_test.gd`).
const COCKPIT_SHIFT := Vector3(-0.70, -1.47, -11.55)
## Port hatch and airstair station, in craft-local z. See the note in
## `_build_flank_detail` for why this is a deck-driven number rather than a
## styling one.
const AIRSTAIR_Z := -4.80
## The port airstair and its visible hatch surround are 1.90 m wide along the
## hull.  Keep a physical aperture of the same width in the pressure wall: it
## is 1.14 m wider than the production player's 0.76 m capsule diameter, so a
## crew member can actually pass from the stair onto the cabin deck while the
## wall continues to protect both adjacent exterior edges.
const PORT_AIRSTAIR_HATCH_APERTURE_WIDTH := 1.90
## The port hatch follows the inherited canopy lifecycle, but slides aft into
## the pressure-wall pocket instead of reproducing the hidden fighter canopy.
## At this offset the 1.90 m seal is 0.10 m clear of the physical aperture.
const PORT_HATCH_OPEN_OFFSET := Vector3(0.0, 0.0, 2.00)
const PORT_HATCH_DOOR_CLOSED_POSITION := Vector3(-2.36, 1.55, AIRSTAIR_Z)
const PORT_HATCH_SEAL_CLOSED_POSITION := Vector3(-2.30, 1.55, AIRSTAIR_Z)
const PORT_HATCH_BLOCKER_SIZE := Vector3(0.14, 2.00, 1.80)
## Transverse engine yoke station, clear aft of the pressure hull.
const TAIL_YOKE_Z := 11.20
## A mechanically hinged isolation vane on the tail-yoke cap. In nominal state
## the 0.82 m face lies flat and fully supported by the cap; engine-bay damage
## presents the same solid plate upright at its rear hinge. The upright face is
## centred between the two inboard engines and clears their housings in Y, so a
## normal chase camera reads a real silhouette change instead of relying only on
## colour. Both poses touch the unchanged TailYoke/Engine collision envelope.
const ENGINE_DAMAGE_VANE_SIZE := Vector3(1.65, 0.82, 0.14)
const ENGINE_DAMAGE_VANE_HINGE := Vector3(0.0, 2.36, 11.78)
const ENGINE_DAMAGE_VANE_NOMINAL_POSITION := Vector3(0.0, 2.43, 11.37)
const ENGINE_DAMAGE_VANE_DAMAGED_POSITION := Vector3(0.0, 2.77, 11.78)
const ENGINE_DAMAGE_VANE_FAILED_ROLL_DEGREES := -34.0
const CREW_SEAT_ROWS: Array[float] = [-8.00, -5.40, -2.80]
const CREW_SEAT_HALF_SPACING := 1.30
const CABIN_WINDOW_COUNT := 10
const CABIN_WINDOW_FIRST_Z := -8.30
const CABIN_WINDOW_PITCH := 1.55
## The two existing overhead lockers narrow toward the flight deck (-Z). Their
## shared matte silhouette gives a standing crew member a persistent fore/aft
## read without adding a sign, light, route marker or renderer submission.
const CABIN_STOWAGE_SIZE := Vector3(1.10, 0.52, 7.20)
const CABIN_STOWAGE_FORWARD_INSET := 0.27

## Compact dorsal self-defence hardware. These dimensions remain below the
## Jovian freighter's 0.68 m base, 0.19 m barrel radius and 1.55 m barrel length:
## the Halyard owns the fleet's slowest cadence, so its weapon silhouette must
## read as the lightest defensive fit rather than as freight-scale armament.
const DEFENSIVE_MOUNT_BASE_RADIUS := 0.36
const DEFENSIVE_BARREL_RADIUS := 0.11
const DEFENSIVE_BARREL_LENGTH := 1.10
const DEFENSIVE_SHROUD_SIZE := Vector3(0.34, 0.28, 0.56)
const DEFENSIVE_COLLAR_RADIUS := 0.16
const DEFENSIVE_COLLAR_LENGTH := 0.14
const DEFENSIVE_LENS_RADIUS := 0.075
## The two lenses sit on the bow at ship-local 4.24 m. Parked on Fleet Dock 02
## the bow overhangs the slab, so the only deck a crew member stands on runs
## alongside the midships hull and the closest a standing eye gets to a lens is
## across that overhang: declared at 2.5 m, where the 7.5 cm lens meets the
## shared tolerance at the twelve-meridian floor.
const DEFENSIVE_MUZZLE_LENS_NEAREST_VIEW_METRES := 2.5
const DEFENSIVE_MUZZLE_POSITIONS := [
	Vector3(-1.75, 4.24, -7.65),
	Vector3(1.75, 4.24, -7.65),
]
const DEFENSIVE_VISUAL_PARTS_PER_MOUNT := 5

## Component-local render allocation freeze. The seven dorsal ribs are repeated,
## childless exterior trim: no collider, route, seat, boarding, propulsion,
## damage, weapon, audio, lifecycle or evidence contract names one of them. They
## retain one authored copy at each original transform, but share one renderer
## submission through a ship-local MultiMesh.
const SPINE_RIB_SIZE := Vector3(1.90, 0.425, 0.28)
const SPINE_RIB_COPY_COUNT := 7
## The three hull-shade faces of the five-piece bow docking arch are immutable
## silhouette geometry. The target plate and struts remain separate docking
## landmarks; only these equal-mesh, equal-material presentation faces share a
## renderer allocation.
const BOW_DOCKING_ARCH_SHADE_COPY_COUNT := 3
const GEAR_DAMPER_RADIUS := 0.12
const GEAR_DAMPER_HEIGHT := 0.83
const GEAR_DAMPER_COPY_COUNT := 4
## The four equal landing pads are immutable exterior presentation. Physical
## ground contact remains the single LandingGearCollision shape, so one batch
## preserves the complete four-point silhouette while removing three nodes and
## three renderer submissions from every Halyard instance.
const LANDING_GEAR_FOOT_SIZE := Vector3(1.20, 0.20, 1.65)
const LANDING_GEAR_FOOT_COPY_COUNT := 4
## The six aft-bay rack readouts are immutable status dressing, not the live
## crew-status display or repair authority. Keeping them in one ship-local
## batch preserves their moving-interior parent transform while removing five
## renderer submissions and five scene nodes.
const AFT_RACK_PANEL_SIZE := Vector3(0.05, 0.32, 1.00)
const AFT_RACK_PANEL_COPY_COUNT := 6
## The four deployed airstair treads are fixed exterior presentation. Boarding
## remains owned by the separate ramp collider and route markers, so the tread
## silhouettes may share one renderer without changing traversal authority.
const AIRSTAIR_TREAD_SIZE := Vector3(0.46, 0.14, 1.55)
const AIRSTAIR_TREAD_COPY_COUNT := 4
## Low-profile amber nosing makes each deployed tread readable from both the
## berth and the open cabin threshold. This is immutable luminous dressing;
## the separate ramp collider and route markers remain the boarding contract.
const AIRSTAIR_NOSING_SIZE := Vector3(0.06, 0.03, 1.38)
const AIRSTAIR_NOSING_COPY_COUNT := 4
## The six crew-seat backs are equal, childless cabin presentation. The seat
## roots and their anchors retain every occupant and role contract.
const CREW_SEAT_BACK_SIZE := Vector3(0.68, 0.92, 0.15)
const CREW_SEAT_BACK_COPY_COUNT := 6
## The paired uprights at each end of the cabin are equal, childless pressure-
## frame dressing. Separate route markers, hatch collider and seat anchors own
## every traversal and occupancy fact; the four visible posts share one batch.
const CABIN_PORTAL_UPRIGHT_SIZE := Vector3(0.18, 2.80, 0.22)
const CABIN_PORTAL_UPRIGHT_COPY_COUNT := 4
# Four merged finish meshes contain the fitted shell closures, access supports
# and engine hardware; three hull decals share their retained visual root.
# A further four finish meshes carry all four nacelles' cooling and service
# hardware. Cabin fittings remain on the moving interior root.
#
# Refrozen for the tenth node trim (914432dae, 7fefb7fbe). Lifting the
# shared-stock and authored-metadata refusals lets `ShipFitoutBatch` fold
# eighteen more exterior renderers into those finish meshes. This is the same
# craft, drawing the same triangles at the same placements, from fewer nodes:
# the identities and per-piece facts the folded renderers used to answer for are
# now answered by `AUTHORED_PIECE_INDEX_META`.
# Refrozen: the tenth node trim folds eighteen more exterior renderers.
const RENDER_DESCENDANT_COUNT := 114
# Refrozen: those same eighteen renderers are the MeshInstance3D nodes that went.
const RENDER_MESH_INSTANCE_COUNT := 97
const RENDER_MULTIMESH_BATCH_COUNT := 9
# Refrozen: one drawn copy per folded renderer, all eighteen now drawn by a batch.
const RENDER_DRAWN_COPY_COUNT := 183
# Refrozen: the eighteen folded renderers submitted fifteen more surfaces than
# the merged buffers that replaced them; every triangle is still submitted.
const RENDER_GEOMETRY_SUBMISSION_COUNT := 115
# The formed exterior adds one shoulder mesh. Identification ribbons follow
# the pressure cheek profile, replacing the old shared rectangular stock.
# Fitted canopy rails, rear bows and lined windshield jambs have distinct
# port/starboard profiles; each jamb carries shell and liner surfaces.
# Refrozen: the tenth node trim's folded renderers release thirteen more meshes
# than the merged buffers standing in for them allocate. A mesh some other
# renderer still draws is retained by the piece index and never freed, so every
# `*_resource_sharing_test` identity survives the drop.
const RENDER_UNIQUE_MESH_RESOURCE_COUNT := 79
# Includes the shared soft-exhaust ShaderMaterial installed on all four plumes.
const RENDER_UNIQUE_MATERIAL_RESOURCE_COUNT := 18

var _halyard_built := false
var _halyard_visual: Node3D
var _halyard_materials: Dictionary = {}
var _box_mesh_cache: Dictionary = {}
# Separate from renderer-owned meshes; released after the final fitout consumer.
var _fitout_surface_cache: Dictionary = {}
var _fitout_consolidation_report: Dictionary = {}
var _walkable_interior: Node3D
var _crew_cabin: Node3D
# Both representations are constructed once. Original close/shared paths stay
# intact; the far sibling follows the same banked presentation transform.
const WHOLE_LOD_FAR_DISTANCE := 120.0
const WHOLE_LOD_CLOSE_DISTANCE := 100.0
var _whole_lod_far_root: Node3D
var _whole_lod_close_geometry: Array[GeometryInstance3D] = []
var _whole_lod_shared_geometry: Array[GeometryInstance3D] = []
var _whole_lod_close_visibility: Dictionary = {}
var _whole_lod_far := false
var _whole_lod_camera_id := 0
var _whole_lod_camera_distance := 0.0
var _whole_lod_close_reason: StringName = &""

var _port_hatch_door: MeshInstance3D
var _port_hatch_door_seal: MeshInstance3D
var _port_hatch_blocker: CollisionShape3D
var _aft_systems_bay: Node3D
var _moving_interior_component: MovingInteriorFrame
var _occupant_volume: Area3D
var _interior_access_marker: Marker3D
var _interior_deck_marker: Marker3D
var _interior_exit_marker: Marker3D
var _cabin_stand_marker: Marker3D
var _co_pilot_station_anchor: Marker3D
var _crew_seat_anchors: Array[Marker3D] = []
var _interior_occupant_count := 0
var _engine_plumes: Array[MeshInstance3D] = []
var _engine_cores: Array[MeshInstance3D] = []
var _halyard_engine_lights: Array[OmniLight3D] = []
var _engine_damage_vane: MeshInstance3D
var _engine_damage_vane_material: StandardMaterial3D
var _elapsed_halyard := 0.0
var _spine_rib_mesh: Mesh
var _spine_rib_batch: MultiMeshInstance3D
var _spine_rib_transforms: Array[Transform3D] = []
var _crew_role_authority: CrewSeatRoleAuthority
## Instantiated through HalyardCrewStatusDisplayType's explicit preload so this
## production binding does not depend on the editor's global class-name cache.
var _crew_status_display: Node3D
var _crew_status_repair_sequence := -1
var _skip_next_crew_status_repair_snapshot := false
var _network_engineer_repair_presentation_enabled := false
var _network_engineer_repair_presentation: Dictionary = {}
var _network_crew_status_presentation: Dictionary = {}
var _loadmaster_station_sign: Label3D
var _loadmaster_wayfinding_panel: MeshInstance3D
var _loadmaster_wayfinding_role_key: MeshInstance3D
var _loadmaster_station_sign_snapshot: Dictionary = {}
var _passenger_ping_cooldowns: Dictionary = {}
var _gunner_role_cooldowns: Dictionary = {}
var _passenger_ping_markers: Dictionary = {}
var _loadmaster_manifest_receipt: Dictionary = {}
var _loadmaster_manifest_generation := 1
var _gunner_target_selection: Dictionary = {}
var _gunner_target_generation := 1
var _gunner_last_fire: Dictionary = {}
var _engineer_component_selection: Dictionary = {}
var _engineer_component_generation := 1
var _engineer_repair_authority: RepairAuthority
var _engineer_repair_actor_id: StringName = &""
var _engineer_repair_elapsed := 0.0
var _engineer_repair_state: Dictionary = {
	"status": &"idle",
	"reason": &"",
	"component_id": &"",
	"component_generation": 0,
	"progress": 0.0,
}
var _pilot_command_source: HalyardPilotCommandSource
var _pilot_command_state: Dictionary = {}
var _pilot_last_request_sequence := -1
var _pilot_command_seat_generation := 0
var _emergency_pilot_handoff_state: Dictionary = {}
var _ship_perspective_audio_binding: RefCounted
var _loadmaster_audio_binding: RefCounted


func _uses_torrent_reconstruction_presentation() -> bool:
	return false


func _enter_tree() -> void:
	super._enter_tree()
	if _engine_damage_vane != null:
		call_deferred("_sync_engine_damage_vane")
	_clear_loadmaster_station_display(&"ship_attached")
	if _ship_perspective_audio_binding != null:
		call_deferred("_rebind_halyard_perspective_audio")
	if _loadmaster_audio_binding != null:
		call_deferred("_rebind_loadmaster_audio")
	# `_ready()` runs only once for a retained Node.  On later tree entries the
	# existing occupant Area has a fresh physics space, so rebind it after the
	# tree is live instead of leaving cabin walkers unregistered.
	if _halyard_built:
		call_deferred("_bind_optional_interior_frame")
		# `_exit_tree()` parks the cabin engineer panel on its detached copy and
		# arms a one-shot skip so no repair envelope from the outgoing lifecycle
		# can land on it. That skip belongs to the detach. Left armed across the
		# re-entry it was consumed by the refresh below instead, which then
		# rendered the cleared view: a Halyard that had been streamed out and
		# back — every production `Main` re-entry does this — came back with its
		# engineer panel reading `REPAIR [READY // IDLE // REPAIR READY]`, the
		# repair-kit inventory field silently gone from a craft carrying a full
		# kit load, until some later crew event happened to republish it.
		_skip_next_crew_status_repair_snapshot = false
		call_deferred("refresh_crew_status_display")


func _ready() -> void:
	super._ready()
	_ship_perspective_audio_binding = ShipPerspectiveAudioBindingType.new()
	_loadmaster_audio_binding = HalyardLoadmasterAudioBindingType.new()
	_loadmaster_audio_binding.attach()
	var perspective_result: Dictionary = _ship_perspective_audio_binding.bind(_ship_audio_rig)
	if bool(perspective_result.get("accepted", false)):
		camera_view_changed.connect(_on_halyard_camera_view_changed)
	else:
		_ship_perspective_audio_binding = null
	loadmaster_manifest_cleared.connect(_on_loadmaster_audio_cleared)
	if not _halyard_built:
		_halyard_built = rebuild_variant_presentation(_build_halyard_variant)
	if _halyard_built:
		_halyard_built = _reconfigure_component_damage_from_final_root_collision()
		# A retained transport may leave and re-enter the scene tree without
		# rebuilding its variant presentation.  Reconfigure the live occupancy
		# Area in that path as well so a crew member who crosses the hatch after
		# re-entry is registered with the moving interior.
		_bind_optional_interior_frame()
	if not component_damage_changed.is_connected(_on_halyard_component_damage_changed):
		component_damage_changed.connect(_on_halyard_component_damage_changed)
	_sync_engine_damage_vane()
	_apply_halyard_metadata()
	_sync_halyard_engine_presentation_immediately()
	_build_loadmaster_station_display()


## Reuses the common canopy state as the sole boarding-surface lifecycle. The
## inherited fighter canopy remains hidden, while Halyard's real port hatch and
## its matching blocker move together through every tweened fraction.
func _set_canopy_open_fraction(open_fraction: float) -> void:
	super._set_canopy_open_fraction(open_fraction)
	_sync_port_hatch_open_fraction(open_fraction)


func _sync_port_hatch_open_fraction(open_fraction: float) -> void:
	var offset := PORT_HATCH_OPEN_OFFSET * clampf(open_fraction, 0.0, 1.0)
	if is_instance_valid(_port_hatch_door):
		_port_hatch_door.position = PORT_HATCH_DOOR_CLOSED_POSITION + offset
	if is_instance_valid(_port_hatch_door_seal):
		_port_hatch_door_seal.position = PORT_HATCH_SEAL_CLOSED_POSITION + offset
	if is_instance_valid(_port_hatch_blocker):
		_port_hatch_blocker.position = PORT_HATCH_DOOR_CLOSED_POSITION + offset


func _exit_tree() -> void:
	_interrupt_engineer_repair(&"ship_detached")
	_clear_engineer_status_display_lifecycle()
	_clear_loadmaster_manifest(&"ship_detached")
	_clear_loadmaster_station_display(&"ship_detached")
	if _ship_perspective_audio_binding != null:
		if camera_view_changed.is_connected(_on_halyard_camera_view_changed):
			camera_view_changed.disconnect(_on_halyard_camera_view_changed)
		_ship_perspective_audio_binding.detach()
	if _loadmaster_audio_binding != null:
		if loadmaster_manifest_cleared.is_connected(_on_loadmaster_audio_cleared):
			loadmaster_manifest_cleared.disconnect(_on_loadmaster_audio_cleared)
		_loadmaster_audio_binding.detach()
	super._exit_tree()


func _rebind_halyard_perspective_audio() -> void:
	if not is_inside_tree() or _ship_perspective_audio_binding == null \
			or _ship_audio_rig == null or not is_instance_valid(_ship_audio_rig):
		return
	var snapshot: Dictionary = _ship_perspective_audio_binding.get_snapshot()
	if bool(snapshot.get("attached", false)):
		return
	var result: Dictionary = _ship_perspective_audio_binding.bind(_ship_audio_rig)
	if bool(result.get("accepted", false)) \
			and not camera_view_changed.is_connected(_on_halyard_camera_view_changed):
		camera_view_changed.connect(_on_halyard_camera_view_changed)


func _on_halyard_camera_view_changed(view: StringName) -> void:
	if _ship_perspective_audio_binding == null:
		return
	var perspective: StringName = (
		&"cockpit" if view == CAMERA_VIEW_COCKPIT else &"exterior"
	)
	var generation := int(_ship_perspective_audio_binding.get_snapshot().get("generation", -1))
	_ship_perspective_audio_binding.present_perspective(perspective, generation)
	if _loadmaster_audio_binding != null:
		_loadmaster_audio_binding.present_perspective(&"cockpit" if perspective == &"cockpit" else &"cabin")


func _rebind_loadmaster_audio() -> void:
	if not is_inside_tree() or _loadmaster_audio_binding == null:
		return
	var snapshot: Dictionary = _loadmaster_audio_binding.get_snapshot()
	if not bool(snapshot.get("attached", false)):
		_loadmaster_audio_binding.attach(int(snapshot.get("generation", 0)))
	_on_halyard_camera_view_changed(get_camera_view())


func _on_loadmaster_audio_cleared(generation: int, reason: StringName) -> void:
	if _loadmaster_audio_binding != null:
		_loadmaster_audio_binding.present_cleared(generation, reason)


func get_loadmaster_audio_snapshot() -> Dictionary:
	return _loadmaster_audio_binding.get_snapshot() \
		if _loadmaster_audio_binding != null else {"attached": false}


func _present_loadmaster_result(result: Dictionary) -> void:
	if _loadmaster_audio_binding == null:
		return
	if bool(result.get("accepted", false)):
		var effect := result.get("effect", {}) as Dictionary
		var receipt := effect.get("receipt", {}) as Dictionary
		if not receipt.is_empty():
			_loadmaster_audio_binding.present_accepted_receipt(receipt)
	else:
		_loadmaster_audio_binding.present_rejected_result(result)


func get_ship_perspective_audio_snapshot() -> Dictionary:
	return _ship_perspective_audio_binding.get_snapshot() \
		if _ship_perspective_audio_binding != null else {"attached": false}


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _reset_for_reuse_mutation_blocked():
		return
	_advance_crew_role_cooldowns(maxf(delta, 0.0))
	_advance_engineer_repair(maxf(delta, 0.0))
	_cleanup_detached_passenger_pings()
	_elapsed_halyard += delta
	_update_halyard_presentation(delta)
	_update_halyard_whole_lod_from_camera()


func apply_damage(
		amount: float,
		world_hit_position: Vector3 = Vector3.INF,
		world_hit_normal: Vector3 = Vector3.ZERO,
		presentation_receipt_id: int = -1,
		defer_presentation: bool = false
	) -> void:
	super.apply_damage(
		amount,
		world_hit_position,
		world_hit_normal,
		presentation_receipt_id,
		defer_presentation
	)
	if is_destroyed():
		_set_interior_operational(false)


func _preflight_variant_reset_for_reuse(spawn_transform: Transform3D) -> Dictionary:
	return super._preflight_variant_reset_for_reuse(spawn_transform)


func _commit_variant_reset_for_reuse(context: Dictionary) -> void:
	super._commit_variant_reset_for_reuse(context)
	if _crew_status_display != null and is_instance_valid(_crew_status_display):
		_clear_engineer_status_display_lifecycle()
	_clear_passenger_ping_markers(&"ship_reused")
	_clear_loadmaster_manifest(&"ship_reused", false)
	_clear_loadmaster_station_display(&"ship_reused")
	_loadmaster_manifest_generation = 1
	_passenger_ping_cooldowns.clear()
	_gunner_role_cooldowns.clear()
	_clear_gunner_target_selection(&"ship_reused", false)
	_gunner_target_generation = 1
	_clear_engineer_component_selection(&"ship_reused", false)
	_engineer_component_generation = 1
	_reset_engineer_repair_state()
	_clear_pilot_command(&"ship_reused")
	_pilot_last_request_sequence = -1
	_pilot_command_seat_generation = 0
	_set_interior_operational(true)
	_sync_engine_damage_vane()
	if _moving_interior_component != null:
		_moving_interior_component.configure(self, INTERIOR_BOUNDS, _occupant_volume)
		_moving_interior_component.reset_frame_tracking(true)
	refresh_crew_status_display()


# ------------------------------------------------------------- contracts ----


func get_halyard_visual_root() -> Node3D:
	return _halyard_visual


## Stable local combat registry identity for this craft. The shared combat
## authority remains the owner of actual registration.
func get_combat_source_id() -> int:
	return COMBAT_SOURCE_ID


## Binds the session-owned seat/role authority to this physical Halyard. The
## Halyard never creates a second seat ledger: claims, generations, and intent
## sequencing remain in the injected authority, while this ship only consumes
## receipts that its own component owner can apply.
func attach_crew_role_authority(authority: CrewSeatRoleAuthority) -> Dictionary:
	if authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	if _crew_role_authority != null and _crew_role_authority != authority:
		return _crew_role_result(false, &"authority_already_attached")
	var snapshot := authority.get_snapshot()
	if not bool(snapshot.get("roster_sealed", false)):
		return _crew_role_result(false, &"roster_not_sealed")
	var seats: Array = snapshot.get("seats", []) as Array
	if seats.size() != CrewSeatRoleAuthorityType.get_halyard_roster().size():
		return _crew_role_result(false, &"halyard_roster_mismatch")
	for seat_variant in seats:
		if not seat_variant is Dictionary:
			return _crew_role_result(false, &"halyard_roster_mismatch")
		var seat := seat_variant as Dictionary
		if StringName(seat.get("vessel_id", &"")) != &"halyard_new_design" \
				or StringName(seat.get("frame_id", &"")) != &"halyard_walkable_interior":
			return _crew_role_result(false, &"halyard_roster_mismatch")
	_crew_role_authority = authority
	refresh_crew_status_display()
	var result := _crew_role_result(true, &"authority_attached")
	result["role_count"] = seats.size()
	return result


## A local session may hand this seam back only after its own claims ended.
## Foreign authority identities and occupied ledgers are never replaced.
func detach_crew_role_authority(authority: CrewSeatRoleAuthority) -> bool:
	if authority == null or _crew_role_authority != authority \
			or not (authority.get_snapshot().get("assignments", []) as Array).is_empty():
		return false
	_crew_role_authority = null
	refresh_crew_status_display()
	return true


func get_crew_role_authority() -> CrewSeatRoleAuthority:
	return _crew_role_authority


## Explicit presentation refresh from one detached gameplay snapshot. This is
## caller-driven and never polls authority or gameplay state.
func refresh_crew_status_display() -> Dictionary:
	if not is_inside_tree() or _crew_status_display == null or not is_instance_valid(_crew_status_display):
		return {}
	var snapshot := get_crew_role_gameplay_snapshot()
	if _network_engineer_repair_presentation_enabled and _network_engineer_repair_presentation.is_empty():
		_crew_status_display.present_engineer_repair_waiting()
	elif _skip_next_crew_status_repair_snapshot:
		_skip_next_crew_status_repair_snapshot = false
	else:
		_crew_status_repair_sequence = mini(
			_crew_status_repair_sequence + 1,
			HalyardCrewStatusDisplayType.MAX_SAFE_SEQUENCE
		)
		var repair_presentation: Dictionary = _crew_status_display.get_repair_presentation_snapshot()
		var result: Dictionary = _crew_status_display.present_engineer_repair_snapshot({
			"generation": int(repair_presentation.get("generation", 0)),
			"sequence": _crew_status_repair_sequence,
			"repair_snapshot": {
				"repair": _network_engineer_repair_presentation.duplicate(true),
				"owner": {}, "presentation_only": true,
			} if _network_engineer_repair_presentation_enabled else get_engineer_repair_network_snapshot(),
		})
		if _network_engineer_repair_presentation_enabled and not bool(result.get("accepted", false)):
			_crew_status_display.present_engineer_repair_waiting()
	var crew_presentation := _network_crew_status_presentation if _network_engineer_repair_presentation_enabled else snapshot
	var display_snapshot: Dictionary = _crew_status_display.present_crew_snapshot(crew_presentation)
	_present_loadmaster_station_snapshot(snapshot.get("loadmaster_manifest", {}))
	return display_snapshot


## Display facts only: host repair and crew views never enter this craft's
## authority, stock, component ledger or gameplay snapshot. A current network
## cabin with no crew view stays detached instead of showing local claims.
func set_network_engineer_repair_presentation(
		enabled: bool, repair: Dictionary = {}, crew_status: Dictionary = {}
	) -> void:
	if enabled == _network_engineer_repair_presentation_enabled \
			and (not enabled or (repair == _network_engineer_repair_presentation \
				and crew_status == _network_crew_status_presentation)):
		return
	_network_engineer_repair_presentation_enabled = enabled
	_network_engineer_repair_presentation = repair.duplicate(true) if enabled else {}
	_network_crew_status_presentation = crew_status.duplicate(true) if enabled else {}
	_skip_next_crew_status_repair_snapshot = false
	refresh_crew_status_display()


func get_crew_status_display() -> Node3D:
	return _crew_status_display


func get_loadmaster_station_display_snapshot() -> Dictionary:
	return _loadmaster_station_sign_snapshot.duplicate(true)


func get_loadmaster_station_display_readout() -> String:
	return _loadmaster_station_sign.text if is_instance_valid(_loadmaster_station_sign) else ""


## Builds one presentation-only plaque outside the authored visual root. Keeping
## it on the ship root preserves the frozen Halyard mesh/collision budgets while
## the plaque still follows the physical cabin seat through the moving hull.
## The raised seat-back placement, 13.4 cm text em, and full-height vertical key
## let a player identify this optional role from the ordinary cabin aisle without
## relying on colour. Neither backing shape owns collision, light, or authority.
func _build_loadmaster_station_display() -> void:
	if is_instance_valid(_loadmaster_station_sign):
		_position_loadmaster_station_display()
		return
	_loadmaster_wayfinding_panel = _box(
		self,
		"LoadmasterStationWayfindingPanel",
		Vector3.ZERO,
		LOADMASTER_WAYFINDING_PANEL_SIZE,
		_halyard_materials.dark
	)
	_loadmaster_wayfinding_panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_loadmaster_wayfinding_panel.set_meta("presentation_only", true)
	_loadmaster_wayfinding_panel.set_meta("color_independent", true)
	_loadmaster_wayfinding_panel.set_meta("seat_id", LOADMASTER_STATION_SEAT_ID)
	_loadmaster_wayfinding_panel.set_meta(
		"readability_distance_m", LOADMASTER_WAYFINDING_READABILITY_DISTANCE_M
	)
	_loadmaster_wayfinding_role_key = _box(
		self,
		"LoadmasterStationRoleKey",
		Vector3.ZERO,
		LOADMASTER_WAYFINDING_ROLE_KEY_SIZE,
		_halyard_materials.boarding_route
	)
	_loadmaster_wayfinding_role_key.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_loadmaster_wayfinding_role_key.set_meta("presentation_only", true)
	_loadmaster_wayfinding_role_key.set_meta("color_independent", true)
	_loadmaster_wayfinding_role_key.set_meta("shape_role", &"full_height_port_bar")
	_loadmaster_wayfinding_role_key.set_meta("seat_id", LOADMASTER_STATION_SEAT_ID)
	_loadmaster_station_sign = Label3D.new()
	_loadmaster_station_sign.name = "LoadmasterStationSign"
	_loadmaster_station_sign.font_size = 56
	_loadmaster_station_sign.pixel_size = 0.0017
	_loadmaster_station_sign.modulate = Color("b9f1d0")
	_loadmaster_station_sign.outline_modulate = Color("07111d")
	_loadmaster_station_sign.outline_size = 10
	_loadmaster_station_sign.no_depth_test = false
	_loadmaster_station_sign.double_sided = false
	_loadmaster_station_sign.set_meta("presentation_only", true)
	_loadmaster_station_sign.set_meta("color_independent", true)
	_loadmaster_station_sign.set_meta("seat_id", LOADMASTER_STATION_SEAT_ID)
	_loadmaster_station_sign.set_meta("route_id", &"crew_cabin_port_row_00")
	_loadmaster_station_sign.set_meta(
		"readability_distance_m", LOADMASTER_WAYFINDING_READABILITY_DISTANCE_M
	)
	add_child(_loadmaster_station_sign)
	_position_loadmaster_station_display()
	_clear_loadmaster_station_display(&"display_ready")


func _position_loadmaster_station_display() -> void:
	if not is_instance_valid(_loadmaster_station_sign):
		return
	var anchor := get_loadmaster_station_anchor()
	if not is_instance_valid(anchor):
		_loadmaster_station_sign.visible = false
		if is_instance_valid(_loadmaster_wayfinding_panel):
			_loadmaster_wayfinding_panel.visible = false
		if is_instance_valid(_loadmaster_wayfinding_role_key):
			_loadmaster_wayfinding_role_key.visible = false
		return
	var plaque_basis := anchor.global_basis.orthonormalized()
	var plaque_position := anchor.global_position \
			+ plaque_basis * LOADMASTER_WAYFINDING_LOCAL_OFFSET
	_loadmaster_station_sign.global_position = plaque_position \
			+ plaque_basis * LOADMASTER_WAYFINDING_TEXT_OFFSET
	_loadmaster_station_sign.global_rotation = anchor.global_rotation
	_loadmaster_station_sign.visible = true
	if is_instance_valid(_loadmaster_wayfinding_panel):
		_loadmaster_wayfinding_panel.global_transform = Transform3D(
			plaque_basis,
			plaque_position
		)
		_loadmaster_wayfinding_panel.visible = true
	if is_instance_valid(_loadmaster_wayfinding_role_key):
		_loadmaster_wayfinding_role_key.global_transform = Transform3D(
			plaque_basis,
			plaque_position + plaque_basis * LOADMASTER_WAYFINDING_ROLE_KEY_OFFSET
		)
		_loadmaster_wayfinding_role_key.visible = true


func _present_loadmaster_station_snapshot(source: Variant) -> void:
	if not source is Dictionary:
		_clear_loadmaster_station_display(&"invalid_snapshot")
		return
	var detached := source as Dictionary
	var receipt := detached.get("receipt", {}) as Dictionary
	var state := &"standby"
	var manifest_id := &""
	var route_id := &""
	var ready := false
	var generation := int(detached.get("manifest_generation", 0))
	if not receipt.is_empty():
		manifest_id = StringName(receipt.get("manifest_id", &""))
		route_id = StringName(receipt.get("route_id", &""))
		ready = bool(receipt.get("ready", false))
		state = &"ready" if ready else &"blocked"
	_loadmaster_station_sign_snapshot = {
		"schema_version": 1,
		"seat_id": LOADMASTER_STATION_SEAT_ID,
		"route_id": route_id,
		"manifest_id": manifest_id,
		"manifest_generation": generation,
		"state": state,
		"ready": ready,
		"wayfinding_role": &"loadmaster",
		"readability_distance_m": LOADMASTER_WAYFINDING_READABILITY_DISTANCE_M,
		"color_independent": true,
		"presentation_only": true,
		"cargo_transfer_authority": false,
		"inventory_mutation_authority": false,
		"reward_authority": false,
		"helm_authority": false,
	}.duplicate(true)
	if is_instance_valid(_loadmaster_station_sign):
		_loadmaster_station_sign.text = (
			"LOADMASTER\n[%s]\nMANIFEST %s\nROUTE %s"
			% [str(state).to_upper(), str(manifest_id) if not manifest_id.is_empty() else "--", str(route_id) if not route_id.is_empty() else "--"]
		)
		_fit_loadmaster_station_text()
		_position_loadmaster_station_display()


func _fit_loadmaster_station_text() -> void:
	# Receipt identifiers vary in length; keep live text inside the fitted face.
	var widest := 1.0
	for line in _loadmaster_station_sign.text.split("\n"):
		widest = maxf(widest, ThemeDB.fallback_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _loadmaster_station_sign.font_size).x)
	_loadmaster_station_sign.pixel_size = minf(0.0017, 0.86 / widest)


func _clear_loadmaster_station_display(reason: StringName) -> void:
	_loadmaster_station_sign_snapshot = {
		"schema_version": 1,
		"seat_id": LOADMASTER_STATION_SEAT_ID,
		"route_id": &"",
		"manifest_id": &"",
		"manifest_generation": _loadmaster_manifest_generation,
		"state": &"standby",
		"ready": false,
		"reason": reason,
		"wayfinding_role": &"loadmaster",
		"readability_distance_m": LOADMASTER_WAYFINDING_READABILITY_DISTANCE_M,
		"color_independent": true,
		"presentation_only": true,
		"cargo_transfer_authority": false,
		"inventory_mutation_authority": false,
		"reward_authority": false,
		"helm_authority": false,
	}.duplicate(true)
	if is_instance_valid(_loadmaster_station_sign):
		_loadmaster_station_sign.text = "LOADMASTER\n[STANDBY]\nMANIFEST --\nROUTE --"
		_fit_loadmaster_station_text()
		_loadmaster_station_sign.visible = is_inside_tree()


## Server-only bridge for the network session's already-admitted role receipt.
## The Halyard authority remains the final physical roster gate.
func admit_network_crew_role(
	occupant_peer_id: int,
	peer_generation: int,
	avatar_id: StringName,
	seat_id: StringName,
	role: StringName,
	seat_generation: int,
	request_sequence: int
) -> Dictionary:
	if peer_generation <= 0 or seat_generation <= 0 or request_sequence <= 0:
		return _crew_role_result(false, &"invalid_network_generation")
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var assignment := _crew_role_authority.get_assignment(occupant_peer_id, avatar_id)
	if not assignment.is_empty():
		if StringName(assignment.get("seat_id", &"")) != seat_id \
				or StringName(assignment.get("role", &"")) != role:
			return _crew_role_result(false, &"network_seat_mismatch")
		var already := _crew_role_result(true, &"network_role_already_admitted")
		already["assignment"] = assignment.duplicate(true)
		return already
	var authority_snapshot := _crew_role_authority.get_snapshot()
	var authority_peer_id := int(authority_snapshot.get("authority_peer_id", 1))
	var result := _crew_role_authority.claim(
		authority_peer_id, occupant_peer_id, avatar_id, seat_id, role, request_sequence
	)
	if bool(result.get("accepted", false)):
		refresh_crew_status_display()
	return result


func release_network_crew_role(
	occupant_peer_id: int,
	peer_generation: int,
	avatar_id: StringName,
	seat_id: StringName,
	seat_generation: int,
	request_sequence: int
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var assignment := _crew_role_authority.get_assignment(occupant_peer_id, avatar_id)
	if assignment.is_empty():
		return _crew_role_result(true, &"network_role_already_released")
	if peer_generation <= 0 or StringName(assignment.get("seat_id", &"")) != seat_id \
			or int(assignment.get("seat_generation", 0)) != seat_generation:
		return _crew_role_result(false, &"network_seat_mismatch")
	var authority_peer_id := int(_crew_role_authority.get_snapshot().get("authority_peer_id", 1))
	var result := _crew_role_authority.release(
		authority_peer_id, occupant_peer_id, avatar_id, seat_id, request_sequence, seat_generation
	)
	if bool(result.get("accepted", false)):
		if seat_id == &"crew_port_01":
			_clear_engineer_status_display_lifecycle()
		refresh_crew_status_display()
	return result


## Returns the detached pilot receipt currently held by the Halyard command
## source. The command source itself remains private to HeroShip's seam.
func get_crew_pilot_command_state() -> Dictionary:
	return _pilot_command_state.duplicate(true)


## Admits and immediately consumes the currently implemented Halyard role
## actions: pilot flight, engineer repair, gunner weapon, and passenger ping. Admission is
## server-owned by
## CrewSeatRoleAuthority; mutation is still owner-owned by ShipComponentDamage.
## Other role actions are intentionally left to their downstream authorities.
func submit_crew_intent(
		source_peer_id: int,
		occupant_peer_id: int,
		avatar_id: StringName,
		action: StringName,
		payload: Dictionary,
		request_sequence: int
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var assignment := _crew_role_authority.get_assignment(occupant_peer_id, avatar_id)
	if assignment.is_empty():
		return _crew_role_result(false, &"assignment_not_found")
	var role := StringName(assignment.get("role", &""))
	var is_loadmaster_manifest := role == CrewRoleGameplayProfileType.ROLE_PASSENGER \
			and StringName(assignment.get("seat_id", &"")) == LOADMASTER_STATION_SEAT_ID \
			and action == CrewRoleGameplayProfileType.ACTION_PASSENGER_CARGO_MANIFEST
	var supported := (
		role == CrewRoleGameplayProfileType.ROLE_PILOT
			and action == CrewRoleGameplayProfileType.ACTION_FLIGHT_COMMAND
	) or (
		role == CrewRoleGameplayProfileType.ROLE_ENGINEER
			and action == CrewRoleGameplayProfileType.ACTION_ENGINEER_REPAIR
	) or (
		role == CrewRoleGameplayProfileType.ROLE_GUNNER
			and action == CrewRoleGameplayProfileType.ACTION_GUNNER_FIRE
	) or (
		role == CrewRoleGameplayProfileType.ROLE_PASSENGER
			and action == CrewRoleGameplayProfileType.ACTION_PASSENGER_PING
	) or is_loadmaster_manifest
	if not supported:
		if is_loadmaster_manifest:
			_present_loadmaster_result(_crew_role_result(false, &"unsupported_halyard_role_action"))
		return _crew_role_result(false, &"unsupported_halyard_role_action")
	var admission := _crew_role_authority.submit_intent(
		source_peer_id,
		occupant_peer_id,
		avatar_id,
		action,
		payload,
		request_sequence
	)
	if not bool(admission.get("accepted", false)):
		if is_loadmaster_manifest:
			_present_loadmaster_result(admission)
		return admission
	var intent := admission.get("intent", {}) as Dictionary
	var effect := (
		_consume_pilot_flight_intent(intent)
		if role == CrewRoleGameplayProfileType.ROLE_PILOT
		else (
			_consume_engineer_repair_intent(intent)
			if role == CrewRoleGameplayProfileType.ROLE_ENGINEER
			else (
				_consume_gunner_fire_intent(intent)
				if role == CrewRoleGameplayProfileType.ROLE_GUNNER
				else (
					_consume_loadmaster_manifest_intent(intent)
					if is_loadmaster_manifest
					else _consume_passenger_ping_intent(intent)
				)
			)
		)
	)
	var result := admission.duplicate(true)
	result["status"] = &"intent_consumed" if bool(effect.get("accepted", false)) else &"intent_effect_rejected"
	result["consumed"] = bool(effect.get("accepted", false))
	result["effect"] = effect
	if is_loadmaster_manifest:
		_present_loadmaster_result(result)
	refresh_crew_status_display()
	return result


func _consume_pilot_flight_intent(intent: Dictionary) -> Dictionary:
	var payload := intent.get("payload", {}) as Dictionary
	var request_sequence := int(intent.get("request_sequence", -1))
	var seat_generation := int(intent.get("seat_generation", 0))
	var occupant_peer_id := int(intent.get("occupant_peer_id", 0))
	var avatar_id := StringName(intent.get("avatar_id", &""))
	if seat_generation <= 0:
		return _crew_role_result(false, &"invalid_pilot_generation")
	if not _pilot_command_state.is_empty():
		var current_peer_id := int(_pilot_command_state.get("occupant_peer_id", 0))
		var current_avatar_id := StringName(_pilot_command_state.get("avatar_id", &""))
		if current_peer_id != occupant_peer_id or current_avatar_id != avatar_id:
			return _crew_role_result(false, &"pilot_authority_busy")
		if seat_generation != _pilot_command_seat_generation:
			return _crew_role_result(false, &"stale_pilot_generation")
		if request_sequence <= _pilot_last_request_sequence:
			return _crew_role_result(false, &"stale_pilot_sequence")
	var telemetry := get_telemetry()
	if bool(telemetry.get("destroyed", false)):
		return _crew_role_result(false, &"ship_destroyed")
	if bool(telemetry.get("landing_active", false)):
		return _crew_role_result(false, &"pilot_blocked_during_landing")
	if _pilot_command_source == null or not is_instance_valid(_pilot_command_source):
		_pilot_command_source = HalyardPilotCommandSource.new()
		add_child(_pilot_command_source)
		var authority_snapshot := _crew_role_authority.get_snapshot()
		var authority_peer_id := int(authority_snapshot.get("authority_peer_id", 1))
		_pilot_command_source.set_authority_peer_id(authority_peer_id)
		_pilot_command_source.set_local_peer_id_override(authority_peer_id)
	if not _piloted:
		set_piloted(true)
	if get_command_source() != _pilot_command_source:
		set_command_source(_pilot_command_source)
	_pilot_command_source.set_held_controls(payload)
	_pilot_command_state = {
		"occupant_peer_id": occupant_peer_id,
		"avatar_id": avatar_id,
		"seat_generation": seat_generation,
		"request_sequence": request_sequence,
		"command": payload.duplicate(true),
	}
	_pilot_command_seat_generation = seat_generation
	_pilot_last_request_sequence = request_sequence
	var result := _crew_role_result(true, &"pilot_command_applied")
	result["command"] = payload.duplicate(true)
	result["seat_generation"] = seat_generation
	result["request_sequence"] = request_sequence
	return result


## Binds one already-authorized non-pilot role to the existing moving-interior
## coordinator. The role authority owns the claim; MovingInteriorFrame owns the
## physical registration, so this method creates no second occupancy ledger.
func attach_crew_role_occupant(
	occupant_peer_id: int,
	avatar_id: StringName,
	seat_id: StringName,
	occupant: Node3D,
	options: Dictionary = {}
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var assignment := _crew_role_authority.get_assignment(occupant_peer_id, avatar_id)
	if assignment.is_empty():
		return _crew_role_result(false, &"assignment_not_found")
	if StringName(assignment.get("seat_id", &"")) != seat_id:
		return _crew_role_result(false, &"seat_mismatch")
	if StringName(assignment.get("role", &"")) == CrewRoleGameplayProfileType.ROLE_PILOT:
		return _crew_role_result(false, &"pilot_occupancy_reserved")
	if not is_instance_valid(occupant) or not occupant.is_inside_tree():
		return _crew_role_result(false, &"invalid_occupant")
	if _moving_interior_component == null or not is_instance_valid(_moving_interior_component):
		return _crew_role_result(false, &"moving_interior_unavailable")
	if _moving_interior_component.is_occupant_registered(occupant):
		if not occupant.has_meta(HALYARD_CREW_ROLE_OCCUPANT_META):
			return _crew_role_result(false, &"occupancy_already_owned")
		var existing_metadata := occupant.get_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {}) as Dictionary
		if int(existing_metadata.get("occupant_peer_id", 0)) != occupant_peer_id \
				or StringName(existing_metadata.get("avatar_id", &"")) != avatar_id \
				or StringName(existing_metadata.get("seat_id", &"")) != seat_id:
			return _crew_role_result(false, &"occupancy_identity_mismatch")
		var already := _crew_role_result(true, &"already_registered")
		already["assignment"] = assignment.duplicate(true)
		return already
	var registration_options := options.duplicate(true)
	registration_options["registration_source"] = &"crew_role_seat"
	var registration := _moving_interior_component.register_occupant(occupant, registration_options)
	if not bool(registration.get("registered", false)):
		return registration
	occupant.set_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {
		"occupant_peer_id": occupant_peer_id,
		"avatar_id": avatar_id,
		"seat_id": seat_id,
		"seat_generation": int(assignment.get("seat_generation", 0)),
		"role": StringName(assignment.get("role", &"")),
		"authority": _crew_role_authority,
		"frame": _moving_interior_component,
	})
	var result := _crew_role_result(true, StringName(registration.get("status", &"registered")))
	result["assignment"] = assignment.duplicate(true)
	result["registration"] = registration.duplicate(true)
	refresh_crew_status_display()
	return result


## Releases the physical registration and then the matching server-owned seat.
## A caller that already released the authority claim cannot accidentally clear
## another occupant: the metadata and exact seat/assignment checks fail closed.
func release_crew_role_occupant(
	source_peer_id: int,
	occupant_peer_id: int,
	avatar_id: StringName,
	seat_id: StringName,
	occupant: Node3D,
	request_sequence: int,
	seat_generation: int = 0,
	inherit_velocity: bool = false,
	authority_owner: CrewSeatRoleAuthority = null
) -> Dictionary:
	var owner := authority_owner if authority_owner != null else _crew_role_authority
	if owner == null:
		return _crew_role_result(false, &"authority_unavailable")
	if source_peer_id != int(owner.get_snapshot().get("authority_peer_id", 0)):
		return _crew_role_result(false, &"authority_peer_required")
	if not is_instance_valid(occupant):
		return _crew_role_result(false, &"invalid_occupant")
	var metadata := occupant.get_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {}) as Dictionary
	if int(metadata.get("occupant_peer_id", 0)) != occupant_peer_id \
			or StringName(metadata.get("avatar_id", &"")) != avatar_id \
			or StringName(metadata.get("seat_id", &"")) != seat_id \
			or metadata.get("authority", _crew_role_authority) != owner \
			or (seat_generation > 0 and int(metadata.get("seat_generation", 0)) != seat_generation):
		return _crew_role_result(false, &"occupancy_identity_mismatch")
	var assignment := owner.get_assignment(occupant_peer_id, avatar_id)
	if not assignment.is_empty() and StringName(assignment.get("seat_id", &"")) != seat_id:
		return _crew_role_result(false, &"assignment_not_found")
	var release := {"accepted": true, "status": &"already_released"}
	if not assignment.is_empty():
		release = owner.release(
			source_peer_id, occupant_peer_id, avatar_id, seat_id, request_sequence, seat_generation
		)
	if not bool(release.get("accepted", false)):
		return release
	var unregistration := {"registered": false, "status": &"frame_already_detached"}
	if is_instance_valid(_moving_interior_component) \
			and metadata.get("frame", _moving_interior_component) == _moving_interior_component \
			and _moving_interior_component.is_occupant_registered(occupant):
		unregistration = _moving_interior_component.unregister_occupant(
			occupant, inherit_velocity, &"crew_role_released"
		)
	if bool(metadata.get("weapon_power_started", false)) and not _piloted and owner == _crew_role_authority:
		request_engine_stop()
	occupant.remove_meta(HALYARD_CREW_ROLE_OCCUPANT_META)
	if owner == _crew_role_authority:
		_clear_crew_role_state(occupant_peer_id, avatar_id, &"role_released")
		if seat_id == &"crew_port_01":
			_clear_engineer_status_display_lifecycle()
	var result := release.duplicate(true)
	result["occupancy"] = unregistration.duplicate(true)
	if owner == _crew_role_authority:
		refresh_crew_status_display()
	return result


func _release_tagged_crew_role_occupants(
	occupant_peer_id: int,
	avatar_id: StringName,
	reason: StringName
) -> void:
	if _moving_interior_component == null or not is_instance_valid(_moving_interior_component):
		return
	for occupant in _moving_interior_component.get_registered_occupants():
		if not occupant.has_meta(HALYARD_CREW_ROLE_OCCUPANT_META):
			continue
		var metadata := occupant.get_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {}) as Dictionary
		if int(metadata.get("occupant_peer_id", 0)) != occupant_peer_id \
				or StringName(metadata.get("avatar_id", &"")) != avatar_id:
			continue
		# The network simulation owns the walking body registration beyond this chair.
		if not NetworkRemoteBodySimulation.is_remote_body(occupant):
			_moving_interior_component.unregister_occupant(occupant, false, reason)
		if bool(metadata.get("weapon_power_started", false)) and not _piloted and metadata.get("authority") == _crew_role_authority:
			request_engine_stop()
		occupant.remove_meta(HALYARD_CREW_ROLE_OCCUPANT_META)


## Releases a session assignment through the same authority that owns the claim,
## then lets the ship clear any passenger markers owned by that avatar. Calling
## the authority directly remains safe: the physics cleanup pass observes the
## missing assignment and performs the same detach cleanup.
func release_crew_role(
		source_peer_id: int,
		occupant_peer_id: int,
		avatar_id: StringName,
		seat_id: StringName,
		request_sequence: int,
		seat_generation: int = 0
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var result := _crew_role_authority.release(
		source_peer_id,
		occupant_peer_id,
		avatar_id,
		seat_id,
		request_sequence,
		seat_generation
	)
	if bool(result.get("accepted", false)):
		_clear_crew_role_state(occupant_peer_id, avatar_id, &"role_released")
		if seat_id == &"crew_port_01":
			_clear_engineer_status_display_lifecycle()
		_release_tagged_crew_role_occupants(occupant_peer_id, avatar_id, &"role_released")
		refresh_crew_status_display()
	return result


## Swaps one physical seat through the session authority's atomic handoff
## receipt, then clears only the outgoing avatar's ship-local role state.
func handoff_crew_role(
		source_peer_id: int,
		previous_occupant_peer_id: int,
		previous_avatar_id: StringName,
		seat_id: StringName,
		release_request_sequence: int,
		new_occupant_peer_id: int,
		new_avatar_id: StringName,
		requested_role: StringName,
		claim_request_sequence: int,
		seat_generation: int = 0
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	var result := _crew_role_authority.handoff(
		source_peer_id,
		previous_occupant_peer_id,
		previous_avatar_id,
		seat_id,
		release_request_sequence,
		new_occupant_peer_id,
		new_avatar_id,
		requested_role,
		claim_request_sequence,
		seat_generation
	)
	if bool(result.get("accepted", false)):
		_clear_emergency_pilot_handoff_state()
		_clear_crew_role_state(
			previous_occupant_peer_id,
			previous_avatar_id,
			&"role_handoff"
		)
		_release_tagged_crew_role_occupants(
			previous_occupant_peer_id,
			previous_avatar_id,
			&"role_handoff"
		)
		if seat_id == &"crew_port_01":
			_clear_engineer_status_display_lifecycle()
		refresh_crew_status_display()
	return result


## Explicit emergency command transfer for a disconnected pilot. This is a
## caller-invoked release/claim transaction over the existing authority; it
## never watches for a disconnect or promotes a crew member automatically.
## The admitted non-pilot keeps its MovingInteriorFrame registration while its
## seat assignment changes, so the physical occupant does not blink out of the
## cabin during the authority transition.
func request_emergency_pilot_handoff(
		source_peer_id: int,
		new_occupant_peer_id: int,
		new_avatar_id: StringName,
		new_seat_id: StringName,
		release_request_sequence: int,
		claim_request_sequence: int,
		occupant: Node3D,
		seat_generation: int = 0
) -> Dictionary:
	if _crew_role_authority == null:
		return _crew_role_result(false, &"authority_unavailable")
	if not is_instance_valid(occupant) or not occupant.is_inside_tree():
		return _crew_role_result(false, &"invalid_occupant")
	var assignment := _crew_role_authority.get_assignment(new_occupant_peer_id, new_avatar_id)
	if assignment.is_empty():
		return _crew_role_result(false, &"assignment_not_found")
	if StringName(assignment.get("seat_id", &"")) != new_seat_id:
		return _crew_role_result(false, &"seat_mismatch")
	if StringName(assignment.get("role", &"")) == CrewRoleGameplayProfileType.ROLE_PILOT:
		return _crew_role_result(false, &"pilot_assignment_already_present")
	if release_request_sequence < 0 or claim_request_sequence <= release_request_sequence:
		return _crew_role_result(false, &"invalid_handoff_sequence")
	var last_intent := _crew_role_authority.get_last_intent(new_occupant_peer_id, new_avatar_id)
	if not last_intent.is_empty() \
			and claim_request_sequence <= int(last_intent.get("request_sequence", -1)):
		return _crew_role_result(false, &"stale_request_sequence")
	if _moving_interior_component == null \
			or not _moving_interior_component.is_occupant_registered(occupant):
		return _crew_role_result(false, &"occupancy_not_registered")
	var metadata := occupant.get_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {}) as Dictionary
	if int(metadata.get("occupant_peer_id", 0)) != new_occupant_peer_id \
			or StringName(metadata.get("avatar_id", &"")) != new_avatar_id \
			or StringName(metadata.get("seat_id", &"")) != new_seat_id:
		return _crew_role_result(false, &"occupancy_identity_mismatch")
	var authority_snapshot := _crew_role_authority.get_snapshot()
	for assignment_variant in authority_snapshot.get("assignments", []) as Array:
		var live_assignment := assignment_variant as Dictionary
		if StringName(live_assignment.get("role", &"")) == CrewRoleGameplayProfileType.ROLE_PILOT:
			return _crew_role_result(false, &"pilot_assignment_still_present")
	var pilot_seat_found := false
	var pilot_seat_occupied := false
	for seat_variant in authority_snapshot.get("seats", []) as Array:
		var seat := seat_variant as Dictionary
		if StringName(seat.get("seat_id", &"")) != &"pilot_station":
			continue
		pilot_seat_found = true
		if int(seat.get("seat_generation", 0)) != int(assignment.get("seat_generation", 0)) \
				and seat_generation > 0:
			return _crew_role_result(false, &"stale_seat_generation")
		break
	if not pilot_seat_found:
		return _crew_role_result(false, &"pilot_seat_unavailable")
	for assignment_variant in authority_snapshot.get("assignments", []) as Array:
		var live_assignment := assignment_variant as Dictionary
		if StringName(live_assignment.get("seat_id", &"")) == &"pilot_station":
			pilot_seat_occupied = true
			break
	if pilot_seat_occupied:
		return _crew_role_result(false, &"pilot_seat_occupied")
	# A released pilot may still have one physics tick of held state. Neutralize
	# it before the explicit replacement can submit a fresh command sequence.
	_clear_pilot_command(&"emergency_handoff")
	var release := _crew_role_authority.release(
		source_peer_id,
		new_occupant_peer_id,
		new_avatar_id,
		new_seat_id,
		release_request_sequence,
		seat_generation
	)
	if not bool(release.get("accepted", false)):
		return release
	var claim := _crew_role_authority.claim(
		source_peer_id,
		new_occupant_peer_id,
		new_avatar_id,
		&"pilot_station",
		CrewRoleGameplayProfileType.ROLE_PILOT,
		claim_request_sequence
	)
	if not bool(claim.get("accepted", false)):
		return claim
	var pilot_assignment := claim.get("assignment", {}) as Dictionary
	_clear_crew_role_state(new_occupant_peer_id, new_avatar_id, &"emergency_handoff")
	if StringName(assignment.get("role", &"")) == CrewRoleGameplayProfileType.ROLE_ENGINEER:
		_clear_engineer_status_display_lifecycle()
	_emergency_pilot_handoff_state = {
		"status": &"completed",
		"previous_role": StringName(assignment.get("role", &"")),
		"new_role": CrewRoleGameplayProfileType.ROLE_PILOT,
		"previous_seat_generation": int(assignment.get("seat_generation", 0)),
		"new_seat_generation": int(pilot_assignment.get("seat_generation", 0)),
		"release_request_sequence": release_request_sequence,
		"claim_request_sequence": claim_request_sequence,
		"occupant_peer_id": new_occupant_peer_id,
		"avatar_id": new_avatar_id,
		"neutral_command_confirmed": _pilot_command_state.is_empty() and not _piloted,
	}
	occupant.set_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {
		"occupant_peer_id": new_occupant_peer_id,
		"avatar_id": new_avatar_id,
		"seat_id": &"pilot_station",
		"seat_generation": int(pilot_assignment.get("seat_generation", 0)),
		"role": CrewRoleGameplayProfileType.ROLE_PILOT,
	})
	var result := claim.duplicate(true)
	result["status"] = &"emergency_pilot_handoff"
	result["released_assignment"] = release.get("assignment", {}).duplicate(true)
	result["occupancy_preserved"] = true
	result["pilot_assignment"] = pilot_assignment.duplicate(true)
	refresh_crew_status_display()
	return result


func get_passenger_ping_markers() -> Array[Dictionary]:
	var markers: Array[Dictionary] = []
	for marker_variant in _passenger_ping_markers.values():
		markers.append((marker_variant as Dictionary).duplicate(true))
	markers.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("marker_id", "")) < str(right.get("marker_id", ""))
	)
	return markers


## The fallback loadmaster station is a real passenger seat in the Halyard's
## authored cabin. It is intentionally not a second seat ledger or a cargo
## transfer terminal.
func get_loadmaster_station_anchor() -> Marker3D:
	for anchor in _crew_seat_anchors:
		if StringName(anchor.get_meta("seat_id", &"")) == LOADMASTER_STATION_SEAT_ID:
			return anchor
	return null


## The ordinary local passenger flow uses the same authored chair and poses.
func get_passenger_station_role_contract() -> Dictionary:
	var anchor := get_loadmaster_station_anchor()
	if not is_instance_valid(anchor):
		return {}
	var approach := global_transform * Transform3D(
		Basis(Vector3.UP, PI / 2.0), Vector3(0.0, 0.52, to_local(anchor.global_position).z)
	)
	return {
		"vessel_id": get_ship_id(), "seat_id": LOADMASTER_STATION_SEAT_ID,
		"role": &"passenger", "seat": anchor, "frame": _moving_interior_component,
		"entry_transform": approach, "exit_transform": approach,
	}


## The roster's engineer uses the existing middle port cabin chair.
func get_engineer_seat_anchor() -> Marker3D:
	for anchor in _crew_seat_anchors:
		if StringName(anchor.get_meta("seat_id", &"")) == ENGINEER_SEAT_ID:
			return anchor
	return null


func get_engineer_station_role_contract() -> Dictionary:
	var anchor := get_engineer_seat_anchor()
	if not is_instance_valid(anchor):
		return {}
	var approach := global_transform * Transform3D(
		Basis(Vector3.UP, PI / 2.0), Vector3(0.0, 0.52, to_local(anchor.global_position).z)
	)
	return {
		"vessel_id": get_ship_id(), "seat_id": ENGINEER_SEAT_ID,
		"role": &"engineer", "role_label": "Engineer", "seat": anchor,
		"frame": _moving_interior_component,
		"entry_transform": approach, "exit_transform": approach,
	}


func get_engineer_gameplay_state() -> Dictionary:
	var repair := get_engineer_repair_state()
	return {
		"schema_version": 1, "authority_attached": _crew_role_authority != null,
		"crew_status": _get_network_crew_status_presentation(),
		"component_generation": _engineer_component_generation,
		"selection": _engineer_component_selection.duplicate(true), "repair": repair,
		"repair_ready": not is_destroyed() and _landed and not _landing_active
			and not _engineer_component_selection.is_empty()
			and bool(repair.get("cooldown_ready", false)) and bool(repair.get("resource_ready", false))
			and not bool(repair.get("active", false)),
	}


## Only the facts consumed by the physical panel cross the existing engineer
## view. Actor identities, capabilities, target selection and role authority
## remain with the host's gameplay snapshot and never enter this presentation.
func _get_network_crew_status_presentation() -> Dictionary:
	var crew := get_crew_role_gameplay_snapshot()
	var occupancy := crew.get("role_occupancy", {}) as Dictionary
	var role_occupancy := {}
	for role in HalyardCrewStatusDisplayType.ROLE_ORDER:
		role_occupancy[role] = [] if (occupancy.get(role, []) as Array).is_empty() else [{}]
	var departure := crew.get("departure_readiness", {}) as Dictionary
	var routing := crew.get("power_routing", {}) as Dictionary
	var engineer := routing.get("engineer", {}) as Dictionary
	var handoff := crew.get("emergency_pilot_handoff", {}) as Dictionary
	var handoff_view := {}
	if not handoff.is_empty():
		for field in ["previous_role", "new_role", "ready", "neutral_command_confirmed"]:
			handoff_view[field] = handoff.get(field)
	return {
		"authority_attached": bool(crew.get("authority_attached", false)),
		"role_occupancy": role_occupancy,
		"departure_readiness": {
			"pilot_present": bool(departure.get("pilot_present", false)),
			"ready": bool(departure.get("ready", false)),
			"optional_crew_count": int(departure.get("optional_crew_count", 0)),
		},
		"power_routing": {"engineer": {"channel": engineer.get("channel", &"none")}},
		"emergency_pilot_handoff": handoff_view,
	}.duplicate(true)


## The existing co-pilot chair is the roster's defensive gunner station.
func get_gunner_station_anchor() -> Marker3D:
	return _co_pilot_station_anchor


func get_gunner_station_role_contract() -> Dictionary:
	if not is_instance_valid(_co_pilot_station_anchor):
		return {}
	var approach := global_transform * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(0.0, 0.52, -10.80))
	return {
		"vessel_id": get_ship_id(), "seat_id": &"co_pilot_station", "role": &"gunner",
		"seat": _co_pilot_station_anchor, "frame": _moving_interior_component,
		"entry_transform": approach, "exit_transform": approach,
	}


func get_gunner_gameplay_state() -> Dictionary:
	return {"target_generation": _gunner_target_generation,
		"target_selection": _gunner_target_selection.duplicate(true),
		"last_fire": _gunner_last_fire.duplicate(true), "cooldown_remaining": _weapon_timer}


## Returns only caller-owned manifest/readiness evidence. Inventory, reward,
## cargo movement, and berth authority remain outside this role.
func get_loadmaster_manifest_snapshot() -> Dictionary:
	return {
		"schema_version": 1,
		"station_seat_id": LOADMASTER_STATION_SEAT_ID,
		"station_present": is_instance_valid(get_loadmaster_station_anchor()),
		"manifest_generation": _loadmaster_manifest_generation,
		"receipt": _loadmaster_manifest_receipt.duplicate(true),
		"cargo_transfer_authority": false,
		"inventory_mutation_authority": false,
		"reward_authority": false,
		"helm_authority": false,
	}.duplicate(true)


## Detached occupancy/gameplay view for downstream network and HUD consumers.
## The authority remains the owner of claims and generations; this method only
## copies its current assignments and Halyard-local role receipts. It returns
## no Nodes, authority objects, or mutable ship-owned dictionaries.
func get_crew_role_gameplay_snapshot() -> Dictionary:
	var role_occupancy := {}
	for role in CrewRoleGameplayProfileType.ROLES:
		role_occupancy[role] = []
	var snapshot := {
		"schema_version": CREW_ROLE_GAMEPLAY_SNAPSHOT_SCHEMA_VERSION,
		"authority_attached": _crew_role_authority != null,
		"authority_event_sequence": -1,
		"occupants": [],
		"role_occupancy": role_occupancy,
		"selected_targets": {"gunner": {}, "engineer": {}},
		"active_markers": [],
		"loadmaster_manifest": get_loadmaster_manifest_snapshot(),
		"engineer_repair": get_engineer_repair_state(),
		"power_routing": {
			"engineer": {},
			"effective_outputs": {
				"mobility_multiplier": 1.0,
				"fire_multiplier": 1.0,
				"targeting_multiplier": 1.0,
			},
		},
		"departure_readiness": {
			"pilot_required": true,
			"pilot_present": false,
			"pilot_seat_generation": 0,
			"ready": false,
			"optional_crew_count": 0,
			"optional_roles": {
				CrewRoleGameplayProfileType.ROLE_GUNNER: {"occupied": false, "seat_generation": 0},
				CrewRoleGameplayProfileType.ROLE_ENGINEER: {"occupied": false, "seat_generation": 0},
				CrewRoleGameplayProfileType.ROLE_PASSENGER: {"occupied": false, "seat_generation": 0},
			},
			"authority_event_sequence": -1,
		},
		"emergency_pilot_handoff": {},
	}
	if _crew_role_authority == null:
		return snapshot
	var authority_snapshot := _crew_role_authority.get_snapshot()
	snapshot["authority_event_sequence"] = int(authority_snapshot.get("event_sequence", -1))
	(snapshot["departure_readiness"] as Dictionary)["authority_event_sequence"] = int(
		authority_snapshot.get("event_sequence", -1)
	)
	var live_assignments: Array = authority_snapshot.get("assignments", []) as Array
	var live_actors := {}
	var departure_readiness := snapshot["departure_readiness"] as Dictionary
	var optional_roles := departure_readiness["optional_roles"] as Dictionary
	for assignment_variant in live_assignments:
		if not assignment_variant is Dictionary:
			continue
		var assignment := assignment_variant as Dictionary
		var role := StringName(assignment.get("role", &""))
		if not role_occupancy.has(role):
			continue
		var occupant_peer_id := int(assignment.get("occupant_peer_id", 0))
		var avatar_id := StringName(assignment.get("avatar_id", &""))
		var actor_key := _crew_role_actor_key_from_values(occupant_peer_id, avatar_id)
		live_actors[actor_key] = {"role": role, "assignment": assignment}
		var seat_generation := int(assignment.get("seat_generation", 0))
		if role == CrewRoleGameplayProfileType.ROLE_PILOT:
			departure_readiness["pilot_present"] = true
			departure_readiness["pilot_seat_generation"] = seat_generation
		elif optional_roles.has(role):
			var optional_role := optional_roles[role] as Dictionary
			optional_role["occupied"] = true
			optional_role["seat_generation"] = seat_generation
			optional_role["occupant_peer_id"] = occupant_peer_id
			optional_role["avatar_id"] = avatar_id
		var cooldown_remaining := 0.0
		if role == CrewRoleGameplayProfileType.ROLE_GUNNER:
			cooldown_remaining = maxf(0.0, float(_gunner_role_cooldowns.get(actor_key, 0.0)))
		elif role == CrewRoleGameplayProfileType.ROLE_ENGINEER \
				and _engineer_repair_actor_id == _engineer_repair_actor_id_for(
					occupant_peer_id, avatar_id
				) \
				and _engineer_repair_authority != null:
			cooldown_remaining = _engineer_repair_authority.get_cooldown_remaining()
		elif role == CrewRoleGameplayProfileType.ROLE_PASSENGER:
			cooldown_remaining = maxf(0.0, float(_passenger_ping_cooldowns.get(actor_key, 0.0)))
		var occupant := {
			"occupant_peer_id": occupant_peer_id,
			"avatar_id": avatar_id,
			"seat_id": StringName(assignment.get("seat_id", &"")),
			"role": role,
			"seat_generation": int(assignment.get("seat_generation", 0)),
			"capabilities": (assignment.get("capabilities", []) as Array).duplicate(true),
			"cooldown_remaining": cooldown_remaining,
			"cooldown_ready": cooldown_remaining <= 0.0,
			"selected_target": {},
			"active_marker": {},
		}
		if role == CrewRoleGameplayProfileType.ROLE_GUNNER \
				and _crew_role_state_matches_actor(_gunner_target_selection, occupant_peer_id, avatar_id):
			occupant["selected_target"] = _gunner_target_selection.duplicate(true)
			(snapshot["selected_targets"] as Dictionary)["gunner"] = _gunner_target_selection.duplicate(true)
		elif role == CrewRoleGameplayProfileType.ROLE_ENGINEER \
				and _crew_role_state_matches_actor(_engineer_component_selection, occupant_peer_id, avatar_id):
			occupant["selected_target"] = _engineer_component_selection.duplicate(true)
			(snapshot["selected_targets"] as Dictionary)["engineer"] = _engineer_component_selection.duplicate(true)
		elif role == CrewRoleGameplayProfileType.ROLE_PASSENGER \
				and _crew_role_state_matches_actor(_passenger_ping_markers.get(actor_key, {}), occupant_peer_id, avatar_id):
			occupant["active_marker"] = (_passenger_ping_markers[actor_key] as Dictionary).duplicate(true)
			(snapshot["active_markers"] as Array).append(occupant["active_marker"])
		if _crew_role_state_matches_actor(_loadmaster_manifest_receipt, occupant_peer_id, avatar_id):
			occupant["loadmaster_manifest"] = _loadmaster_manifest_receipt.duplicate(true)
		var detached_occupant := occupant.duplicate(true)
		(snapshot["occupants"] as Array).append(detached_occupant)
		(role_occupancy[role] as Array).append(occupant.duplicate(true))
	var selected_targets := snapshot["selected_targets"] as Dictionary
	for target_role in [&"gunner", &"engineer"]:
		var selection := selected_targets[target_role] as Dictionary
		if selection.is_empty():
			continue
		var selection_key := _crew_role_actor_key_from_values(
			int(selection.get("occupant_peer_id", 0)),
			StringName(selection.get("avatar_id", &""))
		)
		var live_actor := live_actors.get(selection_key, {}) as Dictionary
		var expected_role := CrewRoleGameplayProfileType.ROLE_GUNNER if target_role == &"gunner" else CrewRoleGameplayProfileType.ROLE_ENGINEER
		if live_actor.is_empty() or StringName(live_actor.get("role", &"")) != expected_role:
			selected_targets[target_role] = {}
	var route_view := {}
	var route_modifiers := get_operational_modifiers()
	var engineer_selection := selected_targets.get("engineer", {}) as Dictionary
	if not engineer_selection.is_empty():
		route_view = {
			"component_id": StringName(engineer_selection.get("component_id", &"")),
			"component_generation": int(engineer_selection.get("component_generation", 0)),
			"channel": StringName(engineer_selection.get("power_route", &"none")),
			"bonus": float(engineer_selection.get("power_route_bonus", 0.0)),
		}.duplicate(true)
	else:
		# A detached or handed-off selection must never leave routed output in the
		# detached consumer view, even if authority cleanup is mid-frame.
		route_modifiers = super.get_operational_modifiers()
	var effective_outputs := {
		"mobility_multiplier": clampf(float(route_modifiers.get("mobility_multiplier", 1.0)), 0.0, 1.0),
		"fire_multiplier": clampf(float(route_modifiers.get("fire_multiplier", 1.0)), 0.0, 1.0),
		"targeting_multiplier": clampf(float(route_modifiers.get("targeting_multiplier", 1.0)), 0.0, 1.0),
	}
	(snapshot["power_routing"] as Dictionary)["engineer"] = route_view
	(snapshot["power_routing"] as Dictionary)["effective_outputs"] = effective_outputs
	var optional_crew_count := 0
	for optional_role_variant in optional_roles.values():
		if bool((optional_role_variant as Dictionary).get("occupied", false)):
			optional_crew_count += 1
	departure_readiness["optional_crew_count"] = optional_crew_count
	departure_readiness["ready"] = bool(departure_readiness.get("pilot_present", false))
	var handoff_snapshot := {}
	if not _emergency_pilot_handoff_state.is_empty():
		var handoff_assignment := _crew_role_authority.get_assignment(
			int(_emergency_pilot_handoff_state.get("occupant_peer_id", 0)),
			StringName(_emergency_pilot_handoff_state.get("avatar_id", &""))
		)
		if StringName(handoff_assignment.get("role", &"")) == CrewRoleGameplayProfileType.ROLE_PILOT:
			handoff_snapshot = {
				"status": _emergency_pilot_handoff_state.get("status", &"completed"),
				"previous_role": _emergency_pilot_handoff_state.get("previous_role", &""),
				"new_role": _emergency_pilot_handoff_state.get("new_role", &"pilot"),
				"previous_seat_generation": int(_emergency_pilot_handoff_state.get("previous_seat_generation", 0)),
				"new_seat_generation": int(_emergency_pilot_handoff_state.get("new_seat_generation", 0)),
				"release_request_sequence": int(_emergency_pilot_handoff_state.get("release_request_sequence", -1)),
				"claim_request_sequence": int(_emergency_pilot_handoff_state.get("claim_request_sequence", -1)),
				"authority_event_sequence": int(authority_snapshot.get("event_sequence", -1)),
				"ready": bool(departure_readiness.get("ready", false)),
				"neutral_command_confirmed": bool(_emergency_pilot_handoff_state.get("neutral_command_confirmed", false))
					and _pilot_command_state.is_empty()
					and not _piloted,
			}.duplicate(true)
	snapshot["emergency_pilot_handoff"] = handoff_snapshot
	(snapshot["occupants"] as Array).sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("seat_id", "")) < str(right.get("seat_id", ""))
	)
	(snapshot["active_markers"] as Array).sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return str(left.get("marker_id", "")) < str(right.get("marker_id", ""))
	)
	return snapshot.duplicate(true)


## Halyard-local power routing derived from the authoritative engineer
## selection. The component-damage owner still decides the base modifier; this
## route only gives an admitted engineer receipt a bounded priority on the
## matching live ship channel; a nominal channel naturally caps at 1.0.
func get_operational_modifiers() -> Dictionary:
	var modifiers := super.get_operational_modifiers()
	if modifiers.is_empty() or _engineer_component_selection.is_empty():
		return modifiers
	var route := StringName(_engineer_component_selection.get("power_route", &""))
	if route.is_empty() or route == &"none":
		return modifiers
	var base_value := clampf(float(modifiers.get(route, 1.0)), 0.0, 1.0)
	if base_value <= 0.0:
		return modifiers
	modifiers[route] = minf(base_value + ENGINEER_POWER_ROUTE_BONUS, 1.0)
	modifiers["engineer_power_route"] = {
		"component_id": StringName(_engineer_component_selection.get("component_id", &"")),
		"component_generation": int(_engineer_component_selection.get("component_generation", 0)),
		"channel": route,
		"bonus": ENGINEER_POWER_ROUTE_BONUS,
	}.duplicate(true)
	return modifiers


## Hands one admitted gunner receipt to HeroShip's existing weapon request
## seam. `_fire_weapon()` only emits `projectile_fired`; GameFlow's registered
## live combat authority remains responsible for source faction, weapon profile,
## target resolution, and damage. This method never mutates damage state.
func _consume_gunner_fire_intent(intent: Dictionary) -> Dictionary:
	var payload := intent.get("payload", {}) as Dictionary
	var weapon_id := StringName(payload.get("weapon_id", &""))
	var target_id := StringName(payload.get("target_id", &""))
	var actor_key := _crew_role_actor_key(intent)
	var target_generation := int(payload.get("target_generation", 0))
	if weapon_id != HALYARD_CREW_WEAPON_ID:
		return _crew_role_result(false, &"weapon_not_authorized")
	if target_generation != _gunner_target_generation:
		return _crew_role_result(false, &"stale_target_generation")
	var selection := _select_gunner_target(intent, target_id, target_generation)
	if not bool(selection.get("accepted", false)):
		return selection
	if not bool(payload.get("trigger", false)):
		return selection
	var telemetry := get_telemetry()
	if bool(telemetry.get("destroyed", false)):
		return _crew_role_result(false, &"ship_destroyed")
	if StringName(telemetry.get("engine_state", &"")) != ENGINE_ONLINE:
		return _crew_role_result(false, &"engine_not_online")
	if bool(telemetry.get("landing_active", false)):
		return _crew_role_result(false, &"weapon_blocked_during_landing")
	if _weapon_timer > 0.0:
		return _crew_role_result(false, &"weapon_cooldown")
	if float(_gunner_role_cooldowns.get(actor_key, 0.0)) > 0.0:
		return _crew_role_result(false, &"role_cooldown")
	var previous_timer := _weapon_timer
	_fire_weapon_with_aim(payload.get("origin", Vector3.INF), payload.get("direction", Vector3.ZERO))
	if _weapon_timer <= previous_timer:
		return _crew_role_result(false, &"weapon_request_rejected")
	var result := _crew_role_result(true, &"weapon_request_emitted")
	result["source_id"] = COMBAT_SOURCE_ID
	result["faction_id"] = HALYARD_CREW_FACTION_ID
	result["weapon_id"] = weapon_id
	result["target_id"] = target_id
	result["target_generation"] = target_generation
	result["selection"] = selection
	result["request_sequence"] = int(intent.get("request_sequence", -1))
	result["cooldown_remaining"] = _weapon_timer
	_gunner_last_fire = result.duplicate(true)
	_gunner_role_cooldowns[actor_key] = weapon_cooldown
	return result


func _select_gunner_target(
	intent: Dictionary,
	target_id: StringName,
	target_generation: int
) -> Dictionary:
	if target_id.is_empty() or str(target_id).length() > 64:
		return _crew_role_result(false, &"invalid_target_identity")
	var actor_key := _crew_role_actor_key(intent)
	var selection := {
		"target_id": target_id,
		"target_generation": target_generation,
		"occupant_peer_id": int(intent.get("occupant_peer_id", 0)),
		"avatar_id": StringName(intent.get("avatar_id", &"")),
		"request_sequence": int(intent.get("request_sequence", -1)),
	}
	_gunner_target_selection = selection
	gunner_target_selected.emit(target_id, target_generation, selection.duplicate(true))
	var result := _crew_role_result(true, &"target_selected")
	result["selection"] = selection.duplicate(true)
	result["actor_key"] = actor_key
	return result


## Passenger pings are ship-local navigation markers, not UI state. The marker
## position comes from the real moving cabin deck marker, while the caller only
## supplies the bounded channel/marker identifiers admitted by the role profile.
func _consume_passenger_ping_intent(intent: Dictionary) -> Dictionary:
	var payload := intent.get("payload", {}) as Dictionary
	var marker_id := StringName(payload.get("marker_id", &""))
	var channel := StringName(payload.get("channel", &""))
	var actor_key := _crew_role_actor_key(intent)
	if float(_passenger_ping_cooldowns.get(actor_key, 0.0)) > 0.0:
		return _crew_role_result(false, &"passenger_ping_cooldown")
	var cabin := get_in_flight_cabin_report()
	var deck_frame: MovingInteriorFrame = cabin.get("frame", null) as MovingInteriorFrame
	if not bool(cabin.get("supported", false)) \
			or not is_instance_valid(_interior_deck_marker) \
			or not is_instance_valid(deck_frame):
		return _crew_role_result(false, &"cabin_unavailable")
	var world_position := _interior_deck_marker.global_position
	if not world_position.is_finite():
		return _crew_role_result(false, &"marker_position_unavailable")
	var occupant_peer_id := int(intent.get("occupant_peer_id", 0))
	var avatar_id := StringName(intent.get("avatar_id", &""))
	if not _passenger_ping_markers.has(actor_key) \
			and _passenger_ping_markers.size() >= MAX_PASSENGER_PING_MARKERS:
		return _crew_role_result(false, &"passenger_ping_limit")
	var marker := {
		"marker_id": marker_id,
		"channel": channel,
		"world_position": world_position,
		"occupant_peer_id": occupant_peer_id,
		"avatar_id": avatar_id,
		"request_sequence": int(intent.get("request_sequence", -1)),
	}
	_passenger_ping_markers[actor_key] = marker
	_passenger_ping_cooldowns[actor_key] = PASSENGER_PING_COOLDOWN_SECONDS
	passenger_cabin_ping_emitted.emit(
		marker_id,
		channel,
		world_position,
		marker.duplicate(true)
	)
	var result := _crew_role_result(true, &"passenger_ping_emitted")
	result["marker"] = marker.duplicate(true)
	result["cooldown_remaining"] = PASSENGER_PING_COOLDOWN_SECONDS
	return result


## Loadmaster support is a receipt-only cabin action. The caller supplies a
## manifest/route/readiness proposal; this ship records it for downstream
## consumers but never transfers inventory, grants reward, or claims helm.
func _consume_loadmaster_manifest_intent(intent: Dictionary) -> Dictionary:
	var assignment_seat_id := StringName(intent.get("seat_id", &""))
	if assignment_seat_id != LOADMASTER_STATION_SEAT_ID:
		return _crew_role_result(false, &"loadmaster_station_required")
	if not is_instance_valid(get_loadmaster_station_anchor()):
		return _crew_role_result(false, &"loadmaster_station_unavailable")
	if is_destroyed():
		return _crew_role_result(false, &"ship_destroyed")
	var payload := intent.get("payload", {}) as Dictionary
	var receipt := {
		"role": CrewRoleGameplayProfileType.ROLE_PASSENGER,
		"seat_id": assignment_seat_id,
		"occupant_peer_id": int(intent.get("occupant_peer_id", 0)),
		"avatar_id": StringName(intent.get("avatar_id", &"")),
		"seat_generation": int(intent.get("seat_generation", 0)),
		"request_sequence": int(intent.get("request_sequence", -1)),
		"manifest_generation": _loadmaster_manifest_generation,
		"manifest_id": StringName(payload.get("manifest_id", &"")),
		"route_id": StringName(payload.get("route_id", &"")),
		"ready": bool(payload.get("ready", false)),
		"cargo_transfer_authority": false,
		"inventory_mutation_authority": false,
		"reward_authority": false,
		"helm_authority": false,
	}.duplicate(true)
	_loadmaster_manifest_receipt = receipt
	loadmaster_manifest_intent_accepted.emit(receipt.duplicate(true))
	var result := _crew_role_result(true, &"loadmaster_manifest_recorded")
	result["receipt"] = receipt.duplicate(true)
	return result


func _consume_engineer_repair_intent(intent: Dictionary) -> Dictionary:
	var payload := intent.get("payload", {}) as Dictionary
	var system_id := StringName(payload.get("system_id", &""))
	var requested_repair := float(payload.get("repair", 0.0))
	var system_generation := int(payload.get("system_generation", 0))
	var model := get_component_damage()
	if model == null or not model.is_configured():
		return _crew_role_result(false, &"component_damage_unavailable")
	var telemetry := get_telemetry()
	if bool(telemetry.get("destroyed", false)):
		return _crew_role_result(false, &"ship_destroyed")
	if not bool(telemetry.get("landed", false)) or bool(telemetry.get("landing_active", false)):
		return _crew_role_result(false, &"repair_requires_berthed_ship")
	var report := model.get_component_report()
	var order: Array = report.get("component_order", []) as Array
	if not order.has(system_id):
		return _crew_role_result(false, &"foreign_component")
	if system_generation != _engineer_component_generation:
		return _crew_role_result(false, &"stale_component_generation")
	var before := model.get_component_integrity(system_id)
	if before < 0.0:
		return _crew_role_result(false, &"foreign_component")
	if before >= 1.0:
		return _crew_role_result(false, &"healthy_component")
	if requested_repair <= 0.0:
		return _select_engineer_component(intent, system_id, system_generation)
	var prepared := _prepare_engineer_repair_authority(intent, model)
	if not bool(prepared.get("accepted", false)):
		return prepared
	var repair_request := _engineer_repair_authority.request_repair({
		"actor_id": _engineer_repair_actor_id,
		"target_id": get_ship_id(),
		"component_id": system_id,
		"generation": model.get_ledger_generation(),
		"distance_meters": 0.0,
		"seated": true,
		"resource_id": ENGINEER_REPAIR_RESOURCE_ID,
		"interrupted": false,
		"repair": requested_repair,
	})
	if not bool(repair_request.get("accepted", false)):
		var rejected := _crew_role_result(
			false,
			StringName(repair_request.get("reason", &"repair_not_started"))
		)
		rejected["repair"] = repair_request
		return rejected
	var selection := _select_engineer_component(intent, system_id, system_generation)
	if not bool(selection.get("accepted", false)):
		_engineer_repair_authority.interrupt(&"selection_rejected")
		return selection
	_engineer_repair_elapsed = 0.0
	_set_engineer_repair_state({
		"status": &"repairing",
		"reason": &"",
		"component_id": system_id,
		"component_generation": system_generation,
		"progress": 0.0,
		"token": int(repair_request.get("token", -1)),
		# Retain the authority-issued receipt as presentation evidence. The
		# network projection copies bounded identity fields from this same
		# receipt; it never creates or commits a second repair operation.
		"receipt": repair_request.duplicate(true),
	})
	var result := _crew_role_result(true, &"repair_started")
	result["system_id"] = system_id
	result["integrity_before"] = before
	result["repair"] = repair_request
	result["selection"] = selection
	result["repair_state"] = get_engineer_repair_state()
	return result


func _select_engineer_component(
	intent: Dictionary,
	component_id: StringName,
	component_generation: int
) -> Dictionary:
	var power_route := _engineer_power_route_for_component(component_id)
	var selection := {
		"component_id": component_id,
		"component_generation": component_generation,
		"power_route": power_route,
		"power_route_bonus": ENGINEER_POWER_ROUTE_BONUS if power_route != &"none" else 0.0,
		"occupant_peer_id": int(intent.get("occupant_peer_id", 0)),
		"avatar_id": StringName(intent.get("avatar_id", &"")),
		"request_sequence": int(intent.get("request_sequence", -1)),
	}
	_engineer_component_selection = selection
	engineer_component_selected.emit(
		component_id,
		component_generation,
		selection.duplicate(true)
	)
	engineer_power_route_changed.emit(
		component_id,
		power_route,
		float(selection.get("power_route_bonus", 0.0)),
		selection.duplicate(true)
	)
	var result := _crew_role_result(true, &"component_selected")
	result["selection"] = selection.duplicate(true)
	return result


func _prepare_engineer_repair_authority(
	intent: Dictionary,
	model: ShipComponentDamage
) -> Dictionary:
	var actor_id := _engineer_repair_actor_id_for(
		int(intent.get("occupant_peer_id", 0)),
		StringName(intent.get("avatar_id", &""))
	)
	var ledger_generation := model.get_ledger_generation()
	if _engineer_repair_authority != null \
			and _engineer_repair_authority.get_generation() == ledger_generation:
		if _engineer_repair_actor_id == actor_id:
			return _crew_role_result(true, &"repair_authority_ready")
		if _engineer_repair_authority.has_active_repair():
			_interrupt_engineer_repair(&"repair_actor_changed")
		var rebound := _engineer_repair_authority.rebind_actor(
			actor_id, ledger_generation
		)
		if not bool(rebound.get("accepted", false)):
			var rejected := _crew_role_result(
				false,
				StringName(rebound.get("reason", &"repair_actor_rebind_rejected"))
			)
			rejected["repair"] = rebound.duplicate(true)
			return rejected
		_engineer_repair_actor_id = actor_id
		return _crew_role_result(true, &"repair_authority_rebound")
	if _engineer_repair_authority != null \
			and _engineer_repair_authority.has_active_repair():
		_interrupt_engineer_repair(&"repair_actor_changed")
	_engineer_repair_authority = RepairAuthorityType.new(
		actor_id,
		get_ship_id(),
		ENGINEER_REPAIR_RESOURCE_ID,
		1.0,
		ENGINEER_REPAIR_COOLDOWN_SECONDS,
		1.0,
		ENGINEER_REPAIR_RESOURCE_CAPACITY
	) as RepairAuthority
	_engineer_repair_actor_id = actor_id
	if _engineer_repair_authority == null \
			or not _engineer_repair_authority.is_configuration_valid():
		_reset_engineer_repair_state()
		return _crew_role_result(false, &"repair_authority_unavailable")
	var begun := _engineer_repair_authority.begin_generation(ledger_generation)
	if not bool(begun.get("accepted", false)):
		_reset_engineer_repair_state()
		return _crew_role_result(
			false,
			StringName(begun.get("reason", &"repair_generation_rejected"))
		)
	return _crew_role_result(true, &"repair_authority_ready")


func _advance_engineer_repair(delta: float) -> void:
	if _engineer_repair_authority == null:
		return
	var had_cooldown := _engineer_repair_authority.get_cooldown_remaining() > 0.0
	_engineer_repair_authority.advance(delta)
	if not _engineer_repair_authority.has_active_repair():
		if had_cooldown:
			refresh_crew_status_display()
		return
	var interruption := _engineer_repair_interruption_reason()
	if not interruption.is_empty():
		_interrupt_engineer_repair(interruption)
		return
	_engineer_repair_elapsed = minf(
		_engineer_repair_elapsed + delta,
		ENGINEER_REPAIR_DURATION_SECONDS
	)
	var progress := clampf(
		_engineer_repair_elapsed / ENGINEER_REPAIR_DURATION_SECONDS,
		0.0,
		1.0
	)
	_engineer_repair_state["progress"] = progress
	if progress < 1.0:
		engineer_repair_state_changed.emit(get_engineer_repair_state())
		refresh_crew_status_display()
		return
	var model := get_component_damage()
	var token := int(_engineer_repair_state.get("token", -1))
	var committed := _engineer_repair_authority.commit_component_repair(model, token)
	if not bool(committed.get("accepted", false)):
		var commit_reason := StringName(
			committed.get("reason", &"repair_commit_rejected")
		)
		if commit_reason == &"component_not_damaged":
			_set_engineer_repair_state({
				"status": &"completed",
				"reason": &"berth_repair_completed",
				"component_id": StringName(
					_engineer_repair_state.get("component_id", &"")
				),
				"component_generation": int(
					_engineer_repair_state.get("component_generation", 0)
				),
				"progress": 1.0,
			})
			return
		_set_engineer_repair_state({
			"status": &"interrupted",
			"reason": commit_reason,
			"component_id": StringName(_engineer_repair_state.get("component_id", &"")),
			"component_generation": int(
				_engineer_repair_state.get("component_generation", 0)
			),
			"progress": progress,
		})
		return
	_set_engineer_repair_state({
		"status": &"completed",
		"reason": &"repair_committed",
		"component_id": StringName(_engineer_repair_state.get("component_id", &"")),
		"component_generation": int(_engineer_repair_state.get("component_generation", 0)),
		"progress": 1.0,
		"receipt": committed.duplicate(true),
	})


func _engineer_repair_interruption_reason() -> StringName:
	if is_destroyed():
		return &"ship_destroyed"
	if not _landed or _landing_active:
		return &"left_berth"
	if _engineer_component_selection.is_empty():
		return &"selection_lost"
	if StringName(_engineer_component_selection.get("component_id", &"")) \
			!= StringName(_engineer_repair_state.get("component_id", &"")) \
			or int(_engineer_component_selection.get("component_generation", 0)) \
			!= int(_engineer_repair_state.get("component_generation", 0)):
		return &"selection_changed"
	if _crew_role_authority == null:
		return &"authority_detached"
	var assignment := _crew_role_authority.get_assignment(
		int(_engineer_component_selection.get("occupant_peer_id", 0)),
		StringName(_engineer_component_selection.get("avatar_id", &""))
	)
	if StringName(assignment.get("role", &"")) != CrewRoleGameplayProfileType.ROLE_ENGINEER \
			or StringName(assignment.get("seat_id", &"")) != &"crew_port_01":
		return &"engineer_seat_lost"
	var model := get_component_damage()
	if model == null \
			or model.get_ledger_generation() != _engineer_repair_authority.get_generation():
		return &"component_generation_changed"
	return &""


func _interrupt_engineer_repair(reason: StringName) -> void:
	if _engineer_repair_authority == null \
			or not _engineer_repair_authority.has_active_repair():
		return
	var interruption_receipt := _engineer_repair_authority.interrupt(reason)
	_set_engineer_repair_state({
		"status": &"interrupted",
		"reason": reason,
		"component_id": StringName(_engineer_repair_state.get("component_id", &"")),
		"component_generation": int(_engineer_repair_state.get("component_generation", 0)),
		"progress": float(_engineer_repair_state.get("progress", 0.0)),
		"token": int(_engineer_repair_state.get("token", -1)),
		"receipt": interruption_receipt.duplicate(true),
	})


func _set_engineer_repair_state(state: Dictionary) -> void:
	_engineer_repair_state = state.duplicate(true)
	engineer_repair_state_changed.emit(get_engineer_repair_state())
	refresh_crew_status_display()


func _reset_engineer_repair_state() -> void:
	_engineer_repair_authority = null
	_engineer_repair_actor_id = &""
	_engineer_repair_elapsed = 0.0
	_engineer_repair_state = {
		"status": &"idle",
		"reason": &"",
		"component_id": &"",
		"component_generation": 0,
		"progress": 0.0,
	}


func get_engineer_repair_state() -> Dictionary:
	var snapshot := _engineer_repair_state.duplicate(true)
	var cooldown := (
		_engineer_repair_authority.get_cooldown_remaining()
		if _engineer_repair_authority != null else 0.0
	)
	snapshot["duration_seconds"] = ENGINEER_REPAIR_DURATION_SECONDS
	snapshot["cooldown_seconds"] = ENGINEER_REPAIR_COOLDOWN_SECONDS
	snapshot["cooldown_remaining"] = cooldown
	snapshot["cooldown_ready"] = cooldown <= 0.0
	var resource_units := (
		_engineer_repair_authority.get_resource_units()
		if _engineer_repair_authority != null else ENGINEER_REPAIR_RESOURCE_CAPACITY
	)
	snapshot["resource_id"] = ENGINEER_REPAIR_RESOURCE_ID
	snapshot["resource_capacity"] = ENGINEER_REPAIR_RESOURCE_CAPACITY
	snapshot["resource_units"] = resource_units
	snapshot["resource_ready"] = resource_units > 0
	snapshot["active"] = _engineer_repair_authority != null \
		and _engineer_repair_authority.has_active_repair()
	return snapshot.duplicate(true)


## Restocks this landed craft's existing finite engineer locker without
## resetting component damage, cooldown, role assignment, or ship lifecycle.
func restock_engineer_repair_kits() -> Dictionary:
	var telemetry := get_telemetry()
	if is_destroyed():
		return {"accepted": false, "reason": &"ship_destroyed"}
	if is_piloted():
		return {"accepted": false, "reason": &"pilot_seated"}
	if not bool(telemetry.get("landed", false)) \
			or bool(telemetry.get("landing_active", false)):
		return {"accepted": false, "reason": &"ship_not_landed"}
	if _engineer_repair_authority == null:
		return {
			"accepted": true,
			"reason": &"resource_already_full",
			"ship_id": get_ship_id(),
			"display_name": get_display_name(),
			"resource_id": ENGINEER_REPAIR_RESOURCE_ID,
			"resource_capacity": ENGINEER_REPAIR_RESOURCE_CAPACITY,
			"resource_units": ENGINEER_REPAIR_RESOURCE_CAPACITY,
			"previous_resource_units": ENGINEER_REPAIR_RESOURCE_CAPACITY,
			"units_added": 0,
		}
	var model := get_component_damage()
	if model == null:
		return {"accepted": false, "reason": &"component_authority_unavailable"}
	var result := _engineer_repair_authority.restock_resource(
		ENGINEER_REPAIR_RESOURCE_ID, model.get_ledger_generation()
	)
	result["ship_id"] = get_ship_id()
	result["display_name"] = get_display_name()
	if bool(result.get("accepted", false)) \
			and int(result.get("units_added", 0)) > 0:
		engineer_repair_state_changed.emit(get_engineer_repair_state())
		refresh_crew_status_display()
	return result.duplicate(true)


## Detached authority view consumed by GameFlow's shared repair-network seam.
## The receipt and owner originate in the existing repair/crew authorities;
## callers receive no mutation capability.
func get_engineer_repair_network_snapshot() -> Dictionary:
	var repair := get_engineer_repair_state()
	var owner: Dictionary = {}
	if not _engineer_component_selection.is_empty() \
			and StringName(_engineer_component_selection.get("component_id", &"")) \
			== StringName(repair.get("component_id", &"")) \
			and int(_engineer_component_selection.get("component_generation", 0)) \
			== int(repair.get("component_generation", 0)):
		owner = {
			"occupant_peer_id": int(_engineer_component_selection.get("occupant_peer_id", 0)),
			"avatar_id": StringName(_engineer_component_selection.get("avatar_id", &"")),
			"seat_id": &"crew_port_01",
			"seat_generation": int(_engineer_component_selection.get("seat_generation", 0)),
		}
	return {
		"repair": repair,
		"owner": owner,
		"presentation_only": true,
	}.duplicate(true)


static func _engineer_repair_actor_id_for(
	occupant_peer_id: int,
	_avatar_id: StringName
) -> StringName:
	return StringName("peer_%d" % occupant_peer_id)


func _engineer_power_route_for_component(component_id: StringName) -> StringName:
	match component_id:
		ShipComponentDamage.COMPONENT_ENGINE_BAY:
			return &"mobility_multiplier"
		ShipComponentDamage.COMPONENT_PORT_WING, ShipComponentDamage.COMPONENT_STARBOARD_WING:
			return &"fire_multiplier"
		ShipComponentDamage.COMPONENT_CORE_SYSTEMS:
			return &"targeting_multiplier"
		_:
			return &"none"


static func _crew_role_result(accepted: bool, status: StringName) -> Dictionary:
	return {"accepted": accepted, "status": status}


func get_interior_root() -> Node3D:
	return _walkable_interior


## Registration frame for moving-interior occupant stabilisation.
func get_interior_frame() -> Node3D:
	return self


func get_moving_interior_component() -> MovingInteriorFrame:
	return _moving_interior_component


func get_crew_cabin_root() -> Node3D:
	return _crew_cabin


func get_aft_systems_bay_root() -> Node3D:
	return _aft_systems_bay


func get_interior_access_marker() -> Marker3D:
	return _interior_access_marker


func get_interior_deck_marker() -> Marker3D:
	return _interior_deck_marker


## World-space safe transform beyond the deployed airstair. Deliberately distinct
## from `HeroShip.get_exit_transform()`, which serves the pilot seat.
func get_interior_exit_transform() -> Transform3D:
	if _interior_exit_marker == null:
		return Transform3D(global_basis.orthonormalized(), global_position)
	return _interior_exit_marker.global_transform


func get_interior_bounds() -> AABB:
	return INTERIOR_BOUNDS


## World-space standing pose a pilot arrives at when leaving the seat under way.
func get_cabin_stand_transform() -> Transform3D:
	if _cabin_stand_marker == null:
		return global_transform.translated_local(CABIN_STAND_LOCAL_ORIGIN)
	return Transform3D(
		_cabin_stand_marker.global_basis.orthonormalized(),
		_cabin_stand_marker.global_position
	)


## The second station on the flight deck. It is a real marker on the real deck
## rather than a claim in a report: the multi-crew work that comes later seats a
## second occupant here, and until it does this is where the co-pilot's console,
## seat and harness physically are.
func get_co_pilot_station_anchor() -> Marker3D:
	return _co_pilot_station_anchor


func get_crew_seat_anchors() -> Array[Marker3D]:
	return _crew_seat_anchors.duplicate()


## `modern_interpretation`. The Halyard is a crew carrier, so its pilot may stand
## up and walk it away from a berth — that is the whole point of the class. A
## destroyed or un-instantiated interior withdraws the offer rather than opening
## a hatch onto nothing.
func get_in_flight_cabin_report() -> Dictionary:
	var ready := (
		not is_destroyed()
		and is_instance_valid(_walkable_interior)
		and is_instance_valid(_moving_interior_component)
		and _moving_interior_component.get_moving_frame() == self
	)
	return {
		"supported": ready,
		"status": &"walkable_cabin" if ready else &"interior_unavailable",
		"frame": _moving_interior_component,
		"stand_transform": get_cabin_stand_transform(),
		"local_bounds": CABIN_MOVEMENT_BOUNDS,
	}


func get_interior_occupant_count() -> int:
	return _interior_occupant_count


func get_walkable_interior_report() -> Dictionary:
	return {
		"schema_version": INTERIOR_SCHEMA_VERSION,
		"frame": self,
		"moving_interior_component": _moving_interior_component,
		"root": _walkable_interior,
		"ship_local_bounds": INTERIOR_BOUNDS,
		"access_marker": _interior_access_marker,
		"deck_marker": _interior_deck_marker,
		"exit_transform": get_interior_exit_transform(),
		"crew_cabin": _crew_cabin,
		"aft_systems_bay": _aft_systems_bay,
		"pilot_cockpit": get_pilot_seat_anchor().get_parent() if get_pilot_seat_anchor() != null else null,
		# The three spaces the deck genuinely joins. The port airstair is the
		# boarding station, not a fourth connected space: its pressure door is
		# shut while the craft is parked, and the hull wall behind it is solid
		# collision — which is also what confines a crew member walking the cabin
		# under way to the inside of the hull.
		"connected_spaces": PackedStringArray([
			"flight_deck", "crew_cabin", "aft_systems_bay",
		]),
		"exterior_access": &"port_airstair_hatch",
		"exterior_access_is_walkable": false,
		"passenger_seat_count": _crew_seat_anchors.size(),
		"flight_deck_station_count": 2,
		"detached_interior": false,
		"physical_deck_collision": true,
		"moving_occupant_compensation": _moving_interior_component != null,
		"historically_authenticated_layout": false,
		"content_note": DESIGN_NOTE,
	}


## Typed clearance contract for a berth or landing planner.
func get_berth_clearance_report() -> Dictionary:
	return {
		"schema_version": 1,
		"home_berth_id": get_home_berth_id(),
		"parked_render_bounds": PARKED_RENDER_BOUNDS,
		"flight_collision_bounds": FLIGHT_COLLISION_BOUNDS,
		"airstair_side": &"port",
		"airstair_local_direction": Vector3.LEFT,
		"landing_contact_y": LANDING_CONTACT_Y,
		"deployed_airstair_may_overlap_apron": true,
		"provisional": false,
	}


func get_halyard_evidence_report() -> Dictionary:
	var definition := get_ship_definition()
	return {
		"schema_version": SCHEMA_VERSION,
		"evidence_status": EVIDENCE_STATUS,
		"evidence_scope": EVIDENCE_SCOPE,
		"name_to_model_status": NAME_TO_MODEL_STATUS,
		"authenticated_geometry": false,
		"historical_claim": false,
		"creator_supported": PackedStringArray(),
		"modern_original": PackedStringArray([
			"the Halyard name, which appears in no registered source",
			"silhouette, dimensions, proportions, and colours",
			"crew cabin, flight deck, aft systems bay, airstair and every fixture",
			"two-station flight deck, seat and camera placement, and access side",
			"quad tail-yoke engines, defensive mounts, landing gear",
			"materials, handling, durability, audio profile, and all mechanics",
		]),
		"content_note": DESIGN_NOTE,
		"ship_definition": definition.get_audit_report() if definition != null else {},
	}


## Authored visual roster for the Halyard's two light defensive mounts. Combat
## authority remains entirely with HeroShip and the unchanged muzzle markers;
## this report describes presentation only.
func get_halyard_weapon_visual_report() -> Dictionary:
	var expected_names := PackedStringArray()
	var present_names := PackedStringArray()
	var modern_metadata_matches := true
	for side_name in ["Port", "Starboard"]:
		for suffix in [
			"DefensiveMountBase", "DefensivePulseBarrel", "DefensiveBarrelShroud",
			"DefensiveMuzzleCollar", "DefensiveMuzzleLens",
		]:
			var node_name: String = side_name + suffix
			expected_names.append(node_name)
			var part := _halyard_visual.get_node_or_null(node_name) as MeshInstance3D if _halyard_visual != null else null
			if part == null:
				modern_metadata_matches = false
				continue
			present_names.append(node_name)
			modern_metadata_matches = (
				modern_metadata_matches
				and part.get_meta("evidence_status", &"") == EVIDENCE_STATUS
				and part.get_meta("weapon_role", &"") == &"light_self_defence"
				and bool(part.get_meta("modern_original", false))
			)
	var left_muzzle := get_node_or_null("LeftMuzzle") as Marker3D
	var right_muzzle := get_node_or_null("RightMuzzle") as Marker3D
	return {
		"schema_version": 1,
		"design_status": EVIDENCE_STATUS,
		"historically_authenticated": false,
		"weapon_role": &"light_self_defence",
		"mount_count": 2,
		"visual_parts_per_mount": DEFENSIVE_VISUAL_PARTS_PER_MOUNT,
		"expected_node_names": expected_names,
		"present_node_names": present_names,
		"exact_roster": present_names == expected_names,
		"modern_metadata_matches": modern_metadata_matches,
		"muzzle_markers": [left_muzzle, right_muzzle],
		"authored_muzzle_positions": DEFENSIVE_MUZZLE_POSITIONS.duplicate(),
		"barrel_radius": DEFENSIVE_BARREL_RADIUS,
		"barrel_length": DEFENSIVE_BARREL_LENGTH,
		"shroud_size": DEFENSIVE_SHROUD_SIZE,
		"collar_radius": DEFENSIVE_COLLAR_RADIUS,
		"collar_length": DEFENSIVE_COLLAR_LENGTH,
		"lens_radius": DEFENSIVE_LENS_RADIUS,
	}


func get_halyard_render_allocation_report() -> Dictionary:
	var mesh_nodes := _halyard_visual.find_children("*", "MeshInstance3D", true, false) if _halyard_visual != null else []
	var batch_nodes := _halyard_visual.find_children("*", "MultiMeshInstance3D", true, false) if _halyard_visual != null else []
	var descendant_count := _halyard_visual.find_children("*", "Node", true, false).size() if _halyard_visual != null else 0
	var drawn_copies := 0
	var submissions := 0
	var mesh_resource_ids := {}
	var material_resource_ids := {}
	var multimesh_resource_ids := {}
	for raw_node in mesh_nodes:
		var instance := raw_node as MeshInstance3D
		if instance.mesh == null:
			continue
		drawn_copies += 1
		submissions += instance.mesh.get_surface_count()
		mesh_resource_ids[instance.mesh.get_instance_id()] = true
		if instance.material_override != null:
			material_resource_ids[instance.material_override.get_instance_id()] = true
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

	var expected_buffer := _encode_multimesh_transforms(_spine_rib_transforms)
	var buffer_matches := (
		is_instance_valid(_spine_rib_batch)
		and _spine_rib_batch.multimesh != null
		and _spine_rib_batch.multimesh.buffer == expected_buffer
	)
	var bounds_match := false
	var material_matches := false
	var mesh_matches := false
	if is_instance_valid(_spine_rib_batch) and _spine_rib_batch.multimesh != null:
		var multi := _spine_rib_batch.multimesh
		if multi.mesh != null:
			bounds_match = multi.custom_aabb.is_equal_approx(
				_transformed_mesh_bounds(multi.mesh.get_aabb(), _spine_rib_transforms)
			)
		mesh_matches = multi.mesh == _spine_rib_mesh
		material_matches = _spine_rib_batch.material_override == _halyard_materials.get("hull_shade")
	var exact_counts := (
		descendant_count == RENDER_DESCENDANT_COUNT
		and mesh_nodes.size() == RENDER_MESH_INSTANCE_COUNT
		and batch_nodes.size() == RENDER_MULTIMESH_BATCH_COUNT
		and drawn_copies == RENDER_DRAWN_COPY_COUNT
		and submissions == RENDER_GEOMETRY_SUBMISSION_COUNT
		and mesh_resource_ids.size() == RENDER_UNIQUE_MESH_RESOURCE_COUNT
		and material_resource_ids.size() == RENDER_UNIQUE_MATERIAL_RESOURCE_COUNT
		and multimesh_resource_ids.size() == RENDER_MULTIMESH_BATCH_COUNT
		and _spine_rib_transforms.size() == SPINE_RIB_COPY_COUNT
	)
	return {
		"schema_version": 1,
		"descendant_nodes": descendant_count,
		"mesh_instances": mesh_nodes.size(),
		"multimesh_batches": batch_nodes.size(),
		"multimesh_resources": multimesh_resource_ids.size(),
		"drawn_copies": drawn_copies,
		"geometry_submissions": submissions,
		"unique_mesh_resources": mesh_resource_ids.size(),
		"unique_material_resources": material_resource_ids.size(),
		"spine_rib_copies": _spine_rib_transforms.size(),
		"renderer_buffer_floats": expected_buffer.size(),
		"renderer_buffer_matches_authored": buffer_matches,
		"bounds_match_authored": bounds_match,
		"mesh_resource_matches_authored": mesh_matches,
		"material_resource_matches_authored": material_matches,
		"exact_counts": exact_counts,
		"authored_spine_rib_transforms": _spine_rib_transforms.duplicate(),
	}


func get_halyard_audit_report() -> Dictionary:
	var errors := PackedStringArray()
	var definition := get_ship_definition()
	if definition == null or not definition.is_definition_valid():
		errors.append("valid ShipDefinition is missing")
	elif definition.get_evidence_status_id() != &"new":
		errors.append("Halyard definition must remain a new original design, never a historical claim")
	elif not definition.get_audit_report().get("evidence_references", PackedStringArray()).is_empty():
		errors.append("an original design must carry no evidence references")
	if _halyard_visual == null:
		errors.append("dedicated Halyard visual root is missing")
	if _walkable_interior == null or _crew_cabin == null or _aft_systems_bay == null:
		errors.append("connected crew interior hierarchy is incomplete")
	if _interior_access_marker == null or _interior_deck_marker == null or _interior_exit_marker == null:
		errors.append("interior route markers are incomplete")
	if _cabin_stand_marker == null:
		errors.append("in-flight cabin standing marker is missing")
	elif not CABIN_MOVEMENT_BOUNDS.has_point(CABIN_STAND_LOCAL_ORIGIN):
		errors.append("in-flight cabin standing pose falls outside the confined cabin envelope")
	if _co_pilot_station_anchor == null:
		errors.append("second flight-deck crew station is missing")
	if _moving_interior_component == null or _moving_interior_component.get_moving_frame() != self:
		errors.append("typed moving-interior component is not configured against the ship frame")
	if _crew_seat_anchors.size() < 6:
		errors.append("crew cabin requires at least six seat anchors")
	if _engine_plumes.size() != 4:
		errors.append("tail yoke requires exactly four engine plumes")
	var weapons := get_halyard_weapon_visual_report()
	if not bool(weapons.exact_roster):
		errors.append("Halyard defensive weapon visual roster drifted")
	if not bool(weapons.modern_metadata_matches):
		errors.append("Halyard defensive mounts lost their modern light-self-defence metadata")
	var render := get_halyard_render_allocation_report()
	if not bool(render.exact_counts):
		errors.append("Halyard render allocations drifted from the frozen component-local roster")
	if not bool(render.renderer_buffer_matches_authored):
		errors.append("Halyard dorsal spine renderer buffer drifted from its authored transforms")
	if not bool(render.bounds_match_authored):
		errors.append("Halyard dorsal spine culling bounds drifted from its authored copies")
	if not bool(render.mesh_resource_matches_authored) or not bool(render.material_resource_matches_authored):
		errors.append("Halyard dorsal spine mesh or material identity drifted")
	return {
		"schema_version": SCHEMA_VERSION,
		"valid": errors.is_empty(),
		"errors": errors,
		"evidence_status": EVIDENCE_STATUS,
		"combat_source_id": COMBAT_SOURCE_ID,
		"crew_seat_count": _crew_seat_anchors.size(),
		"flight_deck_station_count": 2,
		"engine_count": _engine_plumes.size(),
		"content_note": DESIGN_NOTE,
	}


# ----------------------------------------------------------------- build ----


func _build_halyard_variant(_controller: HeroShip) -> bool:
	var inherited_visual := get_variant_visual_root()
	if inherited_visual == null:
		return false
	# Keep the common cockpit objects and the controller's private references to
	# them intact, but move the whole cabin onto the transport's flight deck.
	var cockpit := inherited_visual.get_node_or_null("CockpitInterior") as Node3D
	var canopy := inherited_visual.get_node_or_null("CanopyHinge") as Node3D
	var hinge_bar := inherited_visual.get_node_or_null("CanopyHingeBar") as Node3D
	var hinge_mounts := inherited_visual.find_children("*CanopyHingeMount", "Node3D", false, false)
	for preserved in [cockpit, canopy, hinge_bar]:
		if preserved != null:
			preserved.reparent(self, true)
	for mount in hinge_mounts:
		(mount as Node3D).reparent(self, true)
	if inherited_visual.get_parent() != null:
		inherited_visual.get_parent().remove_child(inherited_visual)
	inherited_visual.queue_free()

	_halyard_visual = Node3D.new()
	_halyard_visual.name = "HalyardTransportVisual"
	_halyard_visual.set_meta("geometry_status", EVIDENCE_STATUS)
	_halyard_visual.set_meta("authenticated_historical_silhouette", false)
	_halyard_visual.set_meta("content_note", DESIGN_NOTE)
	add_child(_halyard_visual)
	for preserved in [cockpit, canopy, hinge_bar]:
		if preserved != null:
			preserved.reparent(_halyard_visual, true)
	for mount in hinge_mounts:
		(mount as Node3D).reparent(_halyard_visual, true)

	_create_halyard_materials()
	_relocate_and_restyle_cockpit(cockpit, canopy, hinge_bar, hinge_mounts)
	_build_pressure_hull()
	_build_bow_docking_arch()
	_build_flank_detail()
	_build_connected_interior()
	_build_propulsion_and_gear()
	_build_fitted_transport_details()
	_fitout_surface_cache.clear()
	_build_hull_markings()
	_configure_interior_furnishing_ranges()
	_replace_collision_and_markers()
	_bind_optional_interior_frame()
	if not replace_variant_visual_root(_halyard_visual):
		return false
	_build_halyard_whole_lod()
	return true


func _build_halyard_whole_lod() -> void:
	_whole_lod_far_root = Node3D.new()
	_whole_lod_far_root.name = "HalyardFarExterior"
	_whole_lod_far_root.visible = false
	add_child(_whole_lod_far_root)
	_halyard_visual.visibility_changed.connect(_sync_halyard_far_transform_visibility)
	# Retain the shaped pressure envelope, hatch aperture and unmistakable open
	# arch. These low-cost macroforms share immutable close mesh/material stock;
	# costly service fittings, nozzle rings and window seals remain close only.
	var macroforms: Array[String] = [
		"HullCore", "PressureBodyShoulders", "HullCrown", "HullBelly", "HullKeel",
		"PortNoseCheek", "StarboardNoseCheek", "PortNoseCapCheek", "StarboardNoseCapCheek",
		"PortFlightDeckQuarterlight", "StarboardFlightDeckQuarterlight", "NoseRoof",
		"NoseBelly", "NoseCapRoof", "NoseCapBelly", "FlightDeckGlazing",
		"GlazingCentrePost", "FlightDeckPressureFrame", "AftHull", "AftPressureCap",
		"DorsalServiceSpine", "BowDockingArchSegment01", "BowDockingArchSegment03",
		"BowDockingArchShadeBatch", "BowDockingArchStrut00", "BowDockingArchStrut01",
		"BowDockingTargetPlate", "TailYoke", "TailYokeCap", "TailYokeBand",
		"PortYokePylon", "StarboardYokePylon", "PortYokeBrace", "StarboardYokeBrace",
		"PortYokeTipFairing", "StarboardYokeTipFairing", "PortWindowFrame", "StarboardWindowFrame",
		"PortWindowSill", "StarboardWindowSill", "PortIdentificationBand", "StarboardIdentificationBand",
		"AirstairTreadBatch", "AirstairNosingBatch", "AirstairStringer", "AirstairHatchSurround",
		"PortNavLight", "StarboardNavLight", "PortForwardNavLight", "StarboardForwardNavLight",
	]
	for node_name: String in macroforms:
		var original: GeometryInstance3D = _halyard_visual.get_node(NodePath(node_name)) as GeometryInstance3D
		var proxy: GeometryInstance3D = original.duplicate() as GeometryInstance3D
		_whole_lod_far_root.add_child(proxy)
	# Box panes keep the twenty separated luminous windows instead of flattening
	# the craft's signature into an unbroken emissive stripe.
	for node_name: String in ["CabinWindowPaneBatch", "CabinWindowGlowBatch"]:
		var original: MultiMeshInstance3D = _halyard_visual.get_node(NodePath(node_name)) as MultiMeshInstance3D
		var proxy: MultiMeshInstance3D = original.duplicate() as MultiMeshInstance3D
		var stock: BoxMesh = BoxMesh.new()
		stock.size = original.multimesh.mesh.get_aabb().size
		proxy.multimesh = original.multimesh.duplicate() as MultiMesh
		proxy.multimesh.mesh = stock
		_whole_lod_far_root.add_child(proxy)
	for engine_index: int in 4:
		var engine_x: float = [-3.75, -1.45, 1.45, 3.75][engine_index]
		_manufactured_loft(_whole_lod_far_root, "Engine%02dHousing" % engine_index,
			Vector3(engine_x, 1.55, 0.0), PackedVector3Array([
				Vector3(0.50, 0.50, 10.70), Vector3(0.83, 0.83, 11.76),
				Vector3(0.80, 0.80, 13.28)]), _halyard_materials.hull_shade, 8, 0.86)
	for side: float in [-1.0, 1.0]:
		for leg_z: float in [-5.20, 4.80]:
			var prefix: String = ("Port" if side < 0.0 else "Starboard") + ("Forward" if leg_z < 0.0 else "Aft")
			_lod_box(prefix + "GearStrut", Vector3(side * 1.95, -0.37, leg_z),
				Vector3(0.32, 0.88, 0.32), _halyard_materials.dark)
			_lod_box(prefix + "GearFoot", Vector3(side * 2.08, -0.98, leg_z),
				Vector3(1.20, 0.20, 1.65), _halyard_materials.structure)
		# The shared firing effects/muzzles stay untouched; retain the two small
		# roof mounts as low-poly solids at their original locations.
		_lod_box(("Port" if side < 0.0 else "Starboard") + "DefensiveMount",
			Vector3(side * 1.75, 4.12, -6.30), Vector3(0.68, 0.28, 0.68), _halyard_materials.structure)
		_lod_box(("Port" if side < 0.0 else "Starboard") + "DefensiveBarrel",
			Vector3(side * 1.75, 4.24, -7.05), Vector3(0.20, 0.20, DEFENSIVE_BARREL_LENGTH), _halyard_materials.dark)
	_consolidate_halyard_fitout()
	for raw: Node in _halyard_visual.find_children("*", "GeometryInstance3D", true, false):
		var geometry: GeometryInstance3D = raw as GeometryInstance3D
		if _is_halyard_shared_exterior(geometry):
			_whole_lod_shared_geometry.append(geometry)
		else:
			_whole_lod_close_geometry.append(geometry)
			_whole_lod_close_visibility[geometry.get_instance_id()] = geometry.visible
	_whole_lod_far_root.transform = _halyard_visual.transform


func _lod_box(node_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var proxy: MeshInstance3D = MeshInstance3D.new()
	var stock: ArrayMesh = ShipChamferedStock.chamfered_box_mesh(size, minf(size.x, minf(size.y, size.z)) * 0.08)
	proxy.name = node_name
	proxy.position = at
	proxy.mesh = stock
	proxy.material_override = material
	_whole_lod_far_root.add_child(proxy)


func _is_halyard_shared_exterior(geometry: GeometryInstance3D) -> bool:
	if geometry == _engine_damage_vane or (geometry is MeshInstance3D and (
			_engine_cores.has(geometry as MeshInstance3D) or _engine_plumes.has(geometry as MeshInstance3D))) \
			or geometry.name in [&"PortDefensiveMuzzleLens", &"StarboardDefensiveMuzzleLens"]:
		return true
	var ancestor: Node = geometry
	while ancestor != null and ancestor != _halyard_visual:
		if String(ancestor.name).contains("CanopyHinge"):
			return true
		ancestor = ancestor.get_parent()
	return false


# This accepts a distance only for deterministic component coverage. Production
# always measures the current viewport camera in the wrapper below.
func update_halyard_whole_lod(distance: float) -> void:
	if not is_finite(distance) or distance < 0.0 or not is_instance_valid(_whole_lod_far_root):
		return
	_whole_lod_close_reason = _halyard_whole_lod_close_reason()
	var far: bool = _whole_lod_far
	if not _whole_lod_close_reason.is_empty():
		far = false
	elif distance > WHOLE_LOD_FAR_DISTANCE:
		far = true
	elif distance < WHOLE_LOD_CLOSE_DISTANCE:
		far = false
	if far != _whole_lod_far:
		# No await or callbacks: a render frame can see only the completed swap.
		for geometry: GeometryInstance3D in _whole_lod_close_geometry:
			geometry.visible = false if far else bool(_whole_lod_close_visibility[geometry.get_instance_id()])
		_whole_lod_far = far
	_sync_halyard_far_transform_visibility()


func _update_halyard_whole_lod_from_camera() -> void:
	if not is_instance_valid(_whole_lod_far_root) or not is_inside_tree():
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		_whole_lod_camera_id = camera.get_instance_id()
		_whole_lod_camera_distance = camera.global_position.distance_to(_halyard_visual.global_position)
		update_halyard_whole_lod(_whole_lod_camera_distance)
	_sync_halyard_far_transform_visibility()


func _sync_halyard_far_transform_visibility() -> void:
	if is_instance_valid(_whole_lod_far_root):
		_whole_lod_far_root.transform = _halyard_visual.transform
		_whole_lod_far_root.visible = _whole_lod_far and _halyard_visual.is_visible_in_tree()


func _halyard_whole_lod_close_reason() -> StringName:
	if not is_inside_tree():
		return &""
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null and camera == _cockpit_camera:
		return &"own_cockpit"
	# The production Player is a direct child of Main. Fixture Players can also
	# own the actual current camera. Resolve identity, never a camera name.
	var current_ancestor: Node = camera
	var player: PlayerController = null
	while current_ancestor != null:
		if current_ancestor is PlayerController:
			player = current_ancestor as PlayerController
			break
		current_ancestor = current_ancestor.get_parent()
	if player != null and camera == player.get_camera() and player.is_first_person_active():
		var cabin: Dictionary = player.get_cabin_containment_report()
		if bool(cabin.get("active", false)) and cabin.get("frame") == self \
				and is_instance_valid(_moving_interior_component) \
				and _moving_interior_component.is_occupant_registered(player):
			return &"aboard_first_person"
	# A transition can hand its camera to the ship before the physical motion
	# ends. Find this Main's actual Player as well as a camera-owned fixture.
	var owner_node: Node = self
	while owner_node != null:
		var candidate: PlayerController = owner_node.get_node_or_null("Player") as PlayerController
		if candidate != null:
			player = candidate
			break
		owner_node = owner_node.get_parent()
	if player != null and player.is_inside_tree():
		var state: int = int(player.get("_embodiment_state"))
		var frame: Node3D = player.get("_transition_frame") as Node3D
		var anchor: Node3D = player.get("_seat_anchor") as Node3D
		var own_frame: bool = is_instance_valid(frame) and (frame == self or is_ancestor_of(frame))
		var own_anchor: bool = is_instance_valid(anchor) and is_ancestor_of(anchor)
		if state == PlayerController.EmbodimentState.BOARDING and own_anchor and (own_frame or frame == null):
			return &"own_boarding"
		if state == PlayerController.EmbodimentState.DISEMBARKING and own_frame:
			return &"own_disembark"
	return &""


# Literal all-ship census. Interior, stateful exterior and transient effects are
# listed separately from the static budget; no filtered reference-root claim.
func get_halyard_whole_lod_report() -> Dictionary:
	var groups: Dictionary = {"close": [], "far": [], "shared": [], "interior": [], "other": []}
	var rows: Array[Dictionary] = []
	var resources: Dictionary = {}
	var visible_close: int = 0
	var unclassified_paths: PackedStringArray = PackedStringArray()
	for raw: Node in find_children("*", "GeometryInstance3D", true, false):
		var geometry: GeometryInstance3D = raw as GeometryInstance3D
		var kind: String = "other"
		if _whole_lod_close_geometry.has(geometry):
			kind = "close"
		elif _whole_lod_far_root != null and _whole_lod_far_root.is_ancestor_of(geometry):
			kind = "far"
		elif _whole_lod_shared_geometry.has(geometry) or (is_instance_valid(_damage_presentation) and _damage_presentation.is_ancestor_of(geometry)):
			kind = "shared"
		elif (_walkable_interior != null and _walkable_interior.is_ancestor_of(geometry)) \
				or geometry == _loadmaster_wayfinding_panel or geometry == _loadmaster_wayfinding_role_key \
				or geometry == _loadmaster_station_sign:
			# These three retained cabin cues are constructed after the exterior,
			# directly under the ship so their live station-anchor pose stays rigid.
			kind = "interior"
		groups[kind].append(geometry)
		if kind == "other":
			unclassified_paths.append(String(get_path_to(geometry)))
		if kind == "close" and geometry.is_visible_in_tree():
			visible_close += 1
		var mesh: Mesh = null
		var copies: int = 1
		if geometry is MeshInstance3D:
			mesh = (geometry as MeshInstance3D).mesh
		elif geometry is CPUParticles3D:
			mesh = (geometry as CPUParticles3D).mesh
			copies = (geometry as CPUParticles3D).amount
		elif geometry is MultiMeshInstance3D:
			var multi: MultiMesh = (geometry as MultiMeshInstance3D).multimesh
			if multi != null:
				mesh = multi.mesh
				copies = multi.visible_instance_count if multi.visible_instance_count >= 0 else multi.instance_count
				resources[multi.get_instance_id()] = true
		var active_materials: Array[int] = []
		var triangles: int = 0
		var submissions: int = 0
		if mesh != null:
			resources[mesh.get_instance_id()] = true
			for surface: int in mesh.get_surface_count():
				var material: Material = (geometry as MeshInstance3D).get_active_material(surface) if geometry is MeshInstance3D else mesh.surface_get_material(surface)
				active_materials.append(material.get_instance_id() if material != null else 0)
				if material != null:
					resources[material.get_instance_id()] = true
			triangles = mesh.get_faces().size() / 3 * copies
			submissions = mesh.get_surface_count() if copies > 0 else 0
		elif geometry is SpriteBase3D:
			triangles = 2
			submissions = 1
		if geometry.material_override != null:
			resources[geometry.material_override.get_instance_id()] = true
		rows.append({"node": geometry.get_instance_id(), "path": String(get_path_to(geometry)),
			"kind": kind, "triangles": triangles, "submissions": submissions,
			"mesh": mesh.get_instance_id() if mesh != null else 0,
			"material": geometry.material_override.get_instance_id() if geometry.material_override != null else 0,
			"surface_materials": active_materials, "transform": geometry.transform, "children": geometry.get_child_count()})
	var close_triangles: int = 0
	var far_triangles: int = 0
	var close_submissions: int = 0
	var far_submissions: int = 0
	for row: Dictionary in rows:
		if row.kind == "close":
			close_triangles += int(row.triangles)
			close_submissions += int(row.submissions)
		elif row.kind == "far":
			far_triangles += int(row.triangles)
			far_submissions += int(row.submissions)
	var resource_ids: Array = resources.keys()
	resource_ids.sort()
	var shared_hidden_by_close: bool = false
	for close_geometry: GeometryInstance3D in _whole_lod_close_geometry:
		for shared_geometry: GeometryInstance3D in _whole_lod_shared_geometry:
			shared_hidden_by_close = shared_hidden_by_close or close_geometry.is_ancestor_of(shared_geometry)
	return {"far": _whole_lod_far, "close_visible": visible_close > 0,
		"shared_hidden_by_close": shared_hidden_by_close,
		"far_visible": _whole_lod_far_root.is_visible_in_tree() if _whole_lod_far_root != null else false,
		"visible_close_nodes": visible_close, "close_nodes": groups.close.size(),
		"far_nodes": groups.far.size(), "other_nodes": groups.other.size(),
		"unclassified_paths": unclassified_paths,
		"close_triangles": close_triangles, "far_triangles": far_triangles,
		"close_submissions": close_submissions, "far_submissions": far_submissions,
		"geometry": rows, "resource_ids": resource_ids,
		"global_descendant_nodes": find_children("*", "Node", true, false).size(),
		"global_geometry_nodes": rows.size(), "camera_id": _whole_lod_camera_id,
		"camera_distance": _whole_lod_camera_distance, "close_reason": _whole_lod_close_reason}


## Phase 10 §2 scene-node trim, run as the last step of the transport's own build
## so every collision, marker, route, hatch, damage-cue, hull-marking and
## furnishing-LOD pass above has already resolved the tree it expects. Folds
## anonymous sibling fitout dressing -- cabin liners and window surrounds, bunk
## joinery, curtain rails, systems racks, light strips -- into merged renderers in
## the exact parent that built them. Nothing that carries metadata, a script, a
## group, a child, a visibility band or a name any consumer resolves is touched,
## and the pass creates and removes no collision shape at all.
func _consolidate_halyard_fitout() -> void:
	_fitout_consolidation_report = ShipFitoutBatch.consolidate(
		[_halyard_visual, _walkable_interior],
		ShipFitoutBatch.PROTECTED_FITOUT_NAMES,
		get_tree().root if is_inside_tree() else self
	)


## The last fitout consolidation pass's exact node arithmetic, for tests and
## probes. Every counter is zero before the transport has built.
func get_halyard_fitout_consolidation_report() -> Dictionary:
	return _fitout_consolidation_report.duplicate(true)


func _create_halyard_materials() -> void:
	_halyard_materials.hull_olive = _halyard_material(HULL_OLIVE, 0.08, 0.58)
	_halyard_materials.hull_shade = _halyard_material(HULL_SHADE, 0.10, 0.62)
	# Interior metalness is deliberately low. The first rendered cabin pass ran
	# structure/trim/locker at 0.26-0.32 metallic against the panel roughness map
	# and the practical lights turned every bulkhead into wet polished tile, which
	# is not what a working crew compartment looks like.
	_halyard_materials.structure = _halyard_material(HALYARD_STRUCTURE, 0.10, 0.78)
	_halyard_materials.dark = _halyard_material(HALYARD_STRUCTURE_DARK, 0.62, 0.34)
	_halyard_materials.accent = _halyard_material(HALYARD_ACCENT, 0.14, 0.58)
	_halyard_materials.deck = _halyard_material(DECK_PLATE, 0.14, 0.86)
	_halyard_materials.trim = _halyard_material(CABIN_TRIM, 0.08, 0.74)
	_halyard_materials.cloth = _halyard_material(SEAT_CLOTH, 0.04, 0.88)
	_halyard_materials.locker = _halyard_material(LOCKER_FACE, 0.12, 0.70)
	# Rendered at eye height in the aft bay, the first pass's 2.4 energy blew the
	# side strips out into solid white bars that ate the bulkheads behind them.
	_halyard_materials.interior_light = _halyard_material(CABIN_LIGHT, 0.0, 0.34, CABIN_LIGHT, 0.95)
	_halyard_materials.reading_lamp = _halyard_material(Color("e8c493"), 0.0, 0.5, Color("ffd6a0"), 0.8)
	# Cabin instruments do not use the identification accent. On this craft the
	# accent is a deep aubergine chosen for at-a-glance hull separation, and a
	# self-lit panel in it would be a black display. The Jovian makes the same
	# split for the same reason.
	_halyard_materials.display = _halyard_material(Color("14302c"), 0.16, 0.24, Color("57d6c0"), 2.6)
	# Caution instruments. Amber, because that is what a caution instrument is,
	# and deliberately not the identification accent — see the note in
	# `_relocate_and_restyle_cockpit`.
	_halyard_materials.instrument = _halyard_material(Color("3a2a10"), 0.16, 0.28, Color("e0a445"), 2.4)
	_halyard_materials.instrument_low = _halyard_material(Color("241a0b"), 0.10, 0.42, Color("6f5222"), 0.42)
	# A restrained continuation of the airstair's amber nosings. This material is
	# emission-only presentation rather than another cabin light: it keeps the
	# port threshold and forward aisle legible at standing-camera distance without
	# changing the five-light moving-interior budget or implying route authority.
	_halyard_materials.boarding_route = _halyard_material(
		Color("473719"), 0.06, 0.46, BOARDING_ROUTE_AMBER, 0.72
	)
	_halyard_materials.window_glow = _halyard_material(
		WINDOW_INTERIOR, 0.05, 0.42, Color("aec5c7"), 0.55
	)
	# The physical throat stays readable beneath the soft exhaust. Its retained
	# material follows engine output and component damage instead of glowing at
	# full cyan intensity even when that propulsion mount has been suppressed.
	_halyard_materials.engine = _halyard_material(Color("153a3e"), 0.10, 0.42, ENGINE_CYAN, 1.0)
	_halyard_materials.nav_red = _halyard_material(HALYARD_NAV_RED, 0.10, 0.22, HALYARD_NAV_RED, 2.3)
	_halyard_materials.nav_green = _halyard_material(HALYARD_NAV_GREEN, 0.10, 0.22, HALYARD_NAV_GREEN, 2.3)
	# Matte paint keeps the damage cue steady and physically readable without an
	# OmniLight, emission pulse, timer, or process-driven animation.
	_halyard_materials.damage_vane = _halyard_material(
		ENGINE_DAMAGE_VANE_AMBER, 0.08, 0.62
	)
	_halyard_materials.liner = _halyard_material(Color("85877a"), 0.02, 0.88)
	_halyard_materials.upholstery = _halyard_material(Color("526458"), 0.0, 0.96)
	_halyard_materials.cabin_fitting = _halyard_material(Color("626a5f"), 0.0, 0.94)
	_halyard_materials.cabin_fitting.metallic_specular = 0.18
	_halyard_materials.linen = _halyard_material(Color("ded4bc"), 0.0, 0.96)
	_halyard_materials.blanket = _halyard_material(Color("506f76"), 0.0, 0.98)
	for cloth: StandardMaterial3D in [_halyard_materials.cloth, _halyard_materials.upholstery]:
		CabinTextile.apply(cloth)
	CabinTextile.apply(_halyard_materials.blanket, 0.62)
	_halyard_materials.glass = _halyard_glass(Color(0.16, 0.28, 0.24, 0.22))

	# Reuse the registered normal map in ship-local space. Paint supplies colour
	# and roughness; large repeated station tiles no longer dominate the craft.
	for hull_material: StandardMaterial3D in [
		_halyard_materials.hull_olive, _halyard_materials.hull_shade
	]:
		if _apply_vehicle_panel_triplanar(hull_material, HULL_PANEL_UV_SCALE):
			ShipSurfaceDetail.bind_manufactured_paint(hull_material)
			hull_material.normal_scale = HULL_NORMAL_SCALE
			hull_material.clearcoat_enabled = true
			hull_material.clearcoat = HULL_CLEARCOAT
			hull_material.clearcoat_roughness = 0.55
			# Identification colours remain the authored fleet palette.
			hull_material.albedo_color = HULL_OLIVE if hull_material == _halyard_materials.hull_olive else HULL_SHADE
	for structural_material: StandardMaterial3D in [
		_halyard_materials.structure, _halyard_materials.dark,
		_halyard_materials.accent, _halyard_materials.trim,
		_halyard_materials.locker,
	]:
		_apply_vehicle_panel_triplanar(structural_material, STRUCTURE_PANEL_UV_SCALE)
	# Deck grip uses the walked projection scale with the same restrained relief.
	_apply_vehicle_panel_triplanar(_halyard_materials.deck, WALKED_PANEL_UV_SCALE)
	# Cabin flooring is a grip finish; the shared station clearcoat otherwise
	# makes the practicals reflect as wet patches along the walked aisle.
	_halyard_materials.deck.clearcoat = 0.025
	_halyard_materials.deck.clearcoat_roughness = 0.82


func _apply_vehicle_panel_triplanar(material: StandardMaterial3D, uv_scale: float) -> bool:
	if not StationSurfaceKit.apply_panel_triplanar(material, uv_scale):
		return false
	# Static station pieces need world-continuous projection. This moving craft
	# must carry its projection with it so the panel pattern cannot swim in flight.
	material.uv1_world_triplanar = false
	material.normal_scale = STRUCTURE_NORMAL_SCALE
	material.albedo_texture = null
	material.roughness_texture = null
	return true


func get_variant_materials() -> Dictionary:
	return _halyard_materials


func _relocate_and_restyle_cockpit(
		cockpit: Node3D,
		canopy: Node3D,
		hinge_bar: Node3D,
		hinge_mounts: Array[Node]
	) -> void:
	# The inherited cockpit is built from the common controller's material set,
	# and several of those materials are derived from `identification_accent`:
	# `gold` (sills, harness, buckle), `display_gold` and `display_gold_low` (the
	# warning strip, the centre attitude bar, the console keys). On every other
	# craft that accent is a bright colour and those objects read. On this craft
	# it is a deep aubergine chosen for hull separation, and an emissive panel in
	# it is a black panel — an unlit warning strip is worse than no warning
	# strip. Cockpit instrument emission is therefore taken off the accent and
	# put on the transport's own readable amber, exactly as the freighter puts
	# its displays on teal rather than on its crimson accent.
	var swaps := {
		_materials.get("gold"): _halyard_materials.trim,
		_materials.get("display_gold"): _halyard_materials.instrument,
		_materials.get("display_gold_low"): _halyard_materials.instrument_low,
		_materials.get("display_cyan"): _halyard_materials.display,
		_materials.get("upholstery"): _halyard_materials.cloth,
		_materials.get("upholstery_light"): _halyard_materials.trim,
		_materials.get("restraint"): _halyard_materials.accent,
	}
	for root_node: Node3D in [cockpit, canopy, hinge_bar]:
		if root_node == null:
			continue
		for node in root_node.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := node as MeshInstance3D
			var current := mesh_instance.material_override
			if current != null and swaps.has(current) and swaps[current] != null:
				mesh_instance.material_override = swaps[current]

	if cockpit != null:
		cockpit.position += COCKPIT_SHIFT
		cockpit.set_meta("space_id", &"flight_deck")
		# The transport connects this former fighter rear bulkhead to the crew
		# cabin, so the solid panel is replaced by a real open pressure frame.
		var rear_wall := cockpit.get_node_or_null("RearPressureWall") as MeshInstance3D
		if rear_wall != null:
			rear_wall.visible = false
		for surface in cockpit.find_children("*Sidewall", "MeshInstance3D", true, false):
			(surface as MeshInstance3D).material_override = _halyard_materials.structure
		for surface in cockpit.find_children("*Sill", "MeshInstance3D", true, false):
			(surface as MeshInstance3D).material_override = _halyard_materials.accent
		for display in cockpit.find_children("*Display", "MeshInstance3D", true, false):
			(display as MeshInstance3D).material_override = _materials.display_substrate
		for floor_plate in cockpit.find_children("CockpitFloor", "MeshInstance3D", true, false):
			(floor_plate as MeshInstance3D).material_override = _halyard_materials.deck
	if canopy != null:
		canopy.position += COCKPIT_SHIFT
		# The common controller supplies a fighter's lift-up bubble canopy. A
		# pressurised crew deck is not entered that way — the Halyard is boarded
		# through the port hatch — and rendered at this craft's scale the bubble
		# sat directly across the seated pilot's forward view. Its nodes and the
		# canopy state machine are left intact so boarding, the open/close
		# lifecycle and every canopy assertion still run; only its meshes are
		# hidden. The real port hatch consumes that same open fraction below, so
		# the controller retains one entry-surface authority.
		for canopy_mesh in canopy.find_children("*", "MeshInstance3D", true, false):
			(canopy_mesh as MeshInstance3D).visible = false
		for glass in canopy.find_children("CanopyGlass", "MeshInstance3D", true, false):
			(glass as MeshInstance3D).material_override = _halyard_materials.glass
		for frame in canopy.find_children("*Canopy*Frame", "MeshInstance3D", true, false):
			(frame as MeshInstance3D).material_override = _halyard_materials.structure
		for rail in canopy.find_children("*Canopy*Rail", "MeshInstance3D", true, false):
			(rail as MeshInstance3D).material_override = _halyard_materials.accent
	if hinge_bar != null:
		hinge_bar.position += COCKPIT_SHIFT
		(hinge_bar as MeshInstance3D).material_override = _halyard_materials.structure
		(hinge_bar as MeshInstance3D).visible = false
	for mount in hinge_mounts:
		var mount_3d := mount as Node3D
		mount_3d.position += COCKPIT_SHIFT
		if mount_3d is MeshInstance3D:
			(mount_3d as MeshInstance3D).material_override = _halyard_materials.accent
			(mount_3d as MeshInstance3D).visible = false


## The dominant mass: a faceted octagonal pressure tube assembled from long
## chamfered boxes, stepped in at the crown and the belly. Deliberately not a
## continuous pressed crown and a tapered ventral shell. The port aperture
## retains its exact frame; all new skin stays outside the walked cabin.
func _build_pressure_hull() -> void:
	var length := TUBE_AFT_Z - TUBE_FORWARD_Z
	var centre_z := (TUBE_AFT_Z + TUBE_FORWARD_Z) * 0.5
	_port_aperture_box(
		_halyard_visual,
		"HullCore",
		Vector3(0.0, 1.85, centre_z),
		Vector3(HULL_HALF_WIDTH * 2.0, 2.90, length),
		_halyard_materials.hull_olive,
		Vector2(1.55, AIRSTAIR_Z),
		Vector2(2.10, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH),
		0.07,
		# Match the cabin portal's clear span and deck height. The former full
		# forward cap crossed the connector as an opaque, non-physical wall.
		Rect2(-1.19, 0.50, 2.38, 2.55)
	)
	# The cabin liner remains the physical envelope. Pressed outer shoulders and
	# lower pressure cheeks turn that envelope into a vessel, with the glazing
	# set into a narrow waist between the two formed skins.
	_pressure_flank_skin("PressureBodyShoulders", _halyard_materials.hull_olive,
		PackedVector2Array([Vector2(2.57, 0.40), Vector2(2.78, 0.88),
		Vector2(2.94, 1.58), Vector2(2.94, 1.80), Vector2(2.65, 1.99),
		Vector2(2.65, 2.73), Vector2(2.94, 2.91), Vector2(2.85, 3.28)]))
	_pressed_roof(_halyard_visual, "HullCrown", 2.85, 3.28, 0.82,
		PackedVector3Array([Vector3(0.68, -0.58, -12.85), Vector3(0.92, -0.16, -11.5), Vector3(1.0, 0.0, -10.60), Vector3(1.0, 0.0, 6.8), Vector3(1.0, 0.0, 8.20), Vector3(0.79, -0.30, 9.72)]),
		0.10, _halyard_materials.hull_olive)
	_manufactured_loft(_halyard_visual, "HullBelly", Vector3(0.0, 0.03, 0.0),
		PackedVector3Array([Vector3(1.7, 0.18, -12.6), Vector3(2.5, 0.36, -9.0), Vector3(2.5, 0.36, 6.8), Vector3(2.03, 0.08, 9.72)]), _halyard_materials.hull_shade)
	_manufactured_loft(_halyard_visual, "HullKeel", Vector3(0.0, -0.38, 0.0),
		PackedVector3Array([Vector3(0.8, 0.12, -10.0), Vector3(1.25, 0.24, -7.5), Vector3(1.25, 0.24, 6.0), Vector3(0.8, 0.12, 8.0)]), _halyard_materials.structure)

	# Swept structural cheeks and a continuous crown join the smaller flight-deck
	# pressure frame to the full cabin shoulders. All stock stays around the
	# occupied deck; the forward face remains glazing for the seated pilot.
	for side in [-1.0, 1.0]:
		var side_name := "Port" if side < 0.0 else "Starboard"
		_bow_pressure_cheek(side_name + "NoseCheek", side)
		_windshield_cap(side_name + "NoseCapCheek", side)
		_box(_halyard_visual, side_name + "FlightDeckQuarterlight", Vector3(side * 1.66, 2.05, -12.55), Vector3(0.14, 1.05, 1.50), _halyard_materials.glass)
		_box(_halyard_visual, side_name + "NoseChine", Vector3(side * 2.05, 0.72, -11.75), Vector3(0.44, 0.34, 2.30), _halyard_materials.accent)
	_pressed_roof(_halyard_visual, "NoseRoof", 2.22, 2.93, 0.29,
		PackedVector3Array([Vector3(0.80, -0.12, -13.25), Vector3(1.05, 0.14, -12.0), Vector3(1.28, 0.35, -10.60)]), 0.10, _halyard_materials.hull_olive)
	# Keep the exterior lower silhouette at y=0.00/0.10, but stop its upper
	# faces below the inherited cockpit floor (y=0.40..0.52 after COCKPIT_SHIFT).
	# The former 0.56/0.58 m tops swallowed the entire deck plate where the two
	# volumes overlap, so the hull skin won the depth test inside the flight deck.
	_box(_halyard_visual, "NoseBelly", Vector3(0.0, 0.18, -11.75), Vector3(4.30, 0.36, 2.40), _halyard_materials.hull_shade)
	_box(_halyard_visual, "NoseCapRoof", Vector3(0.0, 2.70, -12.85), Vector3(3.20, 0.34, 0.90), _halyard_materials.hull_shade)
	_box(_halyard_visual, "NoseCapBelly", Vector3(0.0, 0.23, -12.85), Vector3(3.20, 0.26, 0.90), _halyard_materials.hull_shade)
	# Flight-deck glazing wraps the forward face. Transparent, so it is excluded
	# from the body-tone measurement by construction rather than by luck.
	_box(_halyard_visual, "FlightDeckGlazing", Vector3(0.0, 1.85, -13.28), Vector3(3.00, 1.90, 0.14), _halyard_materials.glass)
	_box(_halyard_visual, "GlazingCentrePost", Vector3(0.0, 1.85, -13.32), Vector3(0.12, 1.90, 0.10), _halyard_materials.structure)
	for post_x in [-1.05, 1.05]:
		_box(_halyard_visual, "GlazingPost", Vector3(post_x, 1.85, -13.32), Vector3(0.10, 1.90, 0.10), _halyard_materials.structure)

	# Aft pressure end and the transverse yoke root.
	_box(_halyard_visual, "AftHull", Vector3(0.0, 1.85, 8.90), Vector3(4.30, 2.80, 1.60), _halyard_materials.hull_olive)
	_box(_halyard_visual, "AftPressureCap", Vector3(0.0, 1.85, 9.72), Vector3(3.40, 2.20, 0.28), _halyard_materials.structure)

	# Pressed service conduit seats continuously into the pressure crown. The
	# tapered boots follow the fore/aft shell falloff rather than ending in a
	# floating square rail; removable formed saddles bridge onto the roof skin.
	_pressed_roof(_halyard_visual, "DorsalServiceSpine", 0.52, 4.09, 0.30,
		PackedVector3Array([Vector3(0.32, -0.40, -11.50),
			Vector3(0.70, -0.05, -10.85), Vector3(1.0, 0.0, -10.15),
			Vector3(1.0, 0.0, 7.60), Vector3(0.72, -0.07, 8.55),
			Vector3(0.30, -0.50, 9.30)]), 0.31, _halyard_materials.structure)
	_spine_rib_transforms.clear()
	for rib_index in SPINE_RIB_COPY_COUNT:
		var rib_z := TUBE_FORWARD_Z + 1.80 + float(rib_index) * 2.55
		_spine_rib_transforms.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 4.10, rib_z)))
	_spine_rib_mesh = _service_spine_saddle_mesh()
	_spine_rib_batch = _multimesh_visual_stock(
		_halyard_visual,
		"SpineRibs",
		_spine_rib_mesh,
		_halyard_materials.hull_shade,
		_spine_rib_transforms,
		PackedStringArray([
			"SpineRib00", "SpineRib01", "SpineRib02", "SpineRib03",
			"SpineRib04", "SpineRib05", "SpineRib06",
		])
	)

	for seam_z in [-8.1, -3.9, 0.3, 4.5]:
		_pressed_roof(_halyard_visual, "CrownPressureJoint", 2.85, 3.293, 0.82,
			PackedVector3Array([Vector3(1.0, 0.0, seam_z - 0.022), Vector3(1.0, 0.0, seam_z + 0.022)]),
			0.014, _halyard_materials.dark)
	# The flight-deck frame belongs to the larger transport pressure hull.
	# A shaped perimeter avoids filling the pilot's forward view with opaque stock.
	var cockpit_frame := MeshInstance3D.new()
	cockpit_frame.name = "FlightDeckPressureFrame"
	cockpit_frame.mesh = _porthole_stock(Vector3(0.16, 2.08, 3.28), true, 0.12)
	cockpit_frame.material_override = _halyard_materials.structure
	cockpit_frame.position = Vector3(0.0, 1.85, -13.39)
	cockpit_frame.rotation.y = PI * 0.5
	_halyard_visual.add_child(cockpit_frame)


## The at-distance signature: an open bow docking arch standing proud of the
## nose on two struts. Its five curved cast sections retain a readable docking
## aperture and target plate without completing the wheel-like hollow loop that
## the original eight-segment collar formed.
func _build_bow_docking_arch() -> void:
	var arch_stock := _cast_arch_segment_mesh()
	var shade_segment_transforms: Array[Transform3D] = []
	var shade_segment_names := PackedStringArray()
	for segment_index in 5:
		var angle := PI * float(segment_index) / 4.0
		var segment_position := Vector3(
			BOW_RING_RADIUS * cos(angle),
			BOW_RING_CENTRE_Y + BOW_RING_RADIUS * sin(angle),
			BOW_RING_Z
		)
		if segment_index % 2 == 0:
			shade_segment_transforms.append(Transform3D(
				Basis.from_euler(Vector3(0.0, 0.0, angle + PI * 0.5)),
				segment_position
			))
			shade_segment_names.append("BowDockingArchSegment%02d" % segment_index)
			continue
		var segment := MeshInstance3D.new()
		segment.name = "BowDockingArchSegment%02d" % segment_index
		segment.position = segment_position
		segment.mesh = arch_stock
		segment.material_override = _halyard_materials.accent
		_halyard_visual.add_child(segment)
		segment.rotation.z = angle + PI * 0.5
	# Alternating accent faces retain their independent authored nodes. The three
	# childless hull-shade faces have identical stock and are presentation only,
	# so one batch preserves the open-arch silhouette with two fewer submissions.
	var shade_segment_mesh := arch_stock
	_multimesh_visual_stock(
		_halyard_visual,
		"BowDockingArchShadeBatch",
		shade_segment_mesh,
		_halyard_materials.hull_shade,
		shade_segment_transforms,
		shade_segment_names
	)
	var strut_stock := _cast_arch_strut_mesh()
	for strut_index in 2:
		var strut_angle := PI * (2.0 * float(strut_index) + 1.0) / 4.0
		var strut := MeshInstance3D.new()
		strut.name = "BowDockingArchStrut%02d" % strut_index
		strut.mesh = strut_stock
		strut.material_override = _halyard_materials.structure
		strut.position = Vector3(
			(BOW_RING_RADIUS - 0.42) * cos(strut_angle) * 0.92,
			BOW_RING_CENTRE_Y + (BOW_RING_RADIUS - 0.42) * sin(strut_angle) * 0.92,
			-12.94
		)
		strut.scale.x = 1.0 if strut_index == 0 else -1.0
		_halyard_visual.add_child(strut)

	_box(_halyard_visual, "BowDockingTargetPlate", Vector3(0.0, BOW_RING_CENTRE_Y - 2.05, BOW_RING_Z), Vector3(1.30, 0.22, 0.70), _halyard_materials.dark)


## Ten lit cabin windows down each flank, in a recessed frame. No other craft in
## the fleet carries passenger glazing, and a row of small lit rectangles is the
## most legible thing on a hull at range.
func _build_flank_detail() -> void:
	var band_centre_z := CABIN_WINDOW_FIRST_Z + CABIN_WINDOW_PITCH * float(CABIN_WINDOW_COUNT - 1) * 0.5
	var band_length := CABIN_WINDOW_PITCH * float(CABIN_WINDOW_COUNT - 1) + 1.30
	var cabin_window_glow_transforms: Array[Transform3D] = []
	var cabin_window_glow_names := PackedStringArray()
	var cabin_window_pane_transforms: Array[Transform3D] = []
	var cabin_window_pane_names := PackedStringArray()
	var airstair_tread_transforms: Array[Transform3D] = []
	var airstair_tread_names := PackedStringArray()
	var airstair_nosing_transforms: Array[Transform3D] = []
	var airstair_nosing_names := PackedStringArray()
	for side in [-1.0, 1.0]:
		var side_name := "Port" if side < 0.0 else "Starboard"
		if side < 0.0:
			_port_aperture_box(
				_halyard_visual,
				side_name + "WindowFrame",
				Vector3(side * (HULL_HALF_WIDTH + 0.04), 2.35, band_centre_z),
				Vector3(0.12, 0.78, band_length),
				_halyard_materials.structure,
				Vector2(2.35, AIRSTAIR_Z),
				Vector2(0.78, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH),
				0.12
			)
			_port_aperture_box(
				_halyard_visual,
				side_name + "WindowSill",
				Vector3(side * (HULL_HALF_WIDTH + 0.06), 1.92, band_centre_z),
				Vector3(0.16, 0.14, band_length),
				_halyard_materials.accent,
				Vector2(1.92, AIRSTAIR_Z),
				Vector2(0.14, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH),
				0.16
			)
		else:
			_box(_halyard_visual, side_name + "WindowFrame", Vector3(side * (HULL_HALF_WIDTH + 0.04), 2.35, band_centre_z), Vector3(0.12, 0.78, band_length), _halyard_materials.structure)
			_box(_halyard_visual, side_name + "WindowSill", Vector3(side * (HULL_HALF_WIDTH + 0.06), 1.92, band_centre_z), Vector3(0.16, 0.14, band_length), _halyard_materials.accent)
		for window_index in CABIN_WINDOW_COUNT:
			var window_z := CABIN_WINDOW_FIRST_Z + float(window_index) * CABIN_WINDOW_PITCH
			if side < 0.0 and window_index == 2:
				window_z = -9.55
			elif side < 0.0 and window_index >= 3:
				# Full pressure seals must stay clear of the open airstair aperture.
				window_z += 0.55
			# The lit pane sits proud of the recessed frame. Authored inboard of it
			# on the first pass, every window was hidden inside the hull skin and
			# the band rendered as an unbroken dark stripe.
			cabin_window_glow_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * (HULL_HALF_WIDTH + 0.09), 2.35, window_z)
			))
			cabin_window_glow_names.append(side_name + "WindowGlow%02d" % window_index)
			cabin_window_pane_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * (HULL_HALF_WIDTH + 0.13), 2.35, window_z)
			))
			cabin_window_pane_names.append(side_name + "WindowPane%02d" % window_index)
		_pressure_flank_skin(side_name + "IdentificationBand", _halyard_materials.accent,
			PackedVector2Array([Vector2(2.745, 0.76), Vector2(2.806, 0.96)]), side)
		# Defensive pulse mount. The Halyard's cadence is the slowest in the
		# fleet; this is self-defence hardware, not an armament.
		var weapon_parts: Array[MeshInstance3D] = []
		weapon_parts.append(_cylinder(
			_halyard_visual, side_name + "DefensiveMountBase",
			Vector3(side * 1.75, 4.12, -6.30), DEFENSIVE_MOUNT_BASE_RADIUS, 0.28,
			_halyard_materials.structure
		))
		weapon_parts.append(_cylinder(
			_halyard_visual, side_name + "DefensivePulseBarrel",
			Vector3(side * 1.75, 4.24, -7.05), DEFENSIVE_BARREL_RADIUS,
			DEFENSIVE_BARREL_LENGTH, _halyard_materials.dark, Vector3(90.0, 0.0, 0.0)
		))
		# A short faceted fairing carries the barrel out of the low-profile base;
		# it is a shroud, not a second heavy turret body.
		weapon_parts.append(_box(
			_halyard_visual, side_name + "DefensiveBarrelShroud",
			Vector3(side * 1.75, 4.24, -6.62), DEFENSIVE_SHROUD_SIZE,
			_halyard_materials.hull_shade
		))
		weapon_parts.append(_cylinder(
			_halyard_visual, side_name + "DefensiveMuzzleCollar",
			Vector3(side * 1.75, 4.24, -7.49), DEFENSIVE_COLLAR_RADIUS,
			DEFENSIVE_COLLAR_LENGTH, _halyard_materials.structure,
			Vector3(90.0, 0.0, 0.0)
		))
		# The dim amber lens is centred exactly on the unchanged combat marker.
		# It communicates a low-output pulse emitter without increasing authority.
		weapon_parts.append(_sphere_at(
			_halyard_visual, side_name + "DefensiveMuzzleLens",
			DEFENSIVE_MUZZLE_POSITIONS[0 if side < 0.0 else 1],
			DEFENSIVE_LENS_RADIUS, _halyard_materials.instrument_low,
			DEFENSIVE_MUZZLE_LENS_NEAREST_VIEW_METRES
		))
		for part in weapon_parts:
			part.set_meta("evidence_status", EVIDENCE_STATUS)
			part.set_meta("modern_original", true)
			part.set_meta("weapon_role", &"light_self_defence")
			part.set_meta("visual_only", true)
		# Port-side airstair into the crew cabin. Its z is not a styling choice:
		# parked on Fleet Dock 02 the craft's bow and tail overhang a 12 m slab,
		# so the only deck a crew member can actually stand on runs alongside the
		# midships hull. The hatch is placed where the deck is.
		if side < 0.0:
			for tread_index in 4:
				var tread_centre := Vector3(
					-2.86 - float(tread_index) * 0.42,
					0.24 - float(tread_index) * 0.44,
					AIRSTAIR_Z
				)
				airstair_tread_transforms.append(Transform3D(
					Basis.IDENTITY,
					tread_centre
				))
				airstair_tread_names.append("AirstairTread%02d" % tread_index)
				# The strip sits on the outboard leading edge of the visual tread.
				# It has no collider and does not alter the ramp's walkable plane.
				airstair_nosing_transforms.append(Transform3D(
					Basis.IDENTITY,
					tread_centre + Vector3(-0.20, 0.085, 0.0)
				))
				airstair_nosing_names.append("AirstairNosing%02d" % tread_index)
			_box(_halyard_visual, "AirstairStringer", Vector3(-3.49, -0.48, AIRSTAIR_Z), Vector3(1.82, 0.10, 0.14), _halyard_materials.structure, Vector3(0.0, 0.0, deg_to_rad(46.0)))
			_port_aperture_box(
				_halyard_visual,
				"AirstairHatchSurround",
				Vector3(-2.70, 1.55, AIRSTAIR_Z),
				Vector3(0.16, 2.30, 2.14),
				_halyard_materials.accent,
				Vector2(1.55, AIRSTAIR_Z),
				Vector2(2.00, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH),
				0.16
			)
	# The visible steps are not the boarding surface: PortAirstairCollision and
	# the access/deck markers retain that physical contract. This batch keeps the
	# exact four-step silhouette while replacing four one-surface submissions.
	var airstair_tread_mesh := ShipChamferedStock.fleet_box_mesh_cached(
		AIRSTAIR_TREAD_SIZE,
		_box_mesh_cache
	)
	_multimesh_visual_stock(
		_halyard_visual,
		"AirstairTreadBatch",
		airstair_tread_mesh,
		_halyard_materials.deck,
		airstair_tread_transforms,
		airstair_tread_names
	)
	var airstair_nosing_mesh := ShipChamferedStock.fleet_box_mesh_cached(
		AIRSTAIR_NOSING_SIZE,
		_box_mesh_cache
	)
	_multimesh_visual_stock(
		_halyard_visual,
		"AirstairNosingBatch",
		airstair_nosing_mesh,
		_halyard_materials.instrument_low,
		airstair_nosing_transforms,
		airstair_nosing_names
	)
	var window_pane_mesh := _porthole_stock(Vector3(0.05, 0.54, 1.08), false)
	_multimesh_visual_stock(
		_halyard_visual,
		"CabinWindowPaneBatch",
		window_pane_mesh,
		_halyard_materials.glass,
		cabin_window_pane_transforms,
		cabin_window_pane_names
	)
	var window_glow_mesh := _porthole_stock(Vector3(0.05, 0.48, 1.00), false)
	_multimesh_visual_stock(
		_halyard_visual,
		"CabinWindowGlowBatch",
		window_glow_mesh,
		_halyard_materials.window_glow,
		cabin_window_glow_transforms,
		cabin_window_glow_names
	)

	_multimesh_visual_stock(_halyard_visual, "CabinWindowPressureSealBatch",
		_porthole_stock(Vector3(0.12, 0.72, 1.26), true), _halyard_materials.dark,
		cabin_window_pane_transforms, cabin_window_pane_names)


func _build_connected_interior() -> void:
	_walkable_interior = Node3D.new()
	_walkable_interior.name = "WalkableInterior"
	_walkable_interior.set_meta("space_id", &"halyard_connected_interior")
	_walkable_interior.set_meta("geometry_status", EVIDENCE_STATUS)
	_walkable_interior.set_meta("detached_interior", false)
	_walkable_interior.set_meta("historically_authenticated_layout", false)
	# A direct child of the physical ship, not of the banked exterior visual
	# root: deck meshes, hull colliders, the occupancy volume and the
	# MovingInteriorFrame all have to share one authoritative rigid transform.
	add_child(_walkable_interior)
	var cockpit := _halyard_visual.get_node_or_null("CockpitInterior") as Node3D
	if cockpit != null:
		cockpit.reparent(_walkable_interior, true)

	_build_flight_deck_second_station()
	_build_crew_cabin()
	_build_aft_systems_bay()
	_build_interior_route_and_markers()
	ShipCabinHatchType.install(_walkable_interior, self, PORT_HATCH_DOOR_CLOSED_POSITION)


## The multi-crew half of the flight deck. The inherited common cockpit supplies
## the pilot station; this adds the real second seat, console and anchor to
## starboard of it, on the same deck plate.
func _build_flight_deck_second_station() -> void:
	var station := Node3D.new()
	station.name = "CoPilotStation"
	station.set_meta("space_id", &"flight_deck")
	station.position = Vector3(0.70, 0.0, -11.57)
	_walkable_interior.add_child(station)
	_box(station, "CoPilotSeatBase", Vector3(0.0, 0.94, 0.0), Vector3(0.70, 0.20, 0.80), _halyard_materials.cloth)
	_box(station, "CoPilotSeatBack", Vector3(0.0, 1.50, 0.40), Vector3(0.70, 0.96, 0.16), _halyard_materials.cloth, Vector3(deg_to_rad(9.0), 0.0, 0.0))
	_box(station, "CoPilotHeadrest", Vector3(0.0, 2.06, 0.44), Vector3(0.50, 0.28, 0.20), _halyard_materials.trim)
	_box(station, "CoPilotHarness", Vector3(0.0, 1.50, 0.28), Vector3(0.12, 0.68, 0.05), _halyard_materials.accent)
	_box(station, "CoPilotConsole", Vector3(0.34, 1.18, -0.92), Vector3(0.92, 0.44, 0.60), _halyard_materials.structure, Vector3(deg_to_rad(-16.0), 0.0, 0.0))
	_box(station, "CoPilotSystemsDisplay", Vector3(0.34, 1.36, -1.10), Vector3(0.62, 0.26, 0.04), _materials.display_substrate, Vector3(deg_to_rad(-16.0), 0.0, 0.0))
	_fit_co_pilot_station(station)
	_co_pilot_station_anchor = Marker3D.new()
	_co_pilot_station_anchor.name = "CoPilotStationAnchor"
	# Same feet-frame convention as `PilotSeatAnchor`: the controller carries its
	# hips 0.72 m above its own root, so an occupant placed here sits on the
	# 0.94 m cushion.
	_co_pilot_station_anchor.position = Vector3(0.0, 0.22, -0.02)
	_co_pilot_station_anchor.set_meta("station_id", &"co_pilot")
	station.add_child(_co_pilot_station_anchor)
	preload("res://scripts/interaction/ship_crew_seat.gd").install(_co_pilot_station_anchor, self)
	# The common controller's practical cockpit light is Torrent-only presentation
	# and is deliberately released for fleet variants, so the flight deck needs
	# its own. Rendered without one, both crew stations sat in the dark while the
	# cabin behind them was lit.
	var deck_light := OmniLight3D.new()
	deck_light.name = "FlightDeckPracticalLight"
	deck_light.position = Vector3(-0.70, 2.70, -0.90)
	deck_light.light_color = Color("dfeef0")
	deck_light.light_energy = 0.65
	deck_light.omni_range = 4.4
	deck_light.shadow_enabled = true
	station.add_child(deck_light)
	_box(station, "FlightDeckLightStrip", Vector3(-0.70, 2.96, -0.90), Vector3(1.70, 0.06, 0.16), _halyard_materials.interior_light)


## Refit the seven existing renderer owners; the station feet frame, display,
## practical light and every physical route remain owned by the original nodes.
func _fit_co_pilot_station(station: Node3D) -> void:
	var pan := station.get_node("CoPilotSeatBase") as MeshInstance3D
	pan.mesh = _cockpit_cushion_mesh([
		Vector4(0.56, -0.06, 0.04, -0.40),
		Vector4(0.70, -0.10, 0.10, -0.29),
		Vector4(0.66, -0.10, 0.07, 0.21),
		Vector4(0.54, -0.08, 0.04, 0.40),
	], _halyard_materials.cloth, false)
	# A tapered plinth joins the cushion underside to the existing deck. It is
	# folded into the same upholstered base mesh, not another draw or collider.
	var support := _cockpit_formed_enclosure_mesh([
		Vector4(0.44, -0.44, -0.08, -0.24),
		Vector4(0.38, -0.44, -0.08, 0.28),
	], _halyard_materials.cloth)
	pan.mesh = _co_pilot_join_meshes([pan.mesh, support], [Transform3D.IDENTITY, Transform3D.IDENTITY], _halyard_materials.cloth)
	var back := station.get_node("CoPilotSeatBack") as MeshInstance3D
	var upright := Basis(Vector3.RIGHT, -PI * 0.5)
	var back_sections: Array[Vector4] = [
		Vector4(0.52, -0.08, 0.09, -0.55),
		Vector4(0.62, -0.08, 0.14, -0.29),
		Vector4(0.66, -0.08, 0.09, 0.20),
		Vector4(0.50, -0.06, 0.07, 0.48),
	]
	var back_parts: Array[Mesh] = [_cockpit_cushion_mesh(back_sections, _halyard_materials.cloth, false)]
	var back_transforms: Array[Transform3D] = [Transform3D(upright, Vector3.ZERO)]
	for side in [-1.0, 1.0]:
		back_parts.append(_cockpit_cushion_mesh([
			Vector4(0.08, -0.01, 0.15, -0.33),
			Vector4(0.12, -0.02, 0.20, 0.15),
			Vector4(0.08, -0.01, 0.10, 0.36),
		], _halyard_materials.cloth, false))
		back_transforms.append(Transform3D(upright, Vector3(side * 0.28, 0.0, 0.0)))
	back.mesh = _co_pilot_join_meshes(back_parts, back_transforms, _halyard_materials.cloth)
	var head := station.get_node("CoPilotHeadrest") as MeshInstance3D
	head.mesh = _co_pilot_join_meshes([_cockpit_cushion_mesh([
		Vector4(0.38, -0.10, 0.10, -0.14),
		Vector4(0.50, -0.10, 0.13, -0.02),
		Vector4(0.42, -0.08, 0.10, 0.14),
	], _halyard_materials.trim, false)], [Transform3D(upright, Vector3.ZERO)], _halyard_materials.trim)
	# Two shoulder webs converge into a short lap join. Each ribbon follows
	# the same sampled foam crown, including its lateral roll at the shoulders.
	var belt := station.get_node("CoPilotHarness") as MeshInstance3D
	var belt_parts: Array[Mesh] = []
	var belt_transforms: Array[Transform3D] = []
	for side in [-1.0, 0.0, 1.0]:
		belt_parts.append(_co_pilot_webbing_mesh(back_sections, side))
		belt_transforms.append(belt.transform.affine_inverse() * back.transform * Transform3D(upright, Vector3.ZERO))
	belt.mesh = _co_pilot_join_meshes(belt_parts, belt_transforms, _halyard_materials.accent)
	var console := station.get_node("CoPilotConsole") as MeshInstance3D
	console.mesh = _cockpit_cushion_mesh([
		Vector4(0.76, -0.22, 0.16, -0.30),
		Vector4(0.92, -0.22, 0.22, -0.14),
		Vector4(0.88, -0.22, 0.12, 0.22),
		Vector4(0.78, -0.18, 0.08, 0.30),
	], _halyard_materials.structure, true)
	# The pedestal is expressed in station space so it lands squarely on the
	# deck while the housing retains its original sixteen-degree control rake.
	var console_support := _cockpit_formed_enclosure_mesh([
		Vector4(0.42, 0.50, 1.10, -0.16),
		Vector4(0.36, 0.50, 1.10, 0.14),
	], _halyard_materials.structure)
	console.mesh = _co_pilot_join_meshes([console.mesh, console_support], [
		Transform3D.IDENTITY,
		console.transform.affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(0.34, 0.0, -0.92)),
	], _halyard_materials.structure)


func _co_pilot_webbing_mesh(back_sections: Array[Vector4], side: float) -> ArrayMesh:
	var sections: Array[Vector4] = []
	for step in 17:
		var z := lerpf(-0.36, -0.30 if side == 0.0 else 0.36, float(step) / 16.0)
		sections.append(Vector4(0.24 if side == 0.0 else 0.065, -0.002, 0.005, z))
	var flat := _cockpit_formed_enclosure_mesh(sections, _halyard_materials.accent)
	var vertices: PackedVector3Array = flat.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(_halyard_materials.accent)
	for vertex in vertices:
		var section := back_sections[0]
		for index in range(back_sections.size() - 1):
			if vertex.z >= back_sections[index].w and vertex.z <= back_sections[index + 1].w:
				var t := inverse_lerp(back_sections[index].w, back_sections[index + 1].w, vertex.z)
				section = back_sections[index].lerp(back_sections[index + 1], t * t * (3.0 - 2.0 * t))
				break
		vertex.x += side * lerpf(0.035, 0.20, inverse_lerp(-0.36, 0.36, vertex.z))
		# This is the cushion generator's cross-section equation, evaluated at
		# both ribbon edges rather than approximated with a floating flat strip.
		var cosine := pow(clampf(absf(vertex.x) / (section.x * 0.5), 0.0, 1.0), 1.0 / 0.52)
		var crown := pow(sqrt(maxf(0.0, 1.0 - cosine * cosine)), 0.72)
		vertex.y += (section.y + section.z) * 0.5 + crown * (section.z - section.y) * 0.5
		tool.set_uv(Vector2(vertex.x, vertex.z))
		tool.add_vertex(vertex)
	tool.generate_normals()
	tool.generate_tangents()
	return tool.commit()


func _co_pilot_join_meshes(parts: Array[Mesh], transforms: Array[Transform3D], material: Material) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in parts.size():
		var indexed := SurfaceTool.new()
		indexed.create_from(parts[index], 0)
		indexed.index()
		tool.append_from(indexed.commit(), 0, transforms[index])
	tool.set_material(material)
	return tool.commit()


func _build_crew_cabin() -> void:
	_crew_cabin = Node3D.new()
	_crew_cabin.name = "CrewCabin"
	_crew_cabin.set_meta("space_id", &"crew_cabin")
	_crew_cabin.set_meta("capacity_status", &"modern_design")
	_walkable_interior.add_child(_crew_cabin)
	_box(_crew_cabin, "CabinDeck", Vector3(0.0, 0.41, -3.65), Vector3(4.86, 0.18, 12.50), _halyard_materials.deck)
	# The former metre-wide aubergine insert was nearly black under cabin lighting
	# and looked like another deck panel. A narrow warm ribbon now continues the
	# exterior airstair nosings through both pressure portals. It bears 5 mm into
	# the unchanged deck skin and remains presentation only; the three existing
	# deck colliders and route markers still own every physical/navigation fact.
	var cabin_route_spine := _box(
		_crew_cabin,
		"CabinAisleInlay",
		Vector3(0.0, 0.51, -3.65),
		Vector3(0.34, 0.03, 12.20),
		_halyard_materials.boarding_route
	)
	_mark_boarding_route_cue(cabin_route_spine, &"cabin_spine")
	var ceiling := _box(_crew_cabin, "CabinCeiling", Vector3.ZERO, Vector3.ONE, _halyard_materials.liner)
	ceiling.mesh = _cabin_pressure_lining_mesh()
	var cabin_window_pane_transforms: Array[Transform3D] = []
	var cabin_window_pane_names := PackedStringArray()
	var crew_seat_leg_transforms: Array[Transform3D] = []
	var crew_seat_leg_names := PackedStringArray()
	var crew_seat_back_transforms: Array[Transform3D] = []
	var crew_seat_back_names := PackedStringArray()
	var cabin_portal_upright_transforms: Array[Transform3D] = []
	var cabin_portal_upright_names := PackedStringArray()
	var cabin_stowage_mesh := _cabin_forward_taper_mesh()
	var seat_shell_mesh := _cabin_seat_shell_mesh()
	for side in [-1.0, 1.0]:
		var side_name := "Port" if side < 0.0 else "Starboard"
		if side < 0.0:
			_port_aperture_box(
				_crew_cabin,
				side_name + "CabinSidewall",
				Vector3(side * 2.46, 1.92, -3.65),
				Vector3(0.18, 2.86, 12.50),
				_halyard_materials.structure,
				Vector2(1.55, AIRSTAIR_Z),
				Vector2(2.10, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH),
				0.18
			)
		else:
			_box(_crew_cabin, side_name + "CabinSidewall", Vector3(side * 2.46, 1.92, -3.65), Vector3(0.18, 2.86, 12.50), _halyard_materials.structure)
		_box(_crew_cabin, side_name + "CabinLightStrip", Vector3(side * 2.29, 2.86, -3.65), Vector3(0.05, 0.055, 11.60), _halyard_materials.interior_light)
		# Inboard faces of the same ten windows. Without these the cabin sidewall
		# is a blank bulkhead: the exterior band is outboard of it, so the first
		# rendered pass produced a passenger cabin with no windows in it.
		for window_index in CABIN_WINDOW_COUNT:
			var window_z := CABIN_WINDOW_FIRST_Z + float(window_index) * CABIN_WINDOW_PITCH
			if side < 0.0 and window_index == 2:
				window_z = -9.55
			elif side < 0.0 and window_index >= 3:
				# Full pressure seals must stay clear of the open airstair aperture.
				window_z += 0.55
			if window_z < -9.80 or window_z > 2.10:
				continue
			var surround := MeshInstance3D.new()
			surround.name = side_name + "CabinWindowSurround%02d" % window_index
			surround.position = Vector3(side * 2.35, 2.35, window_z)
			surround.mesh = _porthole_stock(Vector3(0.13, 0.68, 1.20), true)
			surround.material_override = _halyard_materials.trim
			_crew_cabin.add_child(surround)
			cabin_window_pane_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * 2.34, 2.35, window_z)
			))
			cabin_window_pane_names.append(side_name + "CabinWindowPane%02d" % window_index)
		for panel_index in 6:
			var panel_z := -8.7 + float(panel_index) * 2.05
			if side < 0.0 and absf(panel_z - AIRSTAIR_Z) < 1.7:
				continue
			_box(_crew_cabin, side_name + "CabinLiner%02d" % panel_index, Vector3(side * 2.34, 1.25, panel_z), Vector3(0.08, 0.88, 1.96), _halyard_materials.liner)
		_box(_crew_cabin, side_name + "CabinHandrail", Vector3(side * 2.28, 2.72, -3.65), Vector3(0.09, 0.09, 11.20), _halyard_materials.trim)
		# Six forward-facing crew seats, three a side, either side of a 1.0 m
		# aisle. Anchors are explicit contracts for the multi-crew work.
		for row_index in CREW_SEAT_ROWS.size():
			var seat_root := Node3D.new()
			seat_root.name = side_name + "CrewSeat%02d" % row_index
			seat_root.position = Vector3(side * CREW_SEAT_HALF_SPACING, 0.0, CREW_SEAT_ROWS[row_index])
			_crew_cabin.add_child(seat_root)
			var cushion := _box(seat_root, "SeatBase", Vector3(0.0, 0.92, 0.0), Vector3(0.68, 0.18, 0.76), _halyard_materials.upholstery)
			cushion.mesh = _cabin_cushion_mesh(Vector3(0.68, 0.18, 0.76))
			for arm_side in [-1.0, 1.0]:
				_box(seat_root, "SeatArmrest", Vector3(arm_side * 0.38, 1.19, 0.05), Vector3(0.10, 0.12, 0.65), _halyard_materials.dark)
			var back_shell := MeshInstance3D.new()
			back_shell.name = "SeatBackShell"
			back_shell.position = Vector3(0.0, 1.44, 0.56)
			back_shell.rotation.x = deg_to_rad(8.0)
			back_shell.mesh = seat_shell_mesh
			back_shell.material_override = _halyard_materials.liner
			seat_root.add_child(back_shell)
			var headrest := _box(seat_root, "SeatHeadrest", Vector3(0.0, 1.98, 0.44), Vector3(0.48, 0.26, 0.18), _halyard_materials.upholstery)
			headrest.mesh = _cabin_cushion_mesh(Vector3(0.48, 0.26, 0.18))
			_box(seat_root, "SeatHarness", Vector3(0.0, 1.44, 0.28), Vector3(0.11, 0.66, 0.05), _halyard_materials.accent)
			crew_seat_back_transforms.append(Transform3D(
				Basis.from_euler(Vector3(deg_to_rad(8.0), 0.0, 0.0)),
				seat_root.position + Vector3(0.0, 1.46, 0.40)
			))
			crew_seat_back_names.append(seat_root.name + "/SeatBack")
			crew_seat_leg_transforms.append(Transform3D(
				Basis.IDENTITY,
				seat_root.position + Vector3(0.0, 0.70, 0.10)
			))
			crew_seat_leg_names.append(seat_root.name + "/SeatLeg")
			var anchor := Marker3D.new()
			anchor.name = "CrewSeatAnchor"
			anchor.position = Vector3(0.0, 0.20, -0.04)
			anchor.set_meta("seat_id", StringName("crew_%s_%02d" % [side_name.to_lower(), row_index]))
			seat_root.add_child(anchor)
			_crew_seat_anchors.append(anchor)
			if side < 0.0 and row_index in [0, 1]:
				preload("res://scripts/interaction/ship_crew_seat.gd").install(anchor, self)
		# Overhead stowage above the seat rows. The existing pair retains its exact
		# envelope and node count, but the forward end narrows by
		# 27 cm per side. From either cabin portal that matte convergence identifies
		# the flight-deck direction even when the uniform aisle ribbon is occluded by
		# another crew member. This is visual dressing only: no route, collision,
		# seat, hatch or interaction contract is attached to either locker.
		var stowage := MeshInstance3D.new()
		stowage.name = side_name + "OverheadStowage"
		stowage.position = Vector3(side * 1.86, 2.98, -5.40)
		stowage.mesh = cabin_stowage_mesh
		stowage.material_override = _halyard_materials.liner
		stowage.set_meta("orientation_cue", &"flight_deck_forward")
		_crew_cabin.add_child(stowage)
	# These inboard panes are repeated cabin illumination only. Keeping their
	# batch beneath CrewCabin preserves the moving-interior transform while
	# removing thirteen renderer submissions; the surrounding frames and every
	# physical/semantic cabin node remain independent.
	var cabin_window_pane_mesh := _porthole_stock(Vector3(0.05, 0.48, 1.00), false)
	_multimesh_visual_stock(
		_crew_cabin,
		"CabinInteriorWindowPaneBatch",
		cabin_window_pane_mesh,
		_halyard_materials.window_glow,
		cabin_window_pane_transforms,
		cabin_window_pane_names
	)
	var seat_leg_mesh := ShipChamferedStock.fleet_box_mesh_cached(
		Vector3(0.20, 0.28, 0.20),
		_box_mesh_cache
	)
	_multimesh_visual_stock(
		_crew_cabin,
		"CrewSeatLegBatch",
		seat_leg_mesh,
		_halyard_materials.structure,
		crew_seat_leg_transforms,
		crew_seat_leg_names
	)
	# The six matching seat backs are presentation only. Their seat roots and
	# anchors remain ordinary nodes for occupancy, roles and boarding; this batch
	# solely replaces six identical one-surface renderer submissions with one.
	var seat_back_mesh := _cabin_cushion_mesh(CREW_SEAT_BACK_SIZE)
	_multimesh_visual_stock(
		_crew_cabin,
		"CrewSeatBackBatch",
		seat_back_mesh,
		_halyard_materials.cloth,
		crew_seat_back_transforms,
		crew_seat_back_names
	)
	# Open pressure frames make the forward and aft connections explicit rather
	# than leaving two blank bulkheads.
	for portal_z in [-9.70, 2.50]:
		for side in [-1.0, 1.0]:
			cabin_portal_upright_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * 1.28, 1.90, portal_z)
			))
			cabin_portal_upright_names.append(
				("Forward" if portal_z < 0.0 else "Aft")
					+ ("Port" if side < 0.0 else "Starboard")
					+ "CabinPortalUpright"
			)
		_box(_crew_cabin, "CabinPortalHeader", Vector3(0.0, 3.16, portal_z), Vector3(2.74, 0.22, 0.22), _halyard_materials.accent)
	var cabin_portal_upright_mesh := ShipChamferedStock.fleet_box_mesh_cached(
		CABIN_PORTAL_UPRIGHT_SIZE,
		_box_mesh_cache
	)
	_multimesh_visual_stock(
		_crew_cabin,
		"CabinPortalUprightBatch",
		cabin_portal_upright_mesh,
		_halyard_materials.accent,
		cabin_portal_upright_transforms,
		cabin_portal_upright_names
	)
	_box(_crew_cabin, "CabinFoldingTable", Vector3(0.0, 1.06, -5.40), Vector3(0.90, 0.09, 1.50), _halyard_materials.trim)
	var status_panel := _box(
		_crew_cabin,
		"CabinStatusPanel",
		Vector3(0.0, 2.35, 2.62),
		Vector3(1.00, 0.54, 0.05),
		_materials.display_substrate
	)
	_crew_status_display = HalyardCrewStatusDisplayType.new()
	_crew_status_display.name = "HalyardCrewStatusDisplay"
	status_panel.add_child(_crew_status_display)
	# Threshold plate inside the port hatch. Kept clear of the port seat row. Its
	# cross-aisle branch meets the centre ribbon, so someone boarding sees one
	# continuous destination cue instead of a bright stair ending at a dark deck.
	var airstair_inner_landing := _box(
		_crew_cabin,
		"AirstairInnerLanding",
		Vector3(-2.17, 0.51, AIRSTAIR_Z),
		Vector3(0.94, 0.03, 1.70),
		_halyard_materials.boarding_route
	)
	_mark_boarding_route_cue(airstair_inner_landing, &"port_threshold")
	var airstair_route_branch := _box(
		_crew_cabin,
		"AirstairRouteBranch",
		Vector3(-0.765, 0.51, AIRSTAIR_Z),
		Vector3(1.87, 0.03, 0.34),
		_halyard_materials.boarding_route
	)
	_mark_boarding_route_cue(airstair_route_branch, &"hatch_branch")
	_port_hatch_door = _box(
		_crew_cabin,
		"PortHatchDoor",
		PORT_HATCH_DOOR_CLOSED_POSITION,
		Vector3(0.10, 2.00, 1.80),
		_halyard_materials.dark
	)
	_port_hatch_door_seal = _box(
		_crew_cabin,
		"PortHatchDoorSeal",
		PORT_HATCH_SEAL_CLOSED_POSITION,
		Vector3(0.05, 2.10, 1.90),
		_halyard_materials.accent
	)
	for light_z in [-8.00, -3.65, 0.70]:
		var cabin_light := OmniLight3D.new()
		cabin_light.name = "CabinPracticalLight"
		cabin_light.position = Vector3(0.0, 3.06, light_z)
		cabin_light.light_color = Color("efe5d5")
		cabin_light.light_energy = 0.62
		cabin_light.omni_range = 6.2
		cabin_light.shadow_enabled = true
		_crew_cabin.add_child(cabin_light)


func _build_aft_systems_bay() -> void:
	_aft_systems_bay = Node3D.new()
	_aft_systems_bay.name = "AftSystemsBay"
	_aft_systems_bay.set_meta("space_id", &"aft_systems_bay")
	_walkable_interior.add_child(_aft_systems_bay)
	_box(_aft_systems_bay, "AftBayDeck", Vector3(0.0, 0.41, 5.85), Vector3(4.46, 0.18, 6.50), _halyard_materials.deck)
	_box(_aft_systems_bay, "AftBayCeiling", Vector3(0.0, 3.34, 5.85), Vector3(4.46, 0.16, 6.50), _halyard_materials.cabin_fitting)
	var rack_panel_transforms: Array[Transform3D] = []
	var rack_panel_names := PackedStringArray()
	for side in [-1.0, 1.0]:
		var side_name := "Port" if side < 0.0 else "Starboard"
		_box(_aft_systems_bay, side_name + "AftBaySidewall", Vector3(side * 2.26, 1.92, 5.85), Vector3(0.18, 2.86, 6.50), _halyard_materials.structure)
		# A fold-down bunk each side: this is a crew carrier, and the aft bay is
		# where the off-watch crew are.
		_box(_aft_systems_bay, side_name + "CrewBunk", Vector3(side * 1.62, 1.24, 6.60), Vector3(1.16, 0.16, 2.10), _halyard_materials.cloth)
		_box(_aft_systems_bay, side_name + "BunkFrame", Vector3(side * 1.62, 1.14, 6.60), Vector3(1.24, 0.10, 2.20), _halyard_materials.structure)
		_build_liveaboard_berth(side, side_name)
		_box(_aft_systems_bay, side_name + "BunkCurtainRail", Vector3(side * 1.02, 2.16, 6.60), Vector3(0.07, 0.07, 2.20), _halyard_materials.trim)
		_box(_aft_systems_bay, side_name + "SystemsRack", Vector3(side * 1.80, 2.26, 3.85), Vector3(0.72, 1.80, 1.30), _halyard_materials.locker)
		for panel_index in 3:
			rack_panel_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * 1.42, 1.68 + float(panel_index) * 0.56, 3.85)
			))
			rack_panel_names.append(side_name + "RackPanel%02d" % panel_index)
		_box(_aft_systems_bay, side_name + "AftBayLightStrip", Vector3(side * 2.12, 3.22, 5.85), Vector3(0.05, 0.12, 5.80), _halyard_materials.interior_light)
	# These readouts are fixed luminous rectangles on the rack faces. The actual
	# engineer selection, repair progress, component damage and lifecycle state
	# remain on the ship and its dedicated crew-status display; only the six
	# childless presentation meshes share this moving-interior renderer.
	var rack_panel_mesh := ShipChamferedStock.fleet_box_mesh_cached(
		AFT_RACK_PANEL_SIZE,
		_box_mesh_cache
	)
	_multimesh_visual_stock(
		_aft_systems_bay,
		"AftRackPanelBatch",
		rack_panel_mesh,
		_halyard_materials.display,
		rack_panel_transforms,
		rack_panel_names
	)
	var bay_light := OmniLight3D.new()
	bay_light.name = "AftBayPracticalLight"
	bay_light.position = Vector3(0.0, 3.06, 5.85)
	bay_light.light_color = Color("f2dec3")
	bay_light.light_energy = 0.9
	bay_light.omni_range = 5.0
	bay_light.shadow_enabled = true
	_aft_systems_bay.add_child(bay_light)


func _build_liveaboard_berth(side: float, side_name: String) -> void:
	# Dressing stays inside the existing mattress footprint, leaving the central
	# walk from the flight deck to the pressure hatch unobstructed.
	var linen: Material = _halyard_materials.linen
	var blanket: Material = _halyard_materials.blanket
	var pillow := _box(_aft_systems_bay, side_name + "BunkPillow", Vector3(side * 1.62, 1.40, 7.30), Vector3(0.82, 0.16, 0.38), linen)
	pillow.mesh = _berth_fabric_mesh(&"pillow")
	pillow.rotation.y = side * 0.075
	var cover := _box(_aft_systems_bay, side_name + "BunkBlanket", Vector3(side * 1.62, 1.34, 6.30), Vector3(1.10, 0.07, 1.40), blanket)
	cover.mesh = _berth_fabric_mesh(&"blanket")
	var fold := _box(_aft_systems_bay, side_name + "BunkBlanketFold", Vector3(side * 1.62, 1.38, 6.88), Vector3(1.10, 0.08, 0.19), linen)
	fold.mesh = _berth_fabric_mesh(&"fold")
	# The existing aft practical lights the bedding. These warm emissive reading
	# fixtures share one material and preserve the five-light interior budget.
	_box(_aft_systems_bay, side_name + "ReadingLampHousing", Vector3(side * 2.10, 2.00, 7.30), Vector3(0.12, 0.20, 0.28), _halyard_materials.reading_lamp)
	var berth_label := Label3D.new()
	berth_label.name = side_name + "BerthLabel"
	berth_label.text = "OFF WATCH\n" + side_name.to_upper() + " BERTH"
	berth_label.position = Vector3(side * 2.12, 2.52, 6.65)
	berth_label.rotation.y = -side * PI * 0.5
	berth_label.font_size = 36
	berth_label.pixel_size = 0.0025
	berth_label.modulate = Color("f3dfba")
	berth_label.outline_modulate = Color("172025")
	berth_label.outline_size = 6
	berth_label.double_sided = false
	_aft_systems_bay.add_child(berth_label)
	var berth := Node3D.new()
	berth.name = side_name + "SleepingBerth"
	_aft_systems_bay.add_child(berth)
	ShipBunkType.install_bunk(
		berth, self,
		Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(side * 1.62, 1.32, 5.70)),
		Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * 0.45, 0.52, 6.60)),
		side_name + " berth"
	)


func _build_interior_route_and_markers() -> void:
	# A short same-level bridge joins the crew cabin to the flight deck, so the
	# walk from the airstair to the pilot seat is one continuous deck.
	_box(_walkable_interior, "FlightDeckConnector", Vector3(0.0, 0.41, -10.15), Vector3(2.60, 0.18, 1.30), _halyard_materials.deck)
	var flight_deck_route_inlay := _box(
		_walkable_interior,
		"FlightDeckRouteInlay",
		Vector3(0.0, 0.51, -10.15),
		Vector3(0.34, 0.03, 1.30),
		_halyard_materials.boarding_route
	)
	_mark_boarding_route_cue(flight_deck_route_inlay, &"flight_deck_connector")
	for side in [-1.0, 1.0]:
		_box(_walkable_interior, "FlightDeckConnectorRail", Vector3(side * 1.34, 1.55, -10.15), Vector3(0.11, 2.10, 1.26), _halyard_materials.structure)

	_interior_access_marker = Marker3D.new()
	_interior_access_marker.name = "InteriorAccessMarker"
	_interior_access_marker.position = Vector3(-4.55, -1.12, AIRSTAIR_Z)
	_interior_access_marker.rotation.y = PI * 0.5
	_interior_access_marker.set_meta("route_id", &"port_airstair")
	_walkable_interior.add_child(_interior_access_marker)
	_interior_deck_marker = Marker3D.new()
	_interior_deck_marker.name = "InteriorDeckMarker"
	_interior_deck_marker.position = Vector3(-1.75, 0.64, AIRSTAIR_Z)
	_interior_deck_marker.rotation.y = PI * 0.5
	_interior_deck_marker.set_meta("space_id", &"crew_cabin")
	_walkable_interior.add_child(_interior_deck_marker)
	_interior_exit_marker = Marker3D.new()
	_interior_exit_marker.name = "InteriorExitMarker"
	_interior_exit_marker.position = Vector3(-5.20, -1.12, AIRSTAIR_Z)
	_interior_exit_marker.rotation.y = PI * 0.5
	_walkable_interior.add_child(_interior_exit_marker)
	# The standing pose used when the pilot leaves the seat away from a berth. A
	# real ship-local marker rather than a computed offset, so the cabin route,
	# the containment recall and the re-boarding prompt all name one place.
	_cabin_stand_marker = Marker3D.new()
	_cabin_stand_marker.name = "CabinStandMarker"
	_cabin_stand_marker.position = CABIN_STAND_LOCAL_ORIGIN
	_cabin_stand_marker.rotation.y = CABIN_STAND_LOCAL_YAW
	_cabin_stand_marker.set_meta("space_id", &"cabin_stand")
	_walkable_interior.add_child(_cabin_stand_marker)

	# Direct CharacterBody collision shapes make the interior physically
	# walkable; this volume drives production MovingInteriorFrame occupancy while
	# keeping every occupant in the same world-space scene.
	_occupant_volume = Area3D.new()
	_occupant_volume.name = "InteriorOccupantVolume"
	_occupant_volume.collision_layer = PhysicsLayers.INTERACTABLE_AREA_LAYER
	_occupant_volume.collision_mask = PhysicsLayers.PLAYER_BODY_LAYER
	_occupant_volume.monitoring = true
	_occupant_volume.monitorable = false
	_occupant_volume.set_meta("ship_local_bounds", INTERIOR_BOUNDS)
	_walkable_interior.add_child(_occupant_volume)
	var volume_shape := CollisionShape3D.new()
	volume_shape.name = "InteriorBoundsShape"
	volume_shape.position = INTERIOR_BOUNDS.get_center()
	var box := BoxShape3D.new()
	box.size = INTERIOR_BOUNDS.size
	volume_shape.shape = box
	_occupant_volume.add_child(volume_shape)


func _mark_boarding_route_cue(cue: Node3D, route_segment: StringName) -> void:
	if cue == null:
		return
	cue.set_meta("presentation_only", true)
	cue.set_meta("route_id", &"port_airstair_to_flight_deck")
	cue.set_meta("route_segment", route_segment)
	cue.set_meta("historically_authenticated_layout", false)


func _build_propulsion_and_gear() -> void:
	# Transverse tail yoke carrying four engines in one row. No other craft in
	# the fleet puts its propulsion on a single lateral bar; the Jovian's quad is
	# a stacked 2x2 box and the fighters are paired on the hull.
	# The yoke stands clear aft of the pressure hull. On the first rendered pass
	# it sat at z 9.90, half buried behind the aft hull, and from abeam the craft
	# read as one engine on a stick instead of four engines on a bar.
	_manufactured_loft(_halyard_visual, "TailYoke", Vector3(0.0, 1.55, 0.0),
		PackedVector3Array([Vector3(1.80, 0.30, 9.8), Vector3(4.70, 0.52, 10.9), Vector3(4.70, 0.48, 11.65), Vector3(3.90, 0.30, 12.0)]), _halyard_materials.structure)
	# Pressed crown follows the swept casting instead of bridging it with a
	# rectangular rail. The forward marking is inset into its narrow throat.
	_manufactured_loft(_halyard_visual, "TailYokeCap", Vector3(0.0, 2.20, 0.0),
		PackedVector3Array([Vector3(1.72, 0.07, 9.84), Vector3(4.48, 0.16, 10.92), Vector3(4.28, 0.16, 11.82), Vector3(3.88, 0.06, 11.98)]), _halyard_materials.hull_shade)
	_manufactured_loft(_halyard_visual, "TailYokeBand", Vector3(0.0, 1.75, 0.0),
		PackedVector3Array([Vector3(1.74, 0.08, 9.79), Vector3(2.07, 0.10, 9.94), Vector3(2.10, 0.08, 10.02)]), _halyard_materials.accent)
	_engine_damage_vane_material = _halyard_materials.damage_vane as StandardMaterial3D
	_engine_damage_vane = _box(
		_halyard_visual,
		"EngineDamageIsolationVane",
		ENGINE_DAMAGE_VANE_NOMINAL_POSITION,
		ENGINE_DAMAGE_VANE_SIZE,
		_engine_damage_vane_material,
		Vector3(90.0, 0.0, 0.0)
	)
	_engine_damage_vane.set_meta(&"presentation_only", true)
	_engine_damage_vane.set_meta(&"damage_component_id", ShipComponentDamage.COMPONENT_ENGINE_BAY)
	_engine_damage_vane.set_meta(&"damage_authority", false)
	_engine_damage_vane.set_meta(&"repair_authority", false)
	_engine_damage_vane.set_meta(&"seat_authority", false)
	_engine_damage_vane.set_meta(&"animated", false)
	_engine_damage_vane.set_meta(&"uses_timer", false)
	_engine_damage_vane.set_meta(&"damage_state", &"nominal")
	for side in [-1.0, 1.0]:
		var side_name := "Port" if side < 0.0 else "Starboard"
		if side > 0.0:
			# Mirrored castings retain the port side's mesh/material resources.
			for part in ["YokePylon", "YokeBrace", "YokeTipFairing"]:
				var mirrored := _halyard_visual.get_node("Port" + part).duplicate() as MeshInstance3D
				mirrored.name = side_name + part
				mirrored.position.x = -mirrored.position.x
				mirrored.rotation_degrees.y = -mirrored.rotation_degrees.y
				_halyard_visual.add_child(mirrored)
			continue
		_manufactured_loft(_halyard_visual, side_name + "YokePylon", Vector3(side * 1.35, 1.55, 0.0),
			PackedVector3Array([Vector3(0.22, 0.28, 8.90), Vector3(0.32, 0.42, 9.25), Vector3(0.30, 0.42, 10.66), Vector3(0.22, 0.30, 11.50)]), _halyard_materials.structure)
		var brace := _manufactured_loft(_halyard_visual, side_name + "YokeBrace", Vector3(side * 3.10, 1.20, 10.30),
			PackedVector3Array([Vector3(0.20, 0.15, -1.80), Vector3(0.30, 0.23, -1.50), Vector3(0.30, 0.23, 1.40), Vector3(0.21, 0.16, 1.80)]), _halyard_materials.structure)
		brace.rotation_degrees.y = side * 64.0
		_manufactured_loft(_halyard_visual, side_name + "YokeTipFairing", Vector3(side * 4.72, 1.55, 0.0),
			PackedVector3Array([Vector3(0.10, 0.35, TAIL_YOKE_Z - 0.80), Vector3(0.20, 0.58, TAIL_YOKE_Z - 0.46), Vector3(0.20, 0.58, TAIL_YOKE_Z + 0.40), Vector3(0.11, 0.36, TAIL_YOKE_Z + 0.80)]), _halyard_materials.hull_olive)
	var nozzle_mesh := _engine_nozzle_mesh()
	for engine_index in 4:
		var offsets := [-3.75, -1.45, 1.45, 3.75]
		var engine_x: float = offsets[engine_index]
		var prefix := "Engine%02d" % engine_index
		_manufactured_loft(_halyard_visual, prefix + "Housing", Vector3(engine_x, 1.55, 0.0),
			PackedVector3Array([Vector3(0.50, 0.50, 10.70), Vector3(0.67, 0.67, 10.98), Vector3(0.81, 0.81, 11.48), Vector3(0.83, 0.83, 11.76), Vector3(0.83, 0.83, 12.62), Vector3(0.81, 0.81, 13.02), Vector3(0.80, 0.80, 13.28)]), _halyard_materials.hull_shade, 32, 0.86)
		var collar := MeshInstance3D.new()
		collar.name = prefix + "Collar"
		collar.position = Vector3(engine_x, 1.55, 13.36)
		collar.mesh = nozzle_mesh
		_halyard_visual.add_child(collar)
		var core := _cylinder(_halyard_visual, prefix + "Core", Vector3(engine_x, 1.55, 13.56), 0.48, 0.18, _halyard_materials.engine, Vector3(90.0, 0.0, 0.0))
		_engine_cores.append(core)
		var plume := _cylinder(_halyard_visual, prefix + "Plume", Vector3(engine_x, 1.55, 14.02), 0.32, 0.94, _halyard_materials.engine, Vector3(90.0, 0.0, 0.0))
		EngineExhaustPresentation.install(plume, Vector3.UP, true)
		_engine_plumes.append(plume)
		var light := OmniLight3D.new()
		light.name = prefix + "Light"
		light.position = Vector3(engine_x, 1.55, 13.75)
		light.light_color = ENGINE_CYAN
		light.light_energy = 0.0
		light.omni_range = 7.0
		light.shadow_enabled = false
		_halyard_visual.add_child(light)
		_halyard_engine_lights.append(light)

	_build_engine_service_fitout()

	# Shared fleet navigation convention: red to port, green to starboard.
	_box(_halyard_visual, "PortNavLight", Vector3(-4.96, 1.55, TAIL_YOKE_Z), Vector3(0.16, 0.34, 0.60), _halyard_materials.nav_red)
	_box(_halyard_visual, "StarboardNavLight", Vector3(4.96, 1.55, TAIL_YOKE_Z), Vector3(0.16, 0.34, 0.60), _halyard_materials.nav_green)
	_box(_halyard_visual, "PortForwardNavLight", Vector3(-2.30, 1.85, -13.62), Vector3(0.24, 0.24, 0.16), _halyard_materials.nav_red)
	_box(_halyard_visual, "StarboardForwardNavLight", Vector3(2.30, 1.85, -13.62), Vector3(0.24, 0.24, 0.16), _halyard_materials.nav_green)

	# Four landing legs on a 10 m wheelbase, deliberately short enough that all
	# four feet sit inside the 12 m Fleet Dock 02 slab (0.8 m and 1.2 m of slab
	# to spare fore and aft) while the bow collar and the tail yoke overhang it,
	# the way a long aircraft overhangs its stand.
	var gear_strut_mesh := _landing_gear_casting_mesh([
		Vector3(0.16, -0.44, 0.16), Vector3(0.18, -0.39, 0.18),
		Vector3(0.125, -0.28, 0.125), Vector3(0.125, 0.25, 0.125),
		Vector3(0.23, 0.32, 0.23), Vector3(0.23, 0.40, 0.23),
		Vector3(0.18, 0.44, 0.18),
	])
	var gear_damper_transforms: Array[Transform3D] = []
	var gear_damper_names := PackedStringArray()
	var gear_foot_transforms: Array[Transform3D] = []
	var gear_foot_names := PackedStringArray()
	for side in [-1.0, 1.0]:
		for leg_z in [-5.20, 4.80]:
			var leg_name := ("Port" if side < 0.0 else "Starboard") + ("Forward" if leg_z < 0.0 else "Aft")
			var strut := MeshInstance3D.new()
			strut.name = leg_name + "GearStrut"
			strut.mesh = gear_strut_mesh
			strut.material_override = _halyard_materials.dark
			strut.position = Vector3(side * 1.95, -0.37, leg_z)
			strut.rotation.z = side * deg_to_rad(-6.0)
			strut.set_meta("visual_only", true)
			_halyard_visual.add_child(strut)
			gear_foot_transforms.append(Transform3D(
				Basis.IDENTITY,
				Vector3(side * 2.08, -0.98, leg_z)
			))
			gear_foot_names.append(leg_name + "GearFoot")
			gear_damper_transforms.append(Transform3D(Basis.IDENTITY, Vector3(side * 1.78, -0.19, leg_z)))
			gear_damper_names.append(leg_name + "GearDamper")
	# These four landing pads are visual-only siblings with one equal mesh and
	# material. Their authored identities and transforms remain on the batch for
	# inspection; the unchanged LandingGearCollision still owns physical contact.
	# A continuous casting rolls the sole into a recessed shoulder, then rises
	# into the strut shoe. Its underside and plan extents retain pad contact;
	# the raised shoe closes the old gap beneath the load-bearing strut.
	var gear_foot_mesh := _landing_gear_casting_mesh([
		Vector3(0.55, -0.10, 0.775), Vector3(0.60, -0.06, 0.825),
		Vector3(0.60, 0.025, 0.825), Vector3(0.53, 0.10, 0.755),
		Vector3(0.43, 0.075, 0.60), Vector3(0.30, 0.24, 0.28),
		Vector3(0.23, 0.29, 0.23),
	])
	_multimesh_visual_stock(
		_halyard_visual,
		"LandingGearFootBatch",
		gear_foot_mesh,
		_halyard_materials.structure,
		gear_foot_transforms,
		gear_foot_names
	)
	# The four dampers are immutable visual trim. Landing contact and collision
	# remain owned by LandingGearCollision, so this retains every physical gear
	# contract while replacing four identical renderer submissions with one.
	var gear_damper_mesh := StationSurfaceKit.chamfered_cylinder_mesh_cached(
		GEAR_DAMPER_RADIUS, GEAR_DAMPER_RADIUS, GEAR_DAMPER_HEIGHT, 32,
		_chamfered_cylinder_cache, ShipSurfaceDetail.CYLINDER_WALL_RINGS,
		true, true, _halyard_materials.accent
	)
	_multimesh_visual_stock(
		_halyard_visual,
		"LandingGearDamperBatch",
		gear_damper_mesh,
		_halyard_materials.accent,
		gear_damper_transforms,
		gear_damper_names
	)


## Closed eight-sided horizontal sections give cast gear hardware broad flats
## and bevelled corners. Adjacent rings share a contour: no stacked tile trim.
func _landing_gear_casting_mesh(sections: Array[Vector3]) -> ArrayMesh:
	var perimeter := PackedVector2Array([
		Vector2(-0.72, -1.0), Vector2(0.72, -1.0),
		Vector2(1.0, -0.72), Vector2(1.0, 0.72),
		Vector2(0.72, 1.0), Vector2(-0.72, 1.0),
		Vector2(-1.0, 0.72), Vector2(-1.0, -0.72),
	])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in sections.size() - 1:
		var low := sections[ring]
		var high := sections[ring + 1]
		for index in perimeter.size():
			var a := perimeter[index]
			var b := perimeter[(index + 1) % perimeter.size()]
			_skin_quad(tool, Vector3(a.x * low.x, low.y, a.y * low.z),
				Vector3(a.x * high.x, high.y, a.y * high.z),
				Vector3(b.x * high.x, high.y, b.y * high.z),
				Vector3(b.x * low.x, low.y, b.y * low.z))
	for end in [0, sections.size() - 1]:
		var section := sections[end]
		for index in perimeter.size():
			var a := perimeter[index]
			var b := perimeter[(index + 1) % perimeter.size()]
			tool.set_normal(Vector3.DOWN if end == 0 else Vector3.UP)
			for point in ([Vector2.ZERO, b, a] if end == 0 else [Vector2.ZERO, a, b]):
				tool.set_uv(point)
				tool.add_vertex(Vector3(point.x * section.x, section.y, point.y * section.z))
	return tool.commit()


## Four removable cooling cassettes per nacelle, retaining straps and attached
## supply covers make the transverse engine row read as serviced machinery.
## Hardware stands proud of the nacelles within the overall craft clearances
## and is merged by finish. Cores, plumes and the damage vane stay separate.
func _build_engine_service_fitout() -> void:
	var fittings := {}
	var ring_stocks := {}
	for engine_x: float in [-3.75, -1.45, 1.45, 3.75]:
		# The aft retaining strap sits ahead of the open nozzle. Its split clamp
		# and fasteners make the casing joint readable without sealing the throat.
		_fitout_ring(fittings, "accent", Vector3(engine_x, 1.55, 12.97), 0.82, 0.89, ring_stocks)
		_fitout_ring(fittings, "trim", Vector3(engine_x, 1.55, 13.00), 0.84, 0.90, ring_stocks)
		for angle: float in [0.0, PI * 0.5, PI, PI * 1.5]:
			var radial := Vector3(sin(angle), cos(angle), 0.0)
			var tangent := Vector3(cos(angle), -sin(angle), 0.0)
			var origin := Vector3(engine_x, 1.55, 12.48)
			var rotation_value := Vector3(0.0, 0.0, -angle)
			# An actual recessed dark channel, bordered by raised rails, carries
			# angled cooling vanes with visible air gaps between them.
			_fitout_stock(fittings, "dark", origin + radial * 0.84,
				Vector3(0.58, 0.065, 0.85), rotation_value)
			for edge: float in [-1.0, 1.0]:
				_fitout_stock(fittings, "hull_olive", origin + radial * 0.87 + tangent * edge * 0.31,
					Vector3(0.065, 0.08, 0.92), rotation_value)
			for fin in 7:
				var fin_origin := origin + radial * 0.895 + Vector3(0.0, 0.0, -0.33 + float(fin) * 0.11)
				_fitout_stock(fittings, "trim", fin_origin, Vector3(0.54, 0.045, 0.065),
					Vector3(0.30, 0.0, -angle))
			# A captive clamp bridges the rear strap; the dark centre separates
			# its two ears and is large enough to read beside the cooling cassette.
			_fitout_stock(fittings, "dark", Vector3(engine_x, 1.55, 13.0) + radial * 0.90,
				Vector3(0.23, 0.065, 0.22), rotation_value)
			for edge: float in [-1.0, 1.0]:
				_fitout_stock(fittings, "trim", Vector3(engine_x, 1.55, 13.0) + radial * 0.94 + tangent * edge * 0.078,
					Vector3(0.055, 0.045, 0.16), rotation_value)
		# Paired rigid supply covers bridge the casting onto each cooling deck.
		# Their forward ends are seated in the yoke cap, aft ends on the nacelle.
		for offset: float in [-0.19, 0.19]:
			_fitout_stock(fittings, "dark", Vector3(engine_x + offset, 2.37, 11.65),
				Vector3(0.13, 0.11, 0.94))
			_fitout_stock(fittings, "trim", Vector3(engine_x + offset, 2.43, 11.65),
				Vector3(0.07, 0.05, 0.85))
			for saddle_z: float in [11.34, 11.94]:
				_fitout_stock(fittings, "hull_olive", Vector3(engine_x + offset, 2.45, saddle_z),
					Vector3(0.20, 0.055, 0.085))
	_finish_fitout(_halyard_visual, fittings, "EngineServiceHardware")


func _on_halyard_component_damage_changed(
		component_id: StringName,
		_state: int,
		_integrity: float
	) -> void:
	if component_id == ShipComponentDamage.COMPONENT_ENGINE_BAY:
		_sync_engine_damage_vane()


## Reads the inherited component ledger and presents one of three static poses.
## Impairment raises the isolation vane; failure slumps that same vane toward
## starboard while retaining its physical hinge. This makes failure readable in
## silhouette without allocating another renderer, light, particle, or timer.
## This observer never changes health, repair, seats, collision, or component
## state, and does no per-frame work.
func _sync_engine_damage_vane() -> void:
	if not is_instance_valid(_engine_damage_vane) or _engine_damage_vane_material == null:
		return
	var state := ShipComponentDamage.ComponentState.NOMINAL
	var model := get_component_damage()
	if model != null and model.is_configured():
		state = model.get_component_state(ShipComponentDamage.COMPONENT_ENGINE_BAY)
	var damaged := state in [
		ShipComponentDamage.ComponentState.IMPAIRED,
		ShipComponentDamage.ComponentState.FAILED,
	]
	if state == ShipComponentDamage.ComponentState.FAILED:
		var failed_rotation := Vector3(
			0.0, 0.0, deg_to_rad(ENGINE_DAMAGE_VANE_FAILED_ROLL_DEGREES)
		)
		# The renderer rotates around its centre. Offset that centre from the
		# authored hinge by the rotated half-height so the lower edge remains
		# mechanically attached in both upright states.
		_engine_damage_vane.rotation = failed_rotation
		_engine_damage_vane.position = ENGINE_DAMAGE_VANE_HINGE + (
			Basis.from_euler(failed_rotation)
			* Vector3(0.0, ENGINE_DAMAGE_VANE_SIZE.y * 0.5, 0.0)
		)
	elif damaged:
		_engine_damage_vane.position = ENGINE_DAMAGE_VANE_DAMAGED_POSITION
		_engine_damage_vane.rotation = Vector3.ZERO
	else:
		_engine_damage_vane.position = ENGINE_DAMAGE_VANE_NOMINAL_POSITION
		_engine_damage_vane.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	var colour := ENGINE_DAMAGE_VANE_RED \
		if state == ShipComponentDamage.ComponentState.FAILED \
		else ENGINE_DAMAGE_VANE_AMBER
	_engine_damage_vane_material.albedo_color = colour
	_engine_damage_vane.set_meta(
		&"damage_state",
		ShipComponentDamage.state_id_for(state) if damaged else &"nominal"
	)


func _replace_collision_and_markers() -> void:
	for child in get_children():
		if child is CollisionShape3D:
			remove_child(child)
			child.queue_free()
	# Three walkable deck plates. Their footprints join without a gap, so the
	# walk from the airstair to the pilot seat never crosses a hole.
	_add_box_collision("CockpitDeckCollision", Vector3(0.0, 0.38, -11.60), Vector3(3.90, 0.24, 3.40))
	_add_box_collision("CabinDeckCollision", Vector3(0.0, 0.38, -3.65), Vector3(4.90, 0.24, 12.50))
	_add_box_collision("AftBayDeckCollision", Vector3(0.0, 0.38, 5.85), Vector3(4.50, 0.24, 6.50))
	# The pressure hull itself. The interior is enclosed by real geometry, not by
	# the containment guard alone.
	_add_box_collision("HullCrownCollision", Vector3(0.0, 3.62, -1.20), Vector3(5.30, 0.90, 18.80))
	# HALYARD-DECK-002: the original continuous port wall ran straight across the
	# visible airstair hatch.  Split it around that existing opening instead of
	# weakening the pressure hull elsewhere.  The two retained segments preserve
	# fall protection on both sides of the stair while the player can cross from
	# the real ramp collider to the real cabin deck.
	var port_wall_min_z := -10.60
	var port_wall_max_z := 8.20
	var hatch_min_z := AIRSTAIR_Z - PORT_AIRSTAIR_HATCH_APERTURE_WIDTH * 0.5
	var hatch_max_z := AIRSTAIR_Z + PORT_AIRSTAIR_HATCH_APERTURE_WIDTH * 0.5
	_add_box_collision(
		"PortHullWallForwardCollision",
		Vector3(-2.58, 1.95, (port_wall_min_z + hatch_min_z) * 0.5),
		Vector3(0.28, 2.90, hatch_min_z - port_wall_min_z)
	)
	_add_box_collision(
		"PortHullWallAftCollision",
		Vector3(-2.58, 1.95, (hatch_max_z + port_wall_max_z) * 0.5),
		Vector3(0.28, 2.90, port_wall_max_z - hatch_max_z)
	)
	# The visible hatch is not collision-free dressing: this box matches the
	# door leaf and slides into the same aft wall pocket with the inherited
	# canopy fraction. It grants no new boarding or canopy authority.
	_port_hatch_blocker = _add_box_collision(
		"PortHatchDoorCollision",
		PORT_HATCH_DOOR_CLOSED_POSITION,
		PORT_HATCH_BLOCKER_SIZE
	)
	_sync_port_hatch_open_fraction(1.0 if is_canopy_open() else 0.0)
	_add_box_collision("StarboardHullWallCollision", Vector3(2.58, 1.95, -1.20), Vector3(0.28, 2.90, 18.80))
	_add_box_collision("VentralHullCollision", Vector3(0.0, 0.04, -1.20), Vector3(5.20, 0.78, 18.80))
	# The nose is a shell around the flight deck, so its collision is roof and
	# belly rather than one solid block; the port and starboard flight-deck walls
	# below close the remaining two sides.
	_add_box_collision("NoseRoofCollision", Vector3(0.0, 3.02, -11.95), Vector3(4.35, 0.44, 3.10))
	_add_box_collision("NoseBellyCollision", Vector3(0.0, -0.06, -11.95), Vector3(4.35, 0.62, 3.10))
	_add_box_collision("CockpitForwardWallCollision", Vector3(0.0, 1.85, -13.40), Vector3(3.60, 2.60, 0.24))
	for side in [-1.0, 1.0]:
		# The flight deck has a floor; it needs sides too, because a crew member
		# can now walk on to it and an unenclosed deck edge is a way out of a
		# pressurised hull.
		_add_box_collision(
			("Port" if side < 0.0 else "Starboard") + "CockpitSidewallCollision",
			Vector3(side * 2.10, 1.75, -11.60),
			Vector3(0.24, 2.60, 3.40)
		)
	_add_box_collision("AftHullCollision", Vector3(0.0, 1.85, 8.90), Vector3(4.35, 2.85, 1.65))
	_add_box_collision("AftPressureWallCollision", Vector3(0.0, 1.85, 9.72), Vector3(4.60, 2.60, 0.28))
	_add_box_collision("BowCollarCollision", Vector3(0.0, 1.85, -13.55), Vector3(5.30, 5.30, 0.60))
	_add_box_collision("TailYokeCollision", Vector3(0.0, 1.55, TAIL_YOKE_Z), Vector3(9.60, 1.15, 1.40))
	for side in [-1.0, 1.0]:
		_add_box_collision(
			("Port" if side < 0.0 else "Starboard") + "EngineCollision",
			Vector3(side * 2.60, 1.55, 12.70),
			Vector3(3.40, 1.60, 3.60)
		)
	_add_box_collision("LandingGearCollision", Vector3(0.0, -0.73, -0.60), Vector3(5.00, 0.70, 12.00))
	# The airstair is a real sloped ship-owned collider aligned with its visual.
	_add_airstair_wedge_collision("PortAirstairCollision", -4.35, -2.62, -1.08, -1.08, 0.52, AIRSTAIR_Z, 0.85)

	var boarding := get_node_or_null("BoardingPoint") as Marker3D
	var exit := get_node_or_null("ExitPoint") as Marker3D
	var left_muzzle := get_node_or_null("LeftMuzzle") as Marker3D
	var right_muzzle := get_node_or_null("RightMuzzle") as Marker3D
	# Boarding is from the port side, on the flat deck outboard of the airstair
	# rather than on the ramp itself, at the craft-local y of the parked contact
	# plane so the marker sits on the apron the crew member is standing on.
	if boarding != null:
		boarding.position = Vector3(-4.90, LANDING_CONTACT_Y, AIRSTAIR_Z)
	if exit != null:
		exit.position = Vector3(-5.60, LANDING_CONTACT_Y, AIRSTAIR_Z)
		exit.rotation.y = -PI * 0.5
	if left_muzzle != null:
		left_muzzle.position = DEFENSIVE_MUZZLE_POSITIONS[0]
	if right_muzzle != null:
		right_muzzle.position = DEFENSIVE_MUZZLE_POSITIONS[1]
	var boarding_area := get_node_or_null("ShipBoardingArea") as Area3D
	if boarding_area != null:
		boarding_area.position = Vector3(-4.90, LANDING_CONTACT_Y + 0.50, AIRSTAIR_Z)
		_add_deck_approach_range(boarding_area)
	var camera_rig := get_node_or_null("CameraRig") as Node3D
	if camera_rig != null:
		camera_rig.position = Vector3(0.0, 3.60, 8.20)


## HALYARD-BOARDING-001. The fleet-wide boarding volume is one 4.5 m sphere on
## the craft's own boarding marker, and on a 28.35 m transport that is not a
## marker in the wrong place — it is a marker of the wrong *size*.
##
## This craft's marker is correctly sited: local (-4.90, -0.58, -4.80), out on the
## port lane 2.18 m clear of the port hull wall, at the foot of the airstair the
## crew actually board by. Nothing is wrong with it. But a 4.5 m sphere there
## covers world z = 44.0 … 53.0 of a craft that runs z = 39.45 … 67.8. The whole
## aft two thirds of the hull and the entire starboard flank fall outside it, and
## the ring sample over the live berth measured the result exactly: 5 of 14
## standable points around the parked craft offered the prompt, and every silent
## one was aft of the wing or on the wrong side.
##
## Proportion is the whole of it. The same 4.5 m sphere on the 12.2 m Arrow
## reaches nose to tail; here it reaches 32% of the length. So the sphere is left
## exactly as inherited — it is a published fleet-wide contract that
## `boarding_accessibility_test` pins by name at `BoardingRange` — and a
## craft-shaped approach volume is added beside it, as the Arrow's pass did.
##
## Sized to the craft plus a walk-up margin, not to the deck — the same rule the
## Arrow's `ArrowApproachRange` was cut to, and it matters here because the deck
## is now 34.4 m long and a volume sized to *that* would prompt from the far side
## of the comb trunk, twenty metres from the hatch.
##
## Half extents 4.6 laterally and 12.0 along the hull, against a hull of 4.8 and
## 14.5. With the production player's own 2.35 m interaction sphere that reaches
## 6.95 and 14.35, which covers the full 12 m width of the pad (half extent 6.0)
## on both flanks, the whole tail apron, and the deck ahead of the bow collar,
## whose forward face stands at local z = -14.15. It is centred on the hull, not
## on the marker, expressed relative to the area's offset so the marker keeps
## publishing the same world position and `get_boarding_position()` is untouched.
##
## What it deliberately does not reach is the outer 2.65 m of the nose apron and
## the outer 3.05 m of the comb trunk. Those are the walk-up: a player coming
## down the trunk to dock 02 crosses into the prompt 2.37 m after they start,
## which is what `fleet_role_differentiation_test` now stages and measures.
##
## Laterally it stops short of both neighbours: it reaches x = 43.95 against dock
## 03's slab at 46.0 and x = 30.05 against dock 01's at 28.0, so it cannot put
## this craft's prompt on the Zenith's pad.
func _add_deck_approach_range(boarding_area: Area3D) -> void:
	var existing := boarding_area.get_node_or_null("HalyardApproachRange")
	if existing != null:
		boarding_area.remove_child(existing)
		existing.queue_free()
	var approach := CollisionShape3D.new()
	approach.name = "HalyardApproachRange"
	var shape := BoxShape3D.new()
	shape.size = Vector3(9.2, 3.6, 24.0)
	approach.shape = shape
	approach.position = -boarding_area.position
	boarding_area.add_child(approach)


func _add_box_collision(
		node_name: String,
		collision_position: Vector3,
		size: Vector3,
		rotation_value := Vector3.ZERO
	) -> CollisionShape3D:
	var collision := CollisionShape3D.new()
	collision.name = node_name
	collision.position = collision_position
	collision.rotation = rotation_value
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	add_child(collision)
	return collision


func _add_airstair_wedge_collision(
		node_name: String,
		outer_x: float,
		inner_x: float,
		bottom_y: float,
		outer_top_y: float,
		inner_top_y: float,
		center_z: float,
		half_width_z: float
	) -> CollisionShape3D:
	var collision := CollisionShape3D.new()
	collision.name = node_name
	var shape := ConvexPolygonShape3D.new()
	shape.points = PackedVector3Array([
		Vector3(outer_x, bottom_y, center_z - half_width_z),
		Vector3(outer_x, outer_top_y, center_z - half_width_z),
		Vector3(inner_x, bottom_y, center_z - half_width_z),
		Vector3(inner_x, inner_top_y, center_z - half_width_z),
		Vector3(outer_x, bottom_y, center_z + half_width_z),
		Vector3(outer_x, outer_top_y, center_z + half_width_z),
		Vector3(inner_x, bottom_y, center_z + half_width_z),
		Vector3(inner_x, inner_top_y, center_z + half_width_z),
	])
	collision.shape = shape
	add_child(collision)
	return collision


func _bind_optional_interior_frame() -> void:
	_moving_interior_component = get_node_or_null("MovingInteriorFrame") as MovingInteriorFrame
	if _moving_interior_component == null:
		_moving_interior_component = MovingInteriorFrame.new()
		_moving_interior_component.name = "MovingInteriorFrame"
		add_child(_moving_interior_component)
	_moving_interior_component.set_meta("frame_id", &"halyard_walkable_interior")
	# The volume is built after the pre-authored coordinator has run `_ready`, so
	# enable automatic monitoring before configure and let both signal wiring and
	# existing-overlap registration be active immediately.
	_moving_interior_component.auto_register_from_volume = true
	_moving_interior_component.configure(self, INTERIOR_BOUNDS, _occupant_volume)
	if not _moving_interior_component.occupant_registered.is_connected(_on_interior_occupant_registered):
		_moving_interior_component.occupant_registered.connect(_on_interior_occupant_registered)
	if not _moving_interior_component.occupant_unregistered.is_connected(_on_interior_occupant_unregistered):
		_moving_interior_component.occupant_unregistered.connect(_on_interior_occupant_unregistered)
	_sync_interior_occupant_collision()
	_moving_interior_component.call_deferred("_register_existing_overlaps")


func _on_interior_occupant_registered(_occupant: Node3D) -> void:
	_sync_interior_occupant_collision()


func _on_interior_occupant_unregistered(
		_occupant: Node3D,
		_exit_velocity: Vector3,
		_reason: StringName
	) -> void:
	_sync_interior_occupant_collision()


func _sync_interior_occupant_collision() -> void:
	_interior_occupant_count = (
		_moving_interior_component.get_occupant_count()
		if _moving_interior_component != null
		else 0
	)
	if is_destroyed():
		# A destroyed hull owns layer 0 / mask 0. Never re-arm it from here.
		return
	# A crew member standing on this ship's own deck must stop being an obstacle
	# to this ship's own `move_and_slide()` while it is under way. Counting
	# rather than latching keeps that correct for more than one occupant, which
	# is the point of a crew transport.
	collision_mask = (
		PhysicsLayers.SHIP_BODY_MASK & ~PhysicsLayers.PLAYER
		if _interior_occupant_count > 0
		else PhysicsLayers.SHIP_BODY_MASK
	)


func _set_interior_operational(enabled: bool) -> void:
	if not enabled:
		_clear_passenger_ping_markers(&"interior_unavailable")
		_clear_loadmaster_manifest(&"interior_unavailable")
		_passenger_ping_cooldowns.clear()
		_gunner_role_cooldowns.clear()
		_clear_gunner_target_selection(&"interior_unavailable")
		_clear_engineer_component_selection(&"interior_unavailable")
		_clear_pilot_command(&"interior_unavailable")
		if _crew_status_display != null and is_instance_valid(_crew_status_display):
			_clear_engineer_status_display_lifecycle()
	if _walkable_interior != null:
		_walkable_interior.visible = enabled
	if _occupant_volume != null:
		_occupant_volume.set_deferred(&"monitoring", enabled)
		for child in _occupant_volume.get_children():
			if child is CollisionShape3D:
				(child as CollisionShape3D).set_deferred(&"disabled", not enabled)
	if not enabled and _moving_interior_component != null:
		_moving_interior_component.clear_occupants(true, &"ship_destroyed")
	_sync_interior_occupant_collision()
	if enabled:
		refresh_crew_status_display()


func _cleanup_detached_passenger_pings() -> void:
	var tagged_occupancy_present := _cleanup_detached_crew_role_occupants()
	if _passenger_ping_markers.is_empty() \
			and _loadmaster_manifest_receipt.is_empty() \
			and _gunner_target_selection.is_empty() \
			and _engineer_component_selection.is_empty() \
			and _pilot_command_state.is_empty() \
			and not tagged_occupancy_present:
		return
	if _crew_role_authority == null:
		_clear_passenger_ping_markers(&"authority_detached")
		_clear_loadmaster_manifest(&"authority_detached")
		_clear_gunner_target_selection(&"authority_detached")
		_clear_engineer_component_selection(&"authority_detached")
		_clear_pilot_command(&"authority_detached")
		return
	var detached: Array[Dictionary] = []
	for marker_variant in _passenger_ping_markers.values():
		var marker := marker_variant as Dictionary
		var assignment := _crew_role_authority.get_assignment(
			int(marker.get("occupant_peer_id", 0)),
			StringName(marker.get("avatar_id", &""))
		)
		if assignment.is_empty():
			detached.append(marker)
	for marker in detached:
		_clear_crew_role_state(
			int(marker.get("occupant_peer_id", 0)),
			StringName(marker.get("avatar_id", &"")),
			&"role_detached"
		)
	if not _loadmaster_manifest_receipt.is_empty():
		var loadmaster_assignment := _crew_role_authority.get_assignment(
			int(_loadmaster_manifest_receipt.get("occupant_peer_id", 0)),
			StringName(_loadmaster_manifest_receipt.get("avatar_id", &""))
		)
		if loadmaster_assignment.is_empty() \
				or StringName(loadmaster_assignment.get("seat_id", &"")) != LOADMASTER_STATION_SEAT_ID:
			_clear_loadmaster_manifest(&"role_detached")
	if not _gunner_target_selection.is_empty():
		var target_assignment := _crew_role_authority.get_assignment(
			int(_gunner_target_selection.get("occupant_peer_id", 0)),
			StringName(_gunner_target_selection.get("avatar_id", &""))
		)
		if target_assignment.is_empty():
			_clear_crew_role_state(
				int(_gunner_target_selection.get("occupant_peer_id", 0)),
				StringName(_gunner_target_selection.get("avatar_id", &"")),
				&"role_detached"
			)
	if not _engineer_component_selection.is_empty():
		var component_assignment := _crew_role_authority.get_assignment(
			int(_engineer_component_selection.get("occupant_peer_id", 0)),
			StringName(_engineer_component_selection.get("avatar_id", &""))
		)
		if component_assignment.is_empty():
			_clear_crew_role_state(
				int(_engineer_component_selection.get("occupant_peer_id", 0)),
				StringName(_engineer_component_selection.get("avatar_id", &"")),
				&"role_detached"
			)
	if not _pilot_command_state.is_empty():
		var pilot_assignment := _crew_role_authority.get_assignment(
			int(_pilot_command_state.get("occupant_peer_id", 0)),
			StringName(_pilot_command_state.get("avatar_id", &""))
		)
		if pilot_assignment.is_empty():
			_clear_crew_role_state(
				int(_pilot_command_state.get("occupant_peer_id", 0)),
				StringName(_pilot_command_state.get("avatar_id", &"")),
				&"role_detached"
			)


func _cleanup_detached_crew_role_occupants() -> bool:
	if _moving_interior_component == null or not is_instance_valid(_moving_interior_component):
		return false
	var tagged_occupancy_present := false
	for occupant in _moving_interior_component.get_registered_occupants():
		if not occupant.has_meta(HALYARD_CREW_ROLE_OCCUPANT_META):
			continue
		tagged_occupancy_present = true
		var metadata := occupant.get_meta(HALYARD_CREW_ROLE_OCCUPANT_META, {}) as Dictionary
		var assignment := _crew_role_authority.get_assignment(
			int(metadata.get("occupant_peer_id", 0)),
			StringName(metadata.get("avatar_id", &""))
		) if _crew_role_authority != null else {}
		if assignment.is_empty() \
				or metadata.get("authority") != _crew_role_authority \
				or StringName(assignment.get("seat_id", &"")) != StringName(metadata.get("seat_id", &"")) \
				or int(assignment.get("seat_generation", 0)) != int(metadata.get("seat_generation", 0)):
			if bool(metadata.get("weapon_power_started", false)) and not _piloted \
					and metadata.get("authority") == _crew_role_authority and assignment.is_empty():
				request_engine_stop()
			if not NetworkRemoteBodySimulation.is_remote_body(occupant):
				_moving_interior_component.unregister_occupant(occupant, false, &"role_detached")
			occupant.remove_meta(HALYARD_CREW_ROLE_OCCUPANT_META)
	return tagged_occupancy_present


func _clear_passenger_ping_for_actor(
		occupant_peer_id: int,
		avatar_id: StringName,
		reason: StringName
) -> void:
	var key := _passenger_ping_actor_key(occupant_peer_id, avatar_id)
	if not _passenger_ping_markers.has(key):
		return
	var marker := _passenger_ping_markers[key] as Dictionary
	_passenger_ping_markers.erase(key)
	passenger_cabin_ping_cleared.emit(
		StringName(marker.get("marker_id", &"")),
		reason,
		occupant_peer_id,
		avatar_id
	)


func _clear_crew_role_state(
	occupant_peer_id: int,
	avatar_id: StringName,
	reason: StringName
) -> void:
	var actor_key := _crew_role_actor_key_from_values(occupant_peer_id, avatar_id)
	_passenger_ping_cooldowns.erase(actor_key)
	_gunner_role_cooldowns.erase(actor_key)
	_clear_passenger_ping_for_actor(occupant_peer_id, avatar_id, reason)
	if _crew_role_state_matches_actor(_loadmaster_manifest_receipt, occupant_peer_id, avatar_id):
		_clear_loadmaster_manifest(reason)
	if not _gunner_target_selection.is_empty() \
			and int(_gunner_target_selection.get("occupant_peer_id", 0)) == occupant_peer_id \
			and StringName(_gunner_target_selection.get("avatar_id", &"")) == avatar_id:
		_clear_gunner_target_selection(reason)
	if not _engineer_component_selection.is_empty() \
			and int(_engineer_component_selection.get("occupant_peer_id", 0)) == occupant_peer_id \
			and StringName(_engineer_component_selection.get("avatar_id", &"")) == avatar_id:
		_clear_engineer_component_selection(reason)
	if not _pilot_command_state.is_empty() \
			and int(_pilot_command_state.get("occupant_peer_id", 0)) == occupant_peer_id \
			and StringName(_pilot_command_state.get("avatar_id", &"")) == avatar_id:
		_clear_pilot_command(reason)
	if not _emergency_pilot_handoff_state.is_empty() \
			and int(_emergency_pilot_handoff_state.get("occupant_peer_id", 0)) == occupant_peer_id \
			and StringName(_emergency_pilot_handoff_state.get("avatar_id", &"")) == avatar_id:
		_clear_emergency_pilot_handoff_state()
	refresh_crew_status_display()


func _advance_crew_role_cooldowns(delta: float) -> void:
	for cooldowns in [_passenger_ping_cooldowns, _gunner_role_cooldowns]:
		var expired: Array[StringName] = []
		for key_variant in cooldowns.keys():
			var key := StringName(key_variant)
			var remaining := maxf(0.0, float(cooldowns[key]) - delta)
			if remaining <= 0.0:
				expired.append(key)
			else:
				cooldowns[key] = remaining
		for key in expired:
			cooldowns.erase(key)


func _clear_passenger_ping_markers(reason: StringName) -> void:
	var actors: Array[Dictionary] = []
	for marker_variant in _passenger_ping_markers.values():
		actors.append(marker_variant as Dictionary)
	for marker in actors:
		_clear_passenger_ping_for_actor(
			int(marker.get("occupant_peer_id", 0)),
			StringName(marker.get("avatar_id", &"")),
			reason
		)


func _clear_loadmaster_manifest(reason: StringName, advance_generation: bool = true) -> void:
	_loadmaster_manifest_receipt.clear()
	if advance_generation:
		_loadmaster_manifest_generation = mini(
			_loadmaster_manifest_generation + 1,
			LOADMASTER_MANIFEST_GENERATION_MAX
		)
	_clear_loadmaster_station_display(reason)
	loadmaster_manifest_cleared.emit(_loadmaster_manifest_generation, reason)


func _clear_gunner_target_selection(reason: StringName, advance_generation: bool = true) -> void:
	if _gunner_target_selection.is_empty():
		if advance_generation:
			_gunner_target_generation = mini(
				_gunner_target_generation + 1,
				MAX_GUNNER_TARGET_GENERATION
			)
		return
	var target_id := StringName(_gunner_target_selection.get("target_id", &""))
	var target_generation := int(_gunner_target_selection.get("target_generation", 0))
	_gunner_target_selection.clear()
	_gunner_last_fire.clear()
	gunner_target_cleared.emit(target_id, target_generation, reason)
	if advance_generation:
		_gunner_target_generation = mini(
			_gunner_target_generation + 1,
			MAX_GUNNER_TARGET_GENERATION
		)


func _clear_engineer_component_selection(
	reason: StringName,
	advance_generation: bool = true
) -> void:
	_interrupt_engineer_repair(reason)
	_engineer_repair_state = {
		"status": &"idle",
		"reason": &"",
		"component_id": &"",
		"component_generation": 0,
		"progress": 0.0,
	}
	if _engineer_component_selection.is_empty():
		if advance_generation:
			_engineer_component_generation = mini(
				_engineer_component_generation + 1,
				MAX_GUNNER_TARGET_GENERATION
			)
			_engineer_repair_elapsed = 0.0
		return
	var component_id := StringName(_engineer_component_selection.get("component_id", &""))
	var component_generation := int(
		_engineer_component_selection.get("component_generation", 0)
	)
	var route := StringName(_engineer_component_selection.get("power_route", &"none"))
	_engineer_component_selection.clear()
	engineer_component_cleared.emit(component_id, component_generation, reason)
	engineer_power_route_changed.emit(
		component_id,
		&"none",
		0.0,
		{
			"component_id": component_id,
			"component_generation": component_generation,
			"previous_route": route,
			"reason": reason,
		}.duplicate(true)
	)
	if advance_generation:
		_engineer_component_generation = mini(
			_engineer_component_generation + 1,
			MAX_GUNNER_TARGET_GENERATION
		)
		_engineer_repair_elapsed = 0.0


func _clear_engineer_status_display_lifecycle() -> void:
	_network_engineer_repair_presentation_enabled = false
	_network_engineer_repair_presentation.clear()
	_network_crew_status_presentation.clear()
	_crew_status_repair_sequence = -1
	_skip_next_crew_status_repair_snapshot = true
	if _crew_status_display != null and is_instance_valid(_crew_status_display):
		_crew_status_display.clear_for_detach()


func _clear_pilot_command(_reason: StringName) -> void:
	if _pilot_command_source != null and is_instance_valid(_pilot_command_source):
		_pilot_command_source.clear_held_controls()
	_pilot_command_state.clear()
	_pilot_last_request_sequence = -1
	_pilot_command_seat_generation = 0
	if _piloted:
		set_piloted(false)


func _clear_emergency_pilot_handoff_state() -> void:
	_emergency_pilot_handoff_state.clear()


static func _passenger_ping_actor_key(occupant_peer_id: int, avatar_id: StringName) -> StringName:
	return StringName("%d:%s" % [occupant_peer_id, str(avatar_id)])


static func _crew_role_actor_key(intent: Dictionary) -> StringName:
	return _crew_role_actor_key_from_values(
		int(intent.get("occupant_peer_id", 0)),
		StringName(intent.get("avatar_id", &""))
	)


static func _crew_role_actor_key_from_values(
	occupant_peer_id: int,
	avatar_id: StringName
) -> StringName:
	return StringName("%d:%s" % [occupant_peer_id, str(avatar_id)])


static func _crew_role_state_matches_actor(
	state: Variant,
	occupant_peer_id: int,
	avatar_id: StringName
) -> bool:
	if not state is Dictionary or (state as Dictionary).is_empty():
		return false
	var record := state as Dictionary
	return int(record.get("occupant_peer_id", 0)) == occupant_peer_id \
		and StringName(record.get("avatar_id", &"")) == avatar_id


# ---------------------------------------------------------- presentation ----


func _update_halyard_presentation(_delta: float) -> void:
	var engine_state := _engine_state
	var engine_level := 0.0
	if engine_state == ENGINE_STARTING:
		# The longest spool in the fleet, so the run-up is worth showing.
		engine_level = 0.16 + 0.10 * sin(_elapsed_halyard * 7.0)
	elif engine_state == ENGINE_ONLINE:
		engine_level = 0.42 + clampf(velocity.length() / maxf(maximum_speed, 1.0), 0.0, 1.0) * 0.58
	if is_destroyed():
		engine_level = 0.0
	_apply_engine_level(engine_level, engine_state)


func _sync_halyard_engine_presentation_immediately() -> void:
	var engine_state := _engine_state
	var engine_level := 0.0
	if engine_state == ENGINE_STARTING:
		engine_level = 0.2
	elif engine_state == ENGINE_ONLINE:
		engine_level = 0.42
	if is_destroyed():
		engine_level = 0.0
	_apply_engine_level(engine_level, engine_state)


func _apply_engine_level(engine_level: float, engine_state: StringName) -> void:
	# Both callers just sampled this state without crossing a callback or mutation.
	# Reuse that synchronous value instead of rebuilding the full telemetry view.
	var engine_active := not is_destroyed() and engine_state in [ENGINE_STARTING, ENGINE_ONLINE]
	var exhaust_profile := get_engine_exhaust_damage_presentation_profile()
	engine_level *= float(exhaust_profile.get("intensity_multiplier", 1.0))
	var exhaust_geometry := float(exhaust_profile.get("geometry_multiplier", 1.0))
	for plume in _engine_plumes:
		if not is_instance_valid(plume):
			continue
		plume.visible = engine_level > 0.02
		plume.scale = Vector3(1.0, 0.35 + engine_level * 1.55 * exhaust_geometry, 1.0)
	for light in _halyard_engine_lights:
		if is_instance_valid(light):
			light.light_energy = engine_level * 2.4
	_apply_engine_exhaust_damage_presentation(
		_engine_plumes, _halyard_engine_lights, engine_active, exhaust_profile
	)
	var core_material := _halyard_materials.get("engine") as StandardMaterial3D
	if core_material != null:
		var damaged: bool = exhaust_profile.get("stage", &"nominal") in [&"degraded", &"critical"]
		core_material.emission = exhaust_profile.get("overlay_color", ENGINE_CYAN) if damaged else ENGINE_CYAN
		core_material.emission_energy_multiplier = engine_level * 1.35
	for index in _engine_cores.size():
		var mount_active := index < _engine_plumes.size() \
			and is_instance_valid(_engine_plumes[index]) and _engine_plumes[index].visible
		if is_instance_valid(_engine_cores[index]):
			_engine_cores[index].visible = mount_active
		if index < _halyard_engine_lights.size() and is_instance_valid(_halyard_engine_lights[index]) \
				and not mount_active:
			_halyard_engine_lights[index].light_energy = 0.0


func _sync_variant_engine_presentation_immediately() -> void:
	_sync_halyard_engine_presentation_immediately()


func _apply_halyard_metadata() -> void:
	set_meta("evidence_status", EVIDENCE_STATUS)
	set_meta("evidence_scope", EVIDENCE_SCOPE)
	set_meta("name_to_model_status", NAME_TO_MODEL_STATUS)
	set_meta("authenticated_historical_silhouette", false)
	set_meta("historical_claim", false)
	set_meta("content_note", DESIGN_NOTE)


# --------------------------------------------------------------- helpers ----


func _halyard_material(
		color: Color,
		metallic: float,
		roughness: float,
		emission := Color.BLACK,
		energy := 0.0
	) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = clampf(metallic, 0.0, 1.0)
	material.roughness = clampf(roughness, 0.04, 1.0)
	# Opaque procedural cabin and hull pieces render both sides so one bad face
	# cannot reopen the recurring hollow-block defect. `_halyard_glass` below
	# retains back-face culling for its deliberately single-layer transparency.
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
	material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = energy
	return material


func _halyard_glass(color: Color) -> StandardMaterial3D:
	var material := _halyard_material(color, 0.10, 0.09, Color("1d4740"), 0.18)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_BACK
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material.render_priority = 1
	return material


## Chamfered box built by the shared `StationSurfaceKit`.
##
## This deliberately shadows `HeroShip._box` so the many repeated Halyard pieces
## can share `StationSurfaceKit`'s size-keyed mesh cache. Both builders now use
## the same engine-calibrated front-face order. The station and fleet winding
## suites re-measure their respective builders, so a future change cannot revive
## the old inside-out split between them.
func _box(
		parent: Node3D,
		node_name: String,
		box_position: Vector3,
		size: Vector3,
		material: Material,
		rotation_value := Vector3.ZERO
	) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = box_position
	instance.rotation = rotation_value
	var mesh := ShipChamferedStock.fleet_box_mesh_cached(size, _box_mesh_cache)
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance


## A box shell with a port (-X) hatch and an optional forward (-Z) doorway.
## The four reveal faces close the jamb, sill and header back to the next skin,
## so opening the hatch cannot expose backfaces or a hollow hull edge. This is
## used by the aligned exterior surround, hull skin and cabin wall without
## adding renderer nodes or changing the craft's collision authority.
func _port_aperture_box(
		parent: Node3D,
		node_name: String,
		box_position: Vector3,
		size: Vector3,
		material: Material,
		aperture_center_yz: Vector2,
		aperture_size_yz: Vector2,
		reveal_depth: float,
		forward_aperture_xy := Rect2()
	) -> MeshInstance3D:
	var half := size * 0.5
	var min_x := -half.x
	var max_x := half.x
	var min_y := -half.y
	var max_y := half.y
	var min_z := -half.z
	var max_z := half.z
	var aperture_y := aperture_center_yz.x - box_position.y
	var aperture_z := aperture_center_yz.y - box_position.z
	var aperture_min_y := aperture_y - aperture_size_yz.x * 0.5
	var aperture_max_y := aperture_y + aperture_size_yz.x * 0.5
	var aperture_min_z := aperture_z - aperture_size_yz.y * 0.5
	var aperture_max_z := aperture_z + aperture_size_yz.y * 0.5
	var reveal_x := minf(min_x + reveal_depth, max_x)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Retain the outer faces around the port hatch. HullCore also cuts the
	# optional forward doorway; the other callers keep their complete end cap.
	if reveal_depth < size.x - 0.001:
		_add_aperture_quad(tool, Vector3(max_x, min_y, min_z), Vector3(max_x, max_y, min_z), Vector3(max_x, max_y, max_z), Vector3(max_x, min_y, max_z), Vector3.RIGHT)
	else:
		# Thin trim and cabin-wall layers need a true through-opening, not a
		# recess whose unseen inner face still seals the route.
		_add_aperture_quad(tool, Vector3(max_x, min_y, min_z), Vector3(max_x, aperture_min_y, min_z), Vector3(max_x, aperture_min_y, max_z), Vector3(max_x, min_y, max_z), Vector3.RIGHT)
		_add_aperture_quad(tool, Vector3(max_x, aperture_max_y, min_z), Vector3(max_x, max_y, min_z), Vector3(max_x, max_y, max_z), Vector3(max_x, aperture_max_y, max_z), Vector3.RIGHT)
		_add_aperture_quad(tool, Vector3(max_x, aperture_min_y, min_z), Vector3(max_x, aperture_max_y, min_z), Vector3(max_x, aperture_max_y, aperture_min_z), Vector3(max_x, aperture_min_y, aperture_min_z), Vector3.RIGHT)
		_add_aperture_quad(tool, Vector3(max_x, aperture_min_y, aperture_max_z), Vector3(max_x, aperture_max_y, aperture_max_z), Vector3(max_x, aperture_max_y, max_z), Vector3(max_x, aperture_min_y, max_z), Vector3.RIGHT)
	_add_aperture_quad(tool, Vector3(min_x, max_y, min_z), Vector3(min_x, max_y, max_z), Vector3(max_x, max_y, max_z), Vector3(max_x, max_y, min_z), Vector3.UP)
	_add_aperture_quad(tool, Vector3(min_x, min_y, max_z), Vector3(min_x, min_y, min_z), Vector3(max_x, min_y, min_z), Vector3(max_x, min_y, max_z), Vector3.DOWN)
	if forward_aperture_xy.has_area():
		# Only HullCore has this second opening. Split its forward pressure cap
		# into four lands, leaving the existing cabin-to-flight-deck route open.
		var left := forward_aperture_xy.position.x - box_position.x
		var right := forward_aperture_xy.end.x - box_position.x
		var bottom := forward_aperture_xy.position.y - box_position.y
		var top := forward_aperture_xy.end.y - box_position.y
		var reveal_z := min_z + reveal_depth
		_add_aperture_quad(tool, Vector3(min_x, min_y, min_z), Vector3(min_x, max_y, min_z), Vector3(left, max_y, min_z), Vector3(left, min_y, min_z), Vector3.FORWARD)
		_add_aperture_quad(tool, Vector3(right, min_y, min_z), Vector3(right, max_y, min_z), Vector3(max_x, max_y, min_z), Vector3(max_x, min_y, min_z), Vector3.FORWARD)
		_add_aperture_quad(tool, Vector3(left, min_y, min_z), Vector3(left, bottom, min_z), Vector3(right, bottom, min_z), Vector3(right, min_y, min_z), Vector3.FORWARD)
		_add_aperture_quad(tool, Vector3(left, top, min_z), Vector3(left, max_y, min_z), Vector3(right, max_y, min_z), Vector3(right, top, min_z), Vector3.FORWARD)
		# Short inward-facing reveals give the jambs, sill and header thickness
		# without adding nodes, materials, or collision across the opening.
		_add_aperture_quad(tool, Vector3(left, bottom, min_z), Vector3(left, top, min_z), Vector3(left, top, reveal_z), Vector3(left, bottom, reveal_z), Vector3.RIGHT)
		_add_aperture_quad(tool, Vector3(right, bottom, reveal_z), Vector3(right, top, reveal_z), Vector3(right, top, min_z), Vector3(right, bottom, min_z), Vector3.LEFT)
		_add_aperture_quad(tool, Vector3(left, bottom, min_z), Vector3(left, bottom, reveal_z), Vector3(right, bottom, reveal_z), Vector3(right, bottom, min_z), Vector3.UP)
		_add_aperture_quad(tool, Vector3(left, top, reveal_z), Vector3(left, top, min_z), Vector3(right, top, min_z), Vector3(right, top, reveal_z), Vector3.DOWN)
	else:
		_add_aperture_quad(tool, Vector3(min_x, min_y, min_z), Vector3(min_x, max_y, min_z), Vector3(max_x, max_y, min_z), Vector3(max_x, min_y, min_z), Vector3.FORWARD)
	_add_aperture_quad(tool, Vector3(max_x, min_y, max_z), Vector3(max_x, max_y, max_z), Vector3(min_x, max_y, max_z), Vector3(min_x, min_y, max_z), Vector3.BACK)
	_add_aperture_quad(tool, Vector3(min_x, min_y, min_z), Vector3(min_x, min_y, max_z), Vector3(min_x, aperture_min_y, max_z), Vector3(min_x, aperture_min_y, min_z), Vector3.LEFT)
	_add_aperture_quad(tool, Vector3(min_x, aperture_max_y, min_z), Vector3(min_x, aperture_max_y, max_z), Vector3(min_x, max_y, max_z), Vector3(min_x, max_y, min_z), Vector3.LEFT)
	_add_aperture_quad(tool, Vector3(min_x, aperture_min_y, min_z), Vector3(min_x, aperture_min_y, aperture_min_z), Vector3(min_x, aperture_max_y, aperture_min_z), Vector3(min_x, aperture_max_y, min_z), Vector3.LEFT)
	_add_aperture_quad(tool, Vector3(min_x, aperture_min_y, aperture_max_z), Vector3(min_x, aperture_min_y, max_z), Vector3(min_x, aperture_max_y, max_z), Vector3(min_x, aperture_max_y, aperture_max_z), Vector3.LEFT)
	# Closed reveals point into the opening and terminate exactly on the next
	# authored skin, rather than extending across the walkable cabin.
	_add_aperture_quad(tool, Vector3(min_x, aperture_min_y, aperture_min_z), Vector3(reveal_x, aperture_min_y, aperture_min_z), Vector3(reveal_x, aperture_max_y, aperture_min_z), Vector3(min_x, aperture_max_y, aperture_min_z), Vector3.BACK)
	_add_aperture_quad(tool, Vector3(reveal_x, aperture_min_y, aperture_max_z), Vector3(min_x, aperture_min_y, aperture_max_z), Vector3(min_x, aperture_max_y, aperture_max_z), Vector3(reveal_x, aperture_max_y, aperture_max_z), Vector3.FORWARD)
	_add_aperture_quad(tool, Vector3(min_x, aperture_min_y, aperture_max_z), Vector3(reveal_x, aperture_min_y, aperture_max_z), Vector3(reveal_x, aperture_min_y, aperture_min_z), Vector3(min_x, aperture_min_y, aperture_min_z), Vector3.UP)
	_add_aperture_quad(tool, Vector3(min_x, aperture_max_y, aperture_min_z), Vector3(reveal_x, aperture_max_y, aperture_min_z), Vector3(reveal_x, aperture_max_y, aperture_max_z), Vector3(min_x, aperture_max_y, aperture_max_z), Vector3.DOWN)
	var mesh := tool.commit()
	mesh.resource_name = node_name + "PortAperture"
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = box_position
	instance.mesh = mesh
	instance.material_override = material
	instance.set_meta(&"port_hatch_aperture", true)
	instance.set_meta(&"aperture_size", aperture_size_yz)
	parent.add_child(instance)
	return instance


func _add_aperture_quad(
		tool: SurfaceTool,
		a: Vector3,
		b: Vector3,
		c: Vector3,
		d: Vector3,
		normal: Vector3
	) -> void:
	# Godot front faces wind clockwise, opposite the outward shading normal.
	for vertex in [a, c, b, a, d, c]:
		tool.set_normal(normal)
		tool.add_vertex(vertex)


# A formed roof return meets the upper window band instead of ending in a
# square wall/ceiling corner. The skin remains above window and hatch apertures;
# the existing collision shell and moving-interior frame remain authoritative.
func _cabin_pressure_lining_mesh() -> ArrayMesh:
	var profile := PackedVector2Array([
		Vector2(-2.43, 2.79), Vector2(-2.35, 2.83),
		Vector2(-2.23, 2.95), Vector2(-2.02, 3.09),
		Vector2(-1.72, 3.20), Vector2(-1.38, 3.25),
		Vector2(0.0, 3.26), Vector2(1.38, 3.25),
		Vector2(1.72, 3.20), Vector2(2.02, 3.09),
		Vector2(2.23, 2.95), Vector2(2.35, 2.83), Vector2(2.43, 2.79),
	])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Leave shallow transverse joints between replaceable moulded roof sections.
	for bay in 6:
		var front := -9.90 + float(bay) * (12.50 / 6.0)
		var rear := front + 12.50 / 6.0 - 0.016
		for segment in range(profile.size() - 1):
			var a := profile[segment]
			var b := profile[segment + 1]
			_skin_quad(tool, Vector3(a.x, a.y, front), Vector3(b.x, b.y, front),
				Vector3(b.x, b.y, rear), Vector3(a.x, a.y, rear))
			# Close the ends and rear skin rather than relying on two-sided material.
			_skin_quad(tool, Vector3(a.x, 3.42, rear), Vector3(b.x, 3.42, rear),
				Vector3(b.x, 3.42, front), Vector3(a.x, 3.42, front))
			_skin_quad(tool, Vector3(a.x, a.y, rear), Vector3(b.x, b.y, rear),
				Vector3(b.x, 3.42, rear), Vector3(a.x, 3.42, rear))
			_skin_quad(tool, Vector3(a.x, 3.42, front), Vector3(b.x, 3.42, front),
				Vector3(b.x, b.y, front), Vector3(a.x, a.y, front))
		for side in [-1.0, 1.0]:
			var a := Vector3(side * 2.43, 2.79, front)
			var b := Vector3(side * 2.43, 2.79, rear)
			if side < 0.0:
				_skin_quad(tool, a, b, Vector3(b.x, 3.42, rear), Vector3(a.x, 3.42, front))
			else:
				_skin_quad(tool, b, a, Vector3(a.x, 3.42, front), Vector3(b.x, 3.42, rear))
	return tool.commit()


# The original forward taper and exact locker envelope now have folded lower
# shoulders and radiused-looking end returns. Both sides still share one mesh.
func _cabin_forward_taper_mesh() -> ArrayMesh:
	var half := CABIN_STOWAGE_SIZE * 0.5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for z in [-half.z, half.z]:
		var width := half.x - (CABIN_STOWAGE_FORWARD_INSET if z < 0 else 0.0)
		var ring := PackedVector3Array([
			Vector3(-width + 0.08, -half.y, z), Vector3(width - 0.08, -half.y, z),
			Vector3(width, -half.y + 0.06, z), Vector3(width, half.y - 0.06, z),
			Vector3(width - 0.08, half.y, z), Vector3(-width + 0.08, half.y, z),
			Vector3(-width, half.y - 0.06, z), Vector3(-width, -half.y + 0.06, z),
		])
		rings.append(ring)
	for point in 8:
		var next := (point + 1) % 8
		_skin_quad(tool, rings[0][next], rings[1][next], rings[1][point], rings[0][point])
		_skin_quad(tool, Vector3(0, 0, -half.z), rings[0][next], rings[0][point], Vector3(0, 0, -half.z))
		_skin_quad(tool, Vector3(0, 0, half.z), rings[1][point], rings[1][next], Vector3(0, 0, half.z))
	var mesh := tool.commit()
	mesh.resource_name = "HalyardCabinForwardTaperStowage"
	return mesh


## One renderer allocation for repeated, childless, non-colliding visual stock.
## The authored transforms remain in parent space and the explicit union keeps
## Forward+ culling equivalent even when raw buffer assignment does not rebuild
## the CPU-side bounds under headless.
func _multimesh_visual_stock(
		parent: Node3D,
		node_name: String,
		mesh: Mesh,
		material: Material,
		transforms: Array[Transform3D],
		authored_names: PackedStringArray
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
	batch.set_meta("authored_visual_names", authored_names.duplicate())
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


## The windshield jamb follows the nose sweep instead of extending a square
## block aft into the pilot's peripheral view. Its inward faces are the fitted
## cockpit liner; rounded head/sill returns seat into the existing cap lands.
func _windshield_cap(node_name: String, side: float) -> void:
	var shell := SurfaceTool.new()
	var liner := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	liner.begin(Mesh.PRIMITIVE_TRIANGLES)
	shell.set_material(_halyard_materials.hull_shade)
	liner.set_material(_halyard_materials.cabin_fitting)
	# Clockwise perimeter in X/Z: glazing seal, outer pressure cheek, then the
	# inboard lining and its turned edges. The aft end buries in the nose cheek.
	var profile := PackedVector2Array([
		Vector2(1.49, -13.32), Vector2(1.54, -13.36),
		Vector2(1.70, -13.29), Vector2(2.13, -12.43),
		Vector2(2.08, -12.38), Vector2(1.97, -12.40),
		Vector2(1.90, -12.50), Vector2(1.52, -13.23),
	])
	var rings: Array[PackedVector3Array] = []
	var perimeter := PackedFloat32Array([0.0])
	for edge in profile.size():
		perimeter.append(perimeter[-1] + profile[edge].distance_to(profile[(edge + 1) % profile.size()]))
	for sample in 17:
		var t := float(sample) / 16.0
		var return_depth := 0.09 * pow(absf(t * 2.0 - 1.0), 4.0)
		var ring := PackedVector3Array()
		for point in profile:
			ring.append(Vector3(side * (point.x - return_depth), lerpf(0.67, 2.77, t), point.y))
		rings.append(ring)
	for station in rings.size() - 1:
		for edge in profile.size():
			var tool := liner if edge >= 5 else shell
			tool.set_smooth_group(edge)
			var next := (edge + 1) % profile.size()
			var vertices := [rings[station][edge], rings[station + 1][edge],
				rings[station + 1][next], rings[station][next]]
			var uv := [Vector2(perimeter[edge], vertices[0].y),
				Vector2(perimeter[edge], vertices[1].y),
				Vector2(perimeter[edge + 1], vertices[2].y),
				Vector2(perimeter[edge + 1], vertices[3].y)]
			for corner in ([0, 2, 1, 0, 3, 2] if side > 0.0 else [0, 1, 2, 0, 2, 3]):
				tool.set_uv(uv[corner])
				tool.add_vertex(vertices[corner])
	shell.set_smooth_group(-1)
	for end in [0, rings.size() - 1]:
		var centre := Vector3.ZERO
		for vertex in rings[end]:
			centre += vertex / float(profile.size())
		for edge in profile.size():
			var vertices := [centre, rings[end][edge], rings[end][(edge + 1) % profile.size()]]
			if (side > 0.0) == (end == 0):
				vertices.reverse()
			for vertex: Vector3 in vertices:
				shell.set_uv(Vector2(vertex.x, vertex.z))
				shell.add_vertex(vertex)
	var mesh := ArrayMesh.new()
	for tool in [shell, liner]:
		tool.generate_normals()
		tool.generate_tangents()
		tool.commit(mesh)
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.set_meta("visual_only", true)
	_halyard_visual.add_child(visual)


## A formed pressure cheek sweeps from the flight-deck frame into the cabin.
## The rounded outer shoulder stays within the original cross-section bounds;
## the inner liner and the narrow upper/lower lands retain their deliberate chines.
func _bow_pressure_cheek(node_name: String, side: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(_halyard_materials.hull_olive)
	var profile := PackedVector2Array()
	# An elliptical outer return replaces the tall flat octagonal side face.
	# Its maximum width and the top/bottom lands match the previous stock.
	var outer_angles := PackedFloat32Array([-asin(0.80), asin(0.80)])
	for point in 25:
		outer_angles.append(-PI * 0.5 + PI * float(point) / 24.0)
	outer_angles.sort()
	for angle in outer_angles:
		profile.append(Vector2(0.10 + 0.12 * cos(angle), sin(angle)))
	var outer_edges := profile.size() - 1
	profile.append_array(PackedVector2Array([
		Vector2(-0.10, 1.0), Vector2(-0.13, 0.86),
		Vector2(-0.13, -0.86), Vector2(-0.10, -1.0),
	]))
	var perimeter := PackedFloat32Array([0.0])
	for point in profile.size():
		var next := (point + 1) % profile.size()
		perimeter.append(perimeter[-1] + profile[point].distance_to(profile[next]))
	var rings: Array[PackedVector3Array] = []
	var front := Vector3(1.66, 1.05, -13.28)
	var middle := Vector3(2.10, 1.27, -12.40)
	var aft := Vector3(2.72, 1.46, -10.59)
	var middle_t := (middle.z - front.z) / (aft.z - front.z)
	# A quadratic sweep passes through all three authored stations without
	# the former angular join. It grows monotonically away from the glazing.
	var control := (middle - front * pow(1.0 - middle_t, 2.0)
		- aft * middle_t * middle_t) / (2.0 * middle_t * (1.0 - middle_t))
	for sample in 25:
		var t := float(sample) / 24.0
		var station := front * (1.0 - t) * (1.0 - t) + control * 2.0 * t * (1.0 - t) + aft * t * t
		var mating_station := front.lerp(middle, t / middle_t) if t < middle_t else middle.lerp(aft, (t - middle_t) / (1.0 - middle_t))
		var ring := PackedVector3Array()
		for point in profile.size():
			var xy := profile[point]
			if point <= outer_edges:
				# Return to the exact faceted mating outline at the cabin seam.
				# The formed skin blends into that land without exposing the roof edge.
				var mating_x := minf(0.22, 0.10 + 0.60 * (1.0 - absf(xy.y)))
				xy.x = lerpf(xy.x, mating_x, smoothstep(0.65, 1.0, t))
			# Preserve the authored roof and lower-chine contact lands.
			var formed_station := mating_station if point > outer_edges else station.lerp(mating_station, smoothstep(0.75, 1.0, absf(xy.y)))
			ring.append(Vector3(side * (formed_station.x + xy.x), 1.80 + formed_station.y * xy.y, station.z))
		rings.append(ring)
	for station in rings.size() - 1:
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			# One smooth outer return; each inner land keeps its formed edge.
			tool.set_smooth_group(0 if edge < outer_edges else edge - outer_edges + 1)
			var vertices := [rings[station][edge], rings[station + 1][edge],
				rings[station + 1][next], rings[station][next]]
			var uv := [Vector2(perimeter[edge], rings[station][edge].z),
				Vector2(perimeter[edge], rings[station + 1][edge].z),
				Vector2(perimeter[edge + 1], rings[station + 1][next].z),
				Vector2(perimeter[edge + 1], rings[station][next].z)]
			for corner in ([0, 2, 1, 0, 3, 2] if side < 0.0 else [0, 1, 2, 0, 2, 3]):
				tool.set_uv(uv[corner])
				tool.add_vertex(vertices[corner])
	# Real triangles close each end. Independent flat cap normals and XY UVs
	# prevent a folded normal or collapsed texture basis at the cabin join.
	tool.set_smooth_group(-1)
	for end in [0, rings.size() - 1]:
		var centre := Vector3(side * (front.x if end == 0 else aft.x), 1.80, rings[end][0].z)
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			var corners := [centre, rings[end][edge], rings[end][next]]
			if (side < 0.0) == (end == 0):
				corners.reverse()
			for vertex: Vector3 in corners:
				tool.set_uv(Vector2(vertex.x, vertex.y))
				tool.add_vertex(vertex)
	tool.generate_normals()
	tool.generate_tangents()
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = tool.commit()
	visual.set_meta("visual_only", true)
	visual.set_meta("closed_loft_hull", true)
	_halyard_visual.add_child(visual)


## Formed longitudinal skins sit outside the retained pressure liner. The port
## hatch interval is split at the actual aperture boundaries, including the
## lower cheek; no triangle spans the boarding route.
func _pressure_flank_skin(node_name: String, material: Material,
		profile: PackedVector2Array, only_side := 0.0) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	var stations := PackedFloat32Array([TUBE_FORWARD_Z, -8.8,
		AIRSTAIR_Z - PORT_AIRSTAIR_HATCH_APERTURE_WIDTH * 0.5,
		AIRSTAIR_Z + PORT_AIRSTAIR_HATCH_APERTURE_WIDTH * 0.5, 3.2, 6.8, TUBE_AFT_Z, 9.72])
	for side in [-1.0, 1.0]:
		if only_side != 0.0 and side != only_side:
			continue
		for station in stations.size() - 1:
			var z0 := stations[station]
			var z1 := stations[station + 1]
			for rib in profile.size() - 1:
				var low := profile[rib]
				var high := profile[rib + 1]
				if side < 0.0 and station == 2 and low.y < 2.76:
					if high.y <= 2.76:
						continue
					low = low.lerp(high, (2.76 - low.y) / (high.y - low.y))
				var scale0 := 1.0 - maxf(0.0, z0 - TUBE_AFT_Z) / (9.72 - TUBE_AFT_Z) * 0.21
				var scale1 := 1.0 - maxf(0.0, z1 - TUBE_AFT_Z) / (9.72 - TUBE_AFT_Z) * 0.21
				var drop0 := maxf(0.0, z0 - TUBE_AFT_Z) / (9.72 - TUBE_AFT_Z) * 0.30
				var drop1 := maxf(0.0, z1 - TUBE_AFT_Z) / (9.72 - TUBE_AFT_Z) * 0.30
				var a := Vector3(side * low.x * scale0, low.y - drop0, z0)
				var b := Vector3(side * low.x * scale1, low.y - drop1, z1)
				var c := Vector3(side * high.x * scale1, high.y - drop1, z1)
				var d := Vector3(side * high.x * scale0, high.y - drop0, z0)
				if side < 0.0:
					_skin_quad(tool, a, b, c, d)
				else:
					_skin_quad(tool, d, c, b, a)
				if side < 0.0 and (station == 1 or station == 3) and low.y < 2.76:
					var upper := high if high.y <= 2.76 else low.lerp(high, (2.76 - low.y) / (high.y - low.y))
					var jamb_z := z1 if station == 1 else z0
					var lower := low
					if lower.x < HULL_HALF_WIDTH:
						lower = low.lerp(upper, (HULL_HALF_WIDTH - low.x) / (upper.x - low.x))
					var outer_low := Vector3(-lower.x, lower.y, jamb_z)
					var outer_high := Vector3(-upper.x, upper.y, jamb_z)
					var inner_low := Vector3(-HULL_HALF_WIDTH, lower.y, jamb_z)
					var inner_high := Vector3(-HULL_HALF_WIDTH, upper.y, jamb_z)
					if station == 1:
						_skin_quad(tool, inner_low, inner_high, outer_high, outer_low)
					else:
						_skin_quad(tool, outer_low, outer_high, inner_high, inner_low)
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = tool.commit()
	visual.set_meta("visual_only", true)
	if only_side <= 0.0:
		visual.set_meta("port_hatch_aperture", true)
		visual.set_meta("aperture_size", Vector2(2.36, PORT_AIRSTAIR_HATCH_APERTURE_WIDTH))
	_halyard_visual.add_child(visual)
	return visual


## Open annular lips and recessed combustion throats share one two-finish mesh
## across the four engines. The luminous cores retain their production anchors
## ahead of the throat back wall; offline engines expose the dark recess.
func _engine_nozzle_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var profiles := [
		PackedVector2Array([Vector2(0.82, -0.18), Vector2(0.86, -0.14), Vector2(0.86, 0.14), Vector2(0.82, 0.18), Vector2(0.64, 0.18)]),
		PackedVector2Array([Vector2(0.64, 0.18), Vector2(0.60, 0.12), Vector2(0.53, -0.06), Vector2(0.0, -0.06)])
	]
	for surface_index in profiles.size():
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(_halyard_materials.hull_shade if surface_index == 0 else _halyard_materials.dark)
		var profile: PackedVector2Array = profiles[surface_index]
		for step in profile.size() - 1:
			var front := profile[step]
			var rear := profile[step + 1]
			for segment in 32:
				var angle := TAU * float(segment) / 32.0
				var next_angle := TAU * float(segment + 1) / 32.0
				_skin_quad(tool,
					Vector3(cos(angle) * front.x, sin(angle) * front.x, front.y),
					Vector3(cos(next_angle) * front.x, sin(next_angle) * front.x, front.y),
					Vector3(cos(next_angle) * rear.x, sin(next_angle) * rear.x, rear.y),
					Vector3(cos(angle) * rear.x, sin(angle) * rear.x, rear.y))
		tool.commit(mesh)
	return mesh


## A closed pressed saddle: a roof-following foot and a raised conduit clamp.
## One stock mesh is shared by all seven visual-only copies.
func _service_spine_saddle_mesh() -> ArrayMesh:
	var profile := PackedVector2Array([
		Vector2(-0.95, -0.055), Vector2(-0.65, 0.015),
		Vector2(-0.40, 0.26), Vector2(-0.22, 0.335),
		Vector2(0.22, 0.335), Vector2(0.40, 0.26),
		Vector2(0.65, 0.015), Vector2(0.95, -0.055),
		Vector2(0.95, -0.09), Vector2(0.65, -0.05),
		Vector2(0.40, -0.035), Vector2(-0.40, -0.035),
		Vector2(-0.65, -0.05), Vector2(-0.95, -0.09),
	])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in profile.size():
		var a := profile[index]
		var b := profile[(index + 1) % profile.size()]
		_skin_quad(tool, Vector3(a.x, a.y, -0.14), Vector3(a.x, a.y, 0.14),
			Vector3(b.x, b.y, 0.14), Vector3(b.x, b.y, -0.14))
	var triangles := Geometry2D.triangulate_polygon(profile)
	for end in [-1.0, 1.0]:
		for index in range(0, triangles.size(), 3):
			for corner in ([2, 1, 0] if end > 0.0 else [0, 1, 2]):
				var point := profile[triangles[index + corner]]
				tool.set_normal(Vector3(0.0, 0.0, end))
				tool.set_uv(point)
				tool.add_vertex(Vector3(point.x, point.y, end * 0.14))
	return tool.commit()


func _manufactured_loft(
		parent: Node3D,
		node_name: String,
		origin: Vector3,
		sections: PackedVector3Array,
		material: Material,
		ring_count := 24,
		section_roundness := 0.42
	) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	for section_index in sections.size():
		var section := sections[section_index]
		for ring_index in ring_count:
			var angle := TAU * float(ring_index) / float(ring_count)
			var cosine := cos(angle)
			var sine := sin(angle)
			var rounded_x := signf(cosine) * pow(absf(cosine), section_roundness)
			var rounded_y := signf(sine) * pow(absf(sine), section_roundness)
			tool.set_uv(Vector2(float(ring_index) / float(ring_count), float(section_index) / float(maxi(1, sections.size() - 1))))
			tool.add_vertex(Vector3(section.x * rounded_x, section.y * rounded_y, section.z))
	for section_index in sections.size() - 1:
		for ring_index in ring_count:
			var next_ring := (ring_index + 1) % ring_count
			var current := section_index * ring_count + ring_index
			var current_next := section_index * ring_count + next_ring
			var following := (section_index + 1) * ring_count + ring_index
			var following_next := (section_index + 1) * ring_count + next_ring
			tool.add_index(current)
			tool.add_index(following)
			tool.add_index(following_next)
			tool.add_index(current)
			tool.add_index(following_next)
			tool.add_index(current_next)
	var front_center := sections.size() * ring_count
	tool.add_vertex(Vector3(0.0, 0.0, sections[0].z))
	var rear_center := front_center + 1
	tool.add_vertex(Vector3(0.0, 0.0, sections[sections.size() - 1].z))
	for ring_index in ring_count:
		var next_ring := (ring_index + 1) % ring_count
		tool.add_index(front_center)
		tool.add_index(ring_index)
		tool.add_index(next_ring)
		var rear_base := (sections.size() - 1) * ring_count
		tool.add_index(rear_center)
		tool.add_index(rear_base + next_ring)
		tool.add_index(rear_base + ring_index)
	tool.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.position = origin
	instance.mesh = tool.commit()
	instance.set_meta("closed_loft_hull", true)
	parent.add_child(instance)
	return instance


## Thin pressed skin over a transverse crown. The underside follows the same
## profile; only the perimeter is closed, leaving the cabin volume empty.
func _pressed_roof(parent: Node3D, node_name: String, half_width: float, base_y: float,
		rise: float, sections: PackedVector3Array, thickness: float, material: Material) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	const STEPS := 32
	for station in sections.size() - 1:
		var along := sections[station + 1] - sections[station]
		var width_slope := half_width * along.x / along.z
		var height_slope := along.y / along.z
		for step in STEPS:
			var points: Array[Vector3] = []
			var normals: Array[Vector3] = []
			for corner in [Vector2i(station, step), Vector2i(station + 1, step), Vector2i(station + 1, step + 1), Vector2i(station, step + 1)]:
				var section := sections[corner.x]
				var u := float(corner.y) / float(STEPS) * 2.0 - 1.0
				points.append(Vector3(u * half_width * section.x, base_y + section.y + rise * pow(maxf(0.0, 1.0 - u * u), 0.60), section.z))
				# Exact tangents of the formed roof produce a continuous highlight
				# across its width. Keep longitudinal station creases and end caps.
				if absf(u) >= 1.0:
					normals.append(Vector3(signf(u), 0.0, -width_slope).normalized())
				else:
					var slope := -1.20 * rise * u * pow(1.0 - u * u, -0.40)
					var width := half_width * section.x
					normals.append(Vector3(-slope, width, u * width_slope * slope - height_slope * width).normalized())
			_roof_skin_quad(tool, points, normals, 0.0, false)
			var down := Vector3.DOWN * thickness
			_roof_skin_quad(tool, points, normals, thickness, true)
			if station == 0:
				_skin_quad(tool, points[3], points[3] + down, points[0] + down, points[0])
			if station == sections.size() - 2:
				_skin_quad(tool, points[1], points[1] + down, points[2] + down, points[2])
			if step == 0:
				_skin_quad(tool, points[0], points[0] + down, points[1] + down, points[1])
			if step == STEPS - 1:
				_skin_quad(tool, points[2], points[2] + down, points[3] + down, points[3])
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = tool.commit()
	instance.set_meta("visual_only", true)
	parent.add_child(instance)
	return instance


func _roof_skin_quad(tool: SurfaceTool, points: Array[Vector3], normals: Array[Vector3], thickness: float, underside: bool) -> void:
	for index in ([0, 1, 2, 0, 2, 3] if underside else [0, 2, 1, 0, 3, 2]):
		var point := points[index] - Vector3.UP * thickness
		tool.set_normal(normals[index] * (-1.0 if underside else 1.0))
		tool.set_uv(Vector2(point.x, point.z))
		tool.add_vertex(point)


func _skin_quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var normal := (b - a).cross(c - a).normalized()
	for vertex in [a, c, b, a, d, c]:
		tool.set_normal(normal)
		tool.set_uv(Vector2(vertex.x, vertex.z))
		tool.add_vertex(vertex)


func _porthole_stock(size: Vector3, hollow: bool, border := 0.075) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profiles: Array[PackedVector3Array] = []
	var dims: Array[Vector2] = [Vector2(size.y, size.z), Vector2(size.y - 0.025, size.z - 0.025)]
	if hollow:
		dims.append(Vector2(size.y - border * 2.0, size.z - border * 2.0))
		dims.append(Vector2(size.y - border * 2.0 + 0.025, size.z - border * 2.0 + 0.025))
	for layer in dims.size():
		var half := dims[layer] * 0.5
		var cut := minf(half.x * 0.48, half.y * 0.25)
		var x := size.x * (-0.5 if layer == 0 or layer == 3 else 0.5)
		var profile := PackedVector3Array()
		for yz in [Vector2(-half.x + cut, -half.y), Vector2(half.x - cut, -half.y), Vector2(half.x, -half.y + cut), Vector2(half.x, half.y - cut), Vector2(half.x - cut, half.y), Vector2(-half.x + cut, half.y), Vector2(-half.x, half.y - cut), Vector2(-half.x, -half.y + cut)]:
			profile.append(Vector3(x, yz.x, yz.y))
		profiles.append(profile)
	for layer in profiles.size() - 1:
		for edge in 8:
			var next := (edge + 1) % 8
			_skin_quad(tool, profiles[layer][edge], profiles[layer][next], profiles[layer + 1][next], profiles[layer + 1][edge])
	if hollow:
		for edge in 8:
			var next := (edge + 1) % 8
			_skin_quad(tool, profiles[3][edge], profiles[3][next], profiles[0][next], profiles[0][edge])
	else:
		for edge in 8:
			var next := (edge + 1) % 8
			_skin_quad(tool, Vector3(-size.x * 0.5, 0.0, 0.0), profiles[0][next], profiles[0][edge], Vector3(-size.x * 0.5, 0.0, 0.0))
			_skin_quad(tool, Vector3(size.x * 0.5, 0.0, 0.0), profiles[1][edge], profiles[1][next], Vector3(size.x * 0.5, 0.0, 0.0))
	return tool.commit()


## Sweep the casting with analytic normals along the arc. Separate vertices at
## each octagonal profile edge retain the machined face/bevel creases, while
## neighbouring sweep stations share the same normal and continuous UVs.
func _cast_arch_segment_mesh() -> ArrayMesh:
	const STEPS := 24
	var profile := PackedVector2Array([
		Vector2(-0.13, -0.275), Vector2(0.13, -0.275),
		Vector2(0.18, -0.21), Vector2(0.18, 0.21),
		Vector2(0.13, 0.275), Vector2(-0.13, 0.275),
		Vector2(-0.18, 0.21), Vector2(-0.18, -0.21),
	])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for step in STEPS + 1:
		var angle := lerpf(-PI / 8.0, PI / 8.0, float(step) / STEPS)
		var ring := PackedVector3Array()
		for offset in profile:
			var radius := BOW_RING_RADIUS + offset.x
			ring.append(Vector3(radius * sin(angle), BOW_RING_RADIUS - radius * cos(angle), offset.y))
		rings.append(ring)
	var perimeter := 0.0
	for edge in profile.size():
		var next := (edge + 1) % profile.size()
		var across := profile[next] - profile[edge]
		for step in STEPS:
			for corner in [Vector2i(step, edge), Vector2i(step + 1, next), Vector2i(step + 1, edge),
					Vector2i(step, edge), Vector2i(step, next), Vector2i(step + 1, next)]:
				var angle := lerpf(-PI / 8.0, PI / 8.0, float(corner.x) / STEPS)
				var radial := Vector3(sin(angle), -cos(angle), 0.0)
				tool.set_normal((radial * across.y - Vector3.BACK * across.x).normalized())
				tool.set_uv(Vector2((angle + PI / 8.0) * BOW_RING_RADIUS,
					perimeter + (across.length() if corner.y == next else 0.0)))
				tool.add_vertex(rings[corner.x][corner.y])
		perimeter += across.length()
	for end in [0, STEPS]:
		var angle := -PI / 8.0 if end == 0 else PI / 8.0
		var normal := Vector3(cos(angle), sin(angle), 0.0) * (-1.0 if end == 0 else 1.0)
		var centre := Vector3(BOW_RING_RADIUS * sin(angle), BOW_RING_RADIUS * (1.0 - cos(angle)), 0.0)
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			_cast_cap_triangle(tool, centre, rings[end][edge], rings[end][next],
				normal, Vector2.ZERO, profile[edge], profile[next])
	tool.generate_tangents()
	return tool.commit()


## Flared arch sockets lean down into broad roof feet. Both sides share one
## closed casting, mirrored at the original support origins; no gameplay anchor
## or collision changes are needed for these seated presentation fittings.
func _cast_arch_strut_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centres := PackedVector3Array([
		Vector3(0.40, 0.40, -0.52), Vector3(0.36, 0.34, -0.35),
		Vector3(0.08, 0.015, 0.24), Vector3(0.0, -0.075, 0.66),
	])
	var sizes := PackedVector2Array([Vector2(0.34, 0.32), Vector2(0.25, 0.25),
		Vector2(0.23, 0.22), Vector2(0.48, 0.18)])
	var rings: Array[PackedVector3Array] = []
	var profile := PackedVector2Array([Vector2(-0.7, -1), Vector2(0.7, -1),
		Vector2(1, -0.7), Vector2(1, 0.7), Vector2(0.7, 1),
		Vector2(-0.7, 1), Vector2(-1, 0.7), Vector2(-1, -0.7)])
	for station in centres.size():
		var ring := PackedVector3Array()
		for point in profile:
			ring.append(centres[station] + Vector3(point.x * sizes[station].x, point.y * sizes[station].y, 0) * 0.5)
		rings.append(ring)
	for station in centres.size() - 1:
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			var a := rings[station][edge]
			var b := rings[station][next]
			var c := rings[station + 1][next]
			var d := rings[station + 1][edge]
			var normal := (b - a).cross(c - a).normalized()
			for corner in [0, 2, 1, 0, 3, 2]:
				tool.set_normal(normal)
				tool.set_uv([Vector2(0, 0), Vector2(a.distance_to(b), 0),
					Vector2(a.distance_to(b), b.distance_to(c)), Vector2(0, a.distance_to(d))][corner])
				tool.add_vertex([a, b, c, d][corner])
	for end in [0, centres.size() - 1]:
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			_cast_cap_triangle(tool, centres[end], rings[end][edge], rings[end][next],
				Vector3.FORWARD if end == 0 else Vector3.BACK,
				Vector2.ZERO, profile[edge] * sizes[end], profile[next] * sizes[end])
	tool.generate_tangents()
	return tool.commit()


func _cast_cap_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		normal: Vector3, uv_a: Vector2, uv_b: Vector2, uv_c: Vector2) -> void:
	var order := [0, 2, 1] if (b - a).cross(c - a).dot(normal) > 0.0 else [0, 1, 2]
	for corner in order:
		tool.set_normal(normal)
		tool.set_uv([uv_a, uv_b, uv_c][corner])
		tool.add_vertex([a, b, c][corner])


func _build_fitted_transport_details() -> void:
	var exterior := {}
	# Twelve fittings use only two immutable, material-free ring recipes.
	var ring_stocks := {}
	# Pressure-bay seams wrap into the actual roof joints. Narrow sill drains
	# and quarter-turn service closures explain how the passenger shell is built.
	for side in [-1.0, 1.0]:
		for seam_z in [-8.1, -3.9, 0.3, 4.5]:
			if side < 0.0 and absf(seam_z - AIRSTAIR_Z) < 1.05:
				continue
			_fitout_stock(exterior, "hull_shade", Vector3(side * 2.901, 1.35, seam_z), Vector3(0.022, 0.66, 0.026), Vector3(0, 0, side * -0.225))
		for bay_z in [-7.0, -1.9, 2.3, 6.5]:
			_fitout_stock(exterior, "dark", Vector3(side * 2.909, 1.38, bay_z), Vector3(0.045, 0.68, 1.24), Vector3(0, 0, side * -0.225))
			_fitout_stock(exterior, "hull_shade", Vector3(side * 2.935, 1.38, bay_z), Vector3(0.036, 0.62, 1.16), Vector3(0, 0, side * -0.225))
			_fitout_stock(exterior, "structure", Vector3(side * 2.974, 1.39, bay_z - 0.36), Vector3(0.033, 0.15, 0.075))
			_fitout_stock(exterior, "trim", Vector3(side * 2.995, 1.39, bay_z - 0.36), Vector3(0.018, 0.045, 0.095))
		# Inset cooling lamellae aft of the passenger pressure body.
		_fitout_stock(exterior, "dark", Vector3(side * 2.166, 1.9, 8.85), Vector3(0.07, 1.20, 1.03))
		for fin in 7:
			_fitout_stock(exterior, "structure", Vector3(side * 2.21, 1.43 + fin * 0.15, 8.85), Vector3(0.075, 0.055, 0.95), Vector3(0, 0, side * 0.25))
	# Boarding gear reads as an attached access assembly, with its actuators
	# beneath the steps and a pressure-seal service track beside the aperture.
	for edge_z in [AIRSTAIR_Z - 0.87, AIRSTAIR_Z + 0.87]:
		_fitout_stock(exterior, "structure", Vector3(-3.49, -0.48, edge_z), Vector3(1.82, 0.10, 0.12), Vector3(0, 0, deg_to_rad(46.0)))
	_fitout_stock(exterior, "hull_shade", Vector3(-2.71, 2.84, AIRSTAIR_Z + 0.93), Vector3(0.16, 0.16, 3.76))
	_fitout_stock(exterior, "dark", Vector3(-2.81, 2.82, AIRSTAIR_Z + 0.93), Vector3(0.045, 0.052, 3.56))
	for engine_x in [-3.75, -1.45, 1.45, 3.75]:
		for ring_z in [11.57, 12.55]:
			_fitout_ring(exterior, "dark", Vector3(engine_x, 1.55, ring_z), 0.77, 0.855, ring_stocks)
		_fitout_ring(exterior, "structure", Vector3(engine_x, 1.55, 13.43), 0.69, 0.88, ring_stocks)
		for fin in 12:
			var angle := TAU * float(fin) / 12.0
			_fitout_stock(exterior, "structure", Vector3(engine_x + sin(angle) * 0.803, 1.55 + cos(angle) * 0.803, 12.08), Vector3(0.075, 0.09, 0.76), Vector3(0, 0, -angle))
	_finish_fitout(_halyard_visual, exterior, "PressureShellFittings")
	ring_stocks.clear()

	var cabin := {}
	# Flush luggage doors and small pull recesses replace uninterrupted trunks.
	for side in [-1.0, 1.0]:
		for door_z in [-7.95, -6.28, -4.61, -2.94]:
			# Follow the actual tapered face so each door meets its casing.
			var face_x: float = 1.31 + CABIN_STOWAGE_FORWARD_INSET * (1.0 - (door_z + 9.0) / 7.2)
			var face_rotation := Vector3(0, -side * atan(CABIN_STOWAGE_FORWARD_INSET / 7.2), 0)
			_fitout_soft_stock(cabin, "cabin_fitting", Vector3(side * (face_x - 0.014), 2.985, door_z), Vector3(0.04, 0.35, 1.59), face_rotation)
			_fitout_stock(cabin, "dark", Vector3(side * (face_x - 0.04), 2.87, door_z), Vector3(0.025, 0.062, 0.32), face_rotation)
			_fitout_stock(cabin, "liner", Vector3(side * (face_x - 0.06), 2.86, door_z), Vector3(0.029, 0.024, 0.25), face_rotation)
		# Stowed trays sit inside the moulded shell well. A top release and two
		# lower hinge knuckles make their construction legible from the aisle.
		# Hardware shares the existing finish batches; none grants interaction.
		for seat_z in CREW_SEAT_ROWS:
			var seat_at := Vector3(side * CREW_SEAT_HALF_SPACING, 0, seat_z)
			var back_basis := Basis(Vector3.RIGHT, deg_to_rad(8.0))
			var back_at := seat_at + Vector3(0, 1.44, 0.56)
			var back_tilt := Vector3(deg_to_rad(8.0), 0, 0)
			_fitout_stock(cabin, "dark", back_at + back_basis * Vector3(0, -0.035, 0.047), Vector3(0.518, 0.518, 0.018), back_tilt)
			_fitout_stock(cabin, "cabin_fitting", back_at + back_basis * Vector3(0, -0.035, 0.065), Vector3(0.49, 0.49, 0.022), back_tilt)
			_fitout_stock(cabin, "dark", back_at + back_basis * Vector3(0, 0.226, 0.094), Vector3(0.13, 0.08, 0.020), back_tilt)
			_fitout_stock(cabin, "structure", back_at + back_basis * Vector3(0, 0.216, 0.109), Vector3(0.082, 0.034, 0.020), back_tilt)
			for hinge_side in [-1.0, 1.0]:
				_fitout_stock(cabin, "dark", back_at + back_basis * Vector3(hinge_side * 0.18, -0.293, 0.091), Vector3(0.105, 0.057, 0.043), back_tilt)
				_fitout_soft_stock(cabin, "structure", back_at + back_basis * Vector3(hinge_side * 0.18, -0.293, 0.105), Vector3(0.069, 0.042, 0.042), back_tilt)
			_fitout_soft_stock(cabin, "cloth", seat_at + Vector3(0, 1.04, 0.70), Vector3(0.46, 0.20, 0.085))
			_fitout_stock(cabin, "upholstery", seat_at + Vector3(0, 1.13, 0.73), Vector3(0.45, 0.025, 0.022))
			_fitout_soft_stock(cabin, "structure", seat_at + Vector3(0, 0.82, 0.035), Vector3(0.75, 0.12, 0.85))
			for bolster_side in [-1.0, 1.0]:
				_fitout_soft_stock(cabin, "upholstery", seat_at + Vector3(bolster_side * 0.265, 1.47, 0.30), Vector3(0.14, 0.72, 0.20), Vector3(0.14, 0, bolster_side * -0.09))
				_fitout_soft_stock(cabin, "upholstery", seat_at + Vector3(bolster_side * 0.29, 1.015, 0.015), Vector3(0.11, 0.10, 0.60))
				_fitout_soft_stock(cabin, "cabin_fitting", seat_at + Vector3(bolster_side * 0.38, 1.265, 0.025), Vector3(0.11, 0.07, 0.58))
				_fitout_stock(cabin, "structure", seat_at + Vector3(bolster_side * 0.38, 1.04, 0.26), Vector3(0.07, 0.26, 0.065), Vector3(-0.18, 0, 0))
				_fitout_stock(cabin, "dark", seat_at + Vector3(bolster_side * 0.16, 1.46, 0.235), Vector3(0.045, 0.70, 0.025), Vector3(0.14, 0, bolster_side * -0.08))
			_fitout_stock(cabin, "cabin_fitting", seat_at + Vector3(0, 1.16, 0.165), Vector3(0.115, 0.085, 0.042))
		# A formed sill and toe return turn the removable lower liner into a
		# single pressure-wall section, with the airstair opening kept clear.
		for panel_index in 6:
			var panel_z := -8.7 + float(panel_index) * 2.05
			if side < 0.0 and absf(panel_z - AIRSTAIR_Z) < 1.7:
				continue
			_fitout_stock(cabin, "liner", Vector3(side * 2.30, 1.76, panel_z), Vector3(0.10, 0.25, 1.96), Vector3(0, 0, side * 0.42))
			_fitout_stock(cabin, "cabin_fitting", Vector3(side * 2.29, 0.73, panel_z), Vector3(0.10, 0.21, 1.96), Vector3(0, 0, side * -0.42))
			_fitout_stock(cabin, "structure", Vector3(side * 2.285, 1.65, panel_z), Vector3(0.025, 0.025, 1.91))
			_fitout_stock(cabin, "cabin_fitting", Vector3(side * 2.285, 1.47, panel_z - 0.74), Vector3(0.025, 0.105, 0.038))
		# Recessed strip channel keeps the lamp from reading as a floating rod.
		_fitout_stock(cabin, "dark", Vector3(side * 2.33, 2.855, -3.65), Vector3(0.10, 0.13, 11.68))
	for bay_z in [-8.0, -5.85, -3.65, -1.48, 0.70]:
		_fitout_stock(cabin, "cabin_fitting", Vector3(0, 3.247, bay_z), Vector3(2.58, 0.018, 0.026))
		_fitout_stock(cabin, "cabin_fitting", Vector3(0, 0.505, bay_z), Vector3(4.65, 0.008, 0.022))
	for light_z in [-8.0, -3.65, 0.70]:
		_fitout_stock(cabin, "dark", Vector3(0, 3.235, light_z), Vector3(0.86, 0.035, 0.30))
		_fitout_stock(cabin, "interior_light", Vector3(0, 3.208, light_z), Vector3(0.69, 0.025, 0.15))
	# A central air-distribution spine and its recessed shoulder joints give the
	# roof a constructed section. The cross ties meet it at actual lighting bays.
	_fitout_stock(cabin, "cabin_fitting", Vector3(0, 3.255, -3.65), Vector3(1.02, 0.07, 12.35))
	for side in [-1.0, 1.0]:
		_fitout_stock(cabin, "dark", Vector3(side * 0.535, 3.246, -3.65), Vector3(0.022, 0.025, 12.3))
		for bay_z in [-8.0, -3.65, 0.70]:
			_fitout_stock(cabin, "liner", Vector3(side * 0.91, 3.205, bay_z), Vector3(0.72, 0.085, 0.14))
			_fitout_stock(cabin, "dark", Vector3(side * 0.87, 3.157, bay_z), Vector3(0.32, 0.012, 0.055))
		# Luggage trough undersides terminate against their doors rather than
		# reading as an unsupported solid ceiling slab.
		_fitout_stock(cabin, "cabin_fitting", Vector3(side * 1.40, 2.755, -5.30), Vector3(0.19, 0.06, 6.80))
		_fitout_stock(cabin, "dark", Vector3(side * 1.54, 2.745, -5.30), Vector3(0.045, 0.035, 6.80))
	# The role plaque retains its readable face and authored pose. A shallow
	# service back and one stowage-mounted hanger explain its raised placement
	# when approaching from the flight deck, without duplicating display state.
	var plaque_at := Vector3(-CREW_SEAT_HALF_SPACING, 0.20, CREW_SEAT_ROWS[0] - 0.04) + LOADMASTER_WAYFINDING_LOCAL_OFFSET
	_fitout_stock(cabin, "liner", plaque_at + Vector3(0, 0, -0.040), Vector3(1.02, 0.54, 0.028))
	_fitout_stock(cabin, "cabin_fitting", plaque_at + Vector3(0, 0, -0.060), Vector3(0.84, 0.34, 0.020))
	_fitout_stock(cabin, "cabin_fitting", plaque_at + Vector3(-0.32, 0.35, -0.02), Vector3(0.065, 0.19, 0.10))
	_finish_fitout(_crew_cabin, cabin, "CabinFitout")
	_build_berth_joinery()


func _build_berth_joinery() -> void:
	var fittings := {}
	for side in [-1.0, 1.0]:
		# Berth alcove has a padded head panel, retaining edge, folding support
		# stays and a closed under-bed personal locker. The central wake lane and
		# mattress anchors retain their authored clearances.
		_fitout_soft_stock(fittings, "liner", Vector3(side * 2.105, 1.73, 6.66), Vector3(0.10, 0.79, 2.27))
		_fitout_stock(fittings, "cabin_fitting", Vector3(side * 1.045, 1.235, 6.60), Vector3(0.035, 0.19, 2.13))
		_fitout_stock(fittings, "locker", Vector3(side * 1.72, 0.86, 6.60), Vector3(0.92, 0.47, 1.90))
		_fitout_stock(fittings, "dark", Vector3(side * 1.247, 0.90, 6.60), Vector3(0.025, 0.055, 0.32))
		_fitout_stock(fittings, "cabin_fitting", Vector3(side * 1.224, 0.88, 6.60), Vector3(0.025, 0.025, 0.25))
		for rail_end_z in [5.52, 7.68]:
			_fitout_stock(fittings, "cabin_fitting", Vector3(side * 1.60, 2.16, rail_end_z), Vector3(1.12, 0.055, 0.07))
			_fitout_stock(fittings, "structure", Vector3(side * 2.14, 2.16, rail_end_z), Vector3(0.07, 0.20, 0.16))
		for support_z in [5.68, 7.52]:
			_fitout_stock(fittings, "cabin_fitting", Vector3(side * 1.66, 1.04, support_z), Vector3(0.94, 0.07, 0.08), Vector3(0, 0, side * 0.16))
			_fitout_stock(fittings, "structure", Vector3(side * 2.12, 1.12, support_z), Vector3(0.07, 0.24, 0.13))
		# A continuous hanging sheet fans out below the gathered waist. Its folds
		# narrow at the tie instead of reading as separate upholstered rods.
		var curtain := _box(_aft_systems_bay, "PortPrivacyCurtain" if side < 0.0 else "StarboardPrivacyCurtain", Vector3(side * 1.09, 1.68, 5.72), Vector3.ONE, _halyard_materials.upholstery)
		curtain.mesh = _berth_fabric_mesh(&"curtain")
		curtain.scale.x = side
		var tie := _box(curtain, "FabricTie", Vector3.ZERO, Vector3.ONE, _halyard_materials.accent)
		tie.mesh = _berth_fabric_mesh(&"tie")
		_fitout_stock(fittings, "dark", Vector3(side * 2.035, 2.005, 7.30), Vector3(0.055, 0.25, 0.35))
		_fitout_stock(fittings, "reading_lamp", Vector3(side * 1.998, 1.98, 7.30), Vector3(0.025, 0.10, 0.22))
		# A small shelf and retained book sit outboard of the resting body.
		_fitout_stock(fittings, "cabin_fitting", Vector3(side * 1.94, 1.69, 7.58), Vector3(0.39, 0.045, 0.24))
		_fitout_stock(fittings, "accent", Vector3(side * 1.93, 1.745, 7.58), Vector3(0.24, 0.06, 0.16))
	_finish_fitout(_aft_systems_bay, fittings, "BerthJoinery")


# Ship-local continuous cloth surfaces preserve the scanned textile binding.
# Two skins close the thin blanket/curtain edges; pillows inflate from a seam.
func _berth_fabric_mesh(kind: StringName) -> ArrayMesh:
	var key := "berth_fabric_" + str(kind)
	if _box_mesh_cache.has(key):
		return _box_mesh_cache[key] as ArrayMesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid := BERTH_FABRIC_GRIDS.get(kind, BERTH_FABRIC_AUTHORED_GRID) as Vector2i
	var columns := grid.x
	var rows := grid.y
	var stride := columns + 1
	for face in [1.0, -1.0]:
		# Keep opposing seam normals separate when the thin skins meet.
		tool.set_smooth_group(0 if face > 0.0 else 1)
		# Adjacent quads evaluate the same corners. Retain their exact Vector3
		# values once per face while emitting the original unindexed quad order.
		var points: Array[Vector3] = []
		points.resize(stride * (rows + 1))
		for row in rows + 1:
			for column in stride:
				var u: float = float(column) / float(columns)
				var v: float = float(row) / float(rows)
				points[row * stride + column] = _berth_fabric_point(kind, u, v, face)
		for row in rows:
			for column in columns:
				var corner := row * stride + column
				if face < 0.0:
					_skin_quad(tool, points[corner], points[corner + 1], points[corner + stride + 1], points[corner + stride])
				else:
					_skin_quad(tool, points[corner + stride], points[corner + stride + 1], points[corner + 1], points[corner])
	tool.generate_normals()
	var mesh := tool.commit()
	_box_mesh_cache[key] = mesh
	return mesh


func _berth_fabric_point(kind: StringName, u: float, v: float, face: float) -> Vector3:
	var edge := sin(PI * u) * sin(PI * v)
	if kind == &"pillow":
		var loft := pow(maxf(edge, 0.0), 0.48)
		var wrinkle := sin(u * 31.0 + v * 8.0) * 0.009 * (1.0 - loft) * edge
		return Vector3((u - 0.5) * 0.82, face * loft * 0.103 + wrinkle, (v - 0.5) * 0.38)
	if kind == &"tie":
		var tie_point := _berth_fabric_point(&"curtain", u, 0.49 + v * 0.08, face)
		tie_point.x -= 0.007
		return tie_point
	if kind == &"curtain":
		var gather := exp(-pow((v - 0.53) / 0.17, 2.0))
		var width := 0.40 - 0.23 * gather
		var fold := sin(u * TAU * 5.0 + v * 0.55) * (0.035 - 0.014 * gather)
		return Vector3(fold + gather * 0.045 + face * 0.003 * edge, (v - 0.5) * 0.89 + sin(u * 18.0) * 0.014 * (1.0 - v), (u - 0.5) * width)
	var x := (u - 0.5) * 1.10
	var side_drop := pow(clampf((absf(x) - 0.43) / 0.12, 0.0, 1.0), 1.5) * 0.12
	var ripple := sin(u * 18.0 + v * 5.0) * 0.012 + sin(v * 24.0 - u * 7.0) * 0.008
	if kind == &"fold":
		return Vector3(x, 0.018 + sin(v * PI) * 0.035 + ripple - side_drop + face * 0.006 * edge, (v - 0.5) * 0.25 + sin(u * 9.0) * 0.02)
	var foot_drop := pow(clampf((0.10 - v) / 0.10, 0.0, 1.0), 1.4) * 0.07
	return Vector3(x, 0.023 + ripple - side_drop - foot_drop + face * 0.006 * edge, (v - 0.5) * 1.40 + sin(u * 8.0) * 0.018)


## One shared, closed moulding for all six seats: rolled outer edge, swept
## shoulders and a 7 cm deep tray well. The well is part of the shell topology,
## so the fitted tray cannot read as another cushion pasted onto a solid slab.
func _cabin_seat_shell_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for layer in 5:
		var ring := PackedVector3Array()
		for point in 32:
			var angle := TAU * float(point) / 32.0
			var cx := cos(angle)
			var cy := sin(angle)
			var x := signf(cx) * pow(absf(cx), 0.40)
			var y := signf(cy) * pow(absf(cy), 0.40)
			if layer < 3:
				# Shoulder width falls into a narrower lumbar base; the aft face
				# wraps toward the cushion at its outer edges instead of ending square.
				var width := 0.355 - 0.025 * maxf(0.0, -y) - 0.032 * pow(absf(y), 8.0)
				var edge_scale := 0.97 if layer == 0 else 1.0
				var z := -0.045 if layer == 0 else (0.006 if layer == 1 else 0.095)
				if layer == 2:
					edge_scale = 0.93
					z += 0.020 * maxf(0.0, y)
				ring.append(Vector3(x * width * edge_scale, y * 0.49 * edge_scale, z))
			else:
				var half_size := 0.28 if layer == 3 else 0.26
				ring.append(Vector3(x * half_size, y * half_size - 0.035, 0.108 if layer == 3 else 0.038))
		rings.append(ring)
	for layer in rings.size() - 1:
		# Smooth around the rolled edge while retaining the tray-well creases.
		tool.set_smooth_group(maxi(0, layer - 1))
		for point in 32:
			var next := (point + 1) % 32
			_seat_shell_triangle(tool, rings[layer][point], rings[layer][next], rings[layer + 1][next])
			_seat_shell_triangle(tool, rings[layer][point], rings[layer + 1][next], rings[layer + 1][point])
	tool.set_smooth_group(-1)
	for point in 32:
		var next := (point + 1) % 32
		_seat_shell_triangle(tool, Vector3(0, 0, -0.045), rings[0][next], rings[0][point])
		_seat_shell_triangle(tool, Vector3(0, -0.035, 0.038), rings[4][point], rings[4][next])
	tool.generate_normals()
	tool.generate_tangents()
	return tool.commit()


# Each face projects onto its dominant plane, including the XY tray-well cap.
# This keeps both geometric and UV triangles usable by normal-mapped finishes.
func _seat_shell_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var axis := normal.abs().max_axis_index()
	for vertex in [a, c, b]:
		tool.set_normal(normal)
		if axis == Vector3.AXIS_X:
			tool.set_uv(Vector2(vertex.y, vertex.z))
		elif axis == Vector3.AXIS_Y:
			tool.set_uv(Vector2(vertex.x, vertex.z))
		else:
			tool.set_uv(Vector2(vertex.x, vertex.y))
		tool.add_vertex(vertex)


# Inflated superellipse stock gives cushions rolled edges and fitted corners.
# Cache by dimensions so all repeated upholstery shares the same source mesh;
# composite furniture details are subsequently merged by material.
func _cabin_cushion_mesh(size: Vector3) -> ArrayMesh:
	var key := "cabin_cushion_" + str(size)
	if _box_mesh_cache.has(key):
		return _box_mesh_cache[key] as ArrayMesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for section in [Vector2(-0.5, 0.76), Vector2(-0.38, 0.95), Vector2(0.0, 1.0), Vector2(0.38, 0.95), Vector2(0.5, 0.76)]:
		var ring := PackedVector3Array()
		for point in 24:
			var angle := TAU * float(point) / 24.0
			var cx := cos(angle)
			var cy := sin(angle)
			ring.append(Vector3(signf(cx) * pow(absf(cx), 0.34) * size.x * 0.5 * section.y, signf(cy) * pow(absf(cy), 0.34) * size.y * 0.5 * section.y, section.x * size.z))
		rings.append(ring)
	for section in 4:
		for point in 24:
			var next := (point + 1) % 24
			_skin_quad(tool, rings[section][point], rings[section][next], rings[section + 1][next], rings[section + 1][point])
	for point in 24:
		var next := (point + 1) % 24
		_skin_quad(tool, Vector3(0, 0, -size.z * 0.5), rings[0][next], rings[0][point], Vector3(0, 0, -size.z * 0.5))
		_skin_quad(tool, Vector3(0, 0, size.z * 0.5), rings[4][point], rings[4][next], Vector3(0, 0, size.z * 0.5))
	tool.generate_normals()
	var mesh := tool.commit()
	_box_mesh_cache[key] = mesh
	return mesh


# Mesh keys retain source identity even after a local ring cache is cleared.
# SurfaceTool still owns all append transforms and final material assignment.
func _fitout_surface(source: Mesh) -> Mesh:
	if not _fitout_surface_cache.has(source):
		_fitout_surface_cache[source] = ConstructionSurfaceData.new(source)
	return _fitout_surface_cache[source] as Mesh


func _fitout_soft_stock(batch: Dictionary, finish: String, at: Vector3, size: Vector3,
		rotation_value := Vector3.ZERO) -> void:
	if not batch.has(finish):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(_halyard_materials[finish])
		batch[finish] = tool
	(batch[finish] as SurfaceTool).append_from(_fitout_surface(_cabin_cushion_mesh(size)), 0,
		Transform3D(Basis.from_euler(rotation_value), at))


# Fitted visual stock is merged by finish. The moving hull owns its transform;
# gameplay seats, hatch, route markers and colliders retain their own authority.
func _fitout_stock(batch: Dictionary, finish: String, at: Vector3, size: Vector3,
		rotation_value := Vector3.ZERO) -> void:
	if not batch.has(finish):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(_halyard_materials[finish])
		batch[finish] = tool
	var stock := ShipChamferedStock.fleet_box_mesh_cached(size, _box_mesh_cache)
	(batch[finish] as SurfaceTool).append_from(_fitout_surface(stock), 0,
		Transform3D(Basis.from_euler(rotation_value), at))


func _finish_fitout(parent: Node3D, batch: Dictionary, prefix: String) -> void:
	for finish: String in batch:
		var visual := MeshInstance3D.new()
		visual.name = prefix + finish.capitalize()
		visual.mesh = (batch[finish] as SurfaceTool).commit()
		visual.material_override = _halyard_materials[finish]
		visual.set_meta("visual_detail_only", true)
		parent.add_child(visual)


func _fitout_ring(batch: Dictionary, finish: String, at: Vector3,
		inside: float, outside: float, ring_stocks: Dictionary) -> void:
	if not batch.has(finish):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(_halyard_materials[finish])
		batch[finish] = tool
	var key := Vector2(inside, outside)
	if not ring_stocks.has(key):
		var ring := TorusMesh.new()
		ring.inner_radius = inside
		ring.outer_radius = outside
		# Baked stock never reaches `TorusGeometryBudget.normalise_tree`, which
		# sweeps live `TorusMesh` renderers only, so the same budget is applied
		# at bake time here. The authored 8 tube segments are already under its
		# floor and stay; only the major sweep comes down.
		var budget := TorusGeometryBudget.plan(outside, inside)
		ring.rings = mini(FITOUT_RING_SWEEP_SEGMENTS, int(budget["rings"]))
		ring.ring_segments = mini(FITOUT_RING_TUBE_SEGMENTS, int(budget["ring_segments"]))
		# Stock panels are unindexed; mixing indexed torus geometry into the same
		# SurfaceTool leaves the earlier panels outside its index buffer.
		var ring_stock := SurfaceTool.new()
		ring_stock.create_from(ring, 0)
		ring_stock.deindex()
		ring_stocks[key] = ring_stock.commit()
	(batch[finish] as SurfaceTool).append_from(_fitout_surface(ring_stocks[key] as ArrayMesh), 0,
		Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at))


func _build_hull_markings() -> void:
	# The lengthwise crown stencil clears the window band and defensive mounts.
	# Small access graphics stay on solid skin beside the airstair and on the
	# aft service closure, leaving its hinges and cabin glazing readable.
	var registration := ShipSurfaceDetail.mark_surface(_halyard_visual, "CrewCrownRegistration", "halyard",
		Vector3(-1.30, 3.93, 1.8), Vector2(3.6, 1.8), Vector3(-0.24, 1.0, 0.0), Vector3.RIGHT, 0.36)
	registration.modulate = Color(0.35, 0.35, 0.35, 1.0)
	ShipSurfaceDetail.mark_surface(_halyard_visual, "AirstairRescueStencil", "rescue",
		Vector3(-2.95, 1.5, -6.03), Vector2(0.6, 0.3), Vector3.LEFT, Vector3.UP)
	ShipSurfaceDetail.mark_surface(_halyard_visual, "AftServiceStencil", "service",
		Vector3(-2.97, 1.38, 6.5), Vector2(0.7, 0.35), Vector3.LEFT, Vector3.UP)


## Explicit furniture selection leaves the pressure enclosure, glazing, lights,
## hatches, portals and route deck continuously rendered, including at distance.
func _configure_interior_furnishing_ranges() -> void:
	for side in ["Port", "Starboard"]:
		for row in CREW_SEAT_ROWS.size():
			_limit_interior_furnishing_range(_crew_cabin.get_node(
				NodePath(side + "CrewSeat%02d" % row)) as Node3D)
		_limit_interior_furnishing_range(_crew_cabin.get_node(
			NodePath(side + "OverheadStowage")) as Node3D)
		for suffix in ["CrewBunk", "BunkFrame", "BunkCurtainRail", "SystemsRack",
			"BunkPillow", "BunkBlanket", "BunkBlanketFold", "BerthLabel"]:
			_limit_interior_furnishing_range(_aft_systems_bay.get_node(
				NodePath(side + suffix)) as Node3D)
	for fixture in ["CrewSeatLegBatch", "CrewSeatBackBatch", "CabinFoldingTable"]:
		_limit_interior_furnishing_range(_crew_cabin.get_node(NodePath(fixture)) as Node3D)
	_limit_interior_furnishing_range(_aft_systems_bay.get_node(^"AftRackPanelBatch") as Node3D)


## Native camera-distance culling affects rendering only; it never changes the
## furniture's visibility flag, seat anchors, interactions or physics lifecycle.
func _limit_interior_furnishing_range(furnishing: Node3D) -> void:
	if furnishing is GeometryInstance3D:
		var geometry := furnishing as GeometryInstance3D
		geometry.visibility_range_end = 100.0
		geometry.visibility_range_end_margin = 10.0
		geometry.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	for child in furnishing.get_children():
		if child is Node3D:
			_limit_interior_furnishing_range(child as Node3D)


## Turned stock at the radial segmentation its own radius earns.
##
## `HeroShip` freezes every chamfered cylinder and frustum at 32 radial segments,
## from a 2 cm conduit to a metre-wide engine can. `ShipGeometryBudget.tube_segments`
## budgets each one from its own radius against the tube floor
## `TorusGeometryBudget` already uses for a torus cross-section. Radii, height,
## caps, rim chamfer and material are untouched, so the AABB is exact.
func _cylinder(
		parent: Node3D,
		node_name: String,
		position: Vector3,
		radius: float,
		height: float,
		material: Material,
		rotation_degrees_value := Vector3.ZERO
	) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation_degrees = rotation_degrees_value
	mesh_instance.mesh = ShipChamferedStock.turned_stock_mesh(
		radius, radius, height, _chamfered_cylinder_cache, true, true, material
	)
	parent.add_child(mesh_instance)
	return mesh_instance


func _frustum(
		parent: Node3D,
		node_name: String,
		position: Vector3,
		top_radius: float,
		bottom_radius: float,
		height: float,
		material: Material,
		rotation_degrees_value := Vector3.ZERO,
		cap_top := true,
		cap_bottom := true
	) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation_degrees = rotation_degrees_value
	mesh_instance.mesh = ShipChamferedStock.turned_stock_mesh(
		top_radius, bottom_radius, height, _chamfered_cylinder_cache,
		cap_top, cap_bottom, material
	)
	parent.add_child(mesh_instance)
	return mesh_instance
