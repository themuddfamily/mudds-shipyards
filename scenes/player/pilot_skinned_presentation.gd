class_name PilotSkinnedPresentation
extends Node3D

## Visual-only adapter for the original Blender-authored skinned pilot.
##
## The imported GLB owns deformation and visual pose clips only. CharacterBody3D
## collision, traversal, cameras, input, interaction, boarding and seat-following
## remain native gameplay authority in PlayerController.

const SCHEMA_VERSION := 2
const ASSET_PATH := "res://assets/models/pilot/pilot_motion_v2.glb"
const SOURCE_PATH := "res://art_source/pilot/pilot_motion_v2.blend"
const MANIFEST_PATH := "res://assets/models/pilot/pilot_motion_v2_asset_manifest.json"
## Re-frozen when the placeholder procedural pose tables were replaced with
## authored motion and the pinned Blender 4.0.2 generator was re-run.
##
## Reason: correcting the leg signs fixed a defect but left the clips as pose
## lerps between a handful of keys. Boarding folded a standing man in half on
## the spot; the walk and run were symmetric scissors whose arms swung with the
## same-side leg; idle's only travel was a 0.8 mm pelvis nudge, and that nudge
## was horizontal. The original nine clips are sampled from authored timing
## curves; landing recovery is a tenth imported clip.
##
##   GLB            b869688643a78ba1... -> b2d0c05e29c5ab03...
##   .blend         e7001460e6223b8f... -> aa0700ece03c76cd...
##   resource graph dc7167a7e66a36ad... -> f9f0b788a140656c...
##
## CHANGED: every animation curve; per-clip imported track count 17 -> 23, as
## the cycles now key the whole spine, both clavicles, both hands and a real
## pelvis translation instead of leaving them at rest.
## The amber harness release is intentionally a separate rigid mesh attached to
## spine_02 at runtime. Windows Forward+ intermittently expanded triangles from
## its former joined skinned surface into the reported screen-sized red panes;
## rigid single-bone detail has no reason to enter the GPU skinning buffer.
const EXPECTED_ASSET_SHA256 := "760db1cc8f524770b9290609201806feda546e5cfa6b290ad02d7dd12bc38659"
const EXPECTED_SOURCE_SHA256 := "c6ed2c39f2f4acdded8f216f9a48d38b8a6cadccc7df3695e394ec4e08a4e9db"
const EXPECTED_SOURCE_CONTENT_SHA256 := "a6ea2d53e335cf4cf6d10f080ad3188b329c9e93133b77aabcbdcc6bd2709dcb"
const EXPECTED_MESH_RESOURCE_PATH := ASSET_PATH + "::ArrayMesh_38ank"
const EXPECTED_RIGID_HARNESS_MESH_RESOURCE_PATH := ASSET_PATH + "::ArrayMesh_dfldj"
const EXPECTED_SKIN_RESOURCE_PATH := ASSET_PATH + "::Skin_l0rqn"
const EXPECTED_MATERIAL_RESOURCE_PATHS := [
	ASSET_PATH + "::StandardMaterial3D_jwsbr",
	ASSET_PATH + "::StandardMaterial3D_opf7r",
	ASSET_PATH + "::StandardMaterial3D_ox1kl",
	ASSET_PATH + "::StandardMaterial3D_w3v3p",
	ASSET_PATH + "::StandardMaterial3D_2f858",
	ASSET_PATH + "::StandardMaterial3D_s2leb",
	ASSET_PATH + "::StandardMaterial3D_uftr0",
	ASSET_PATH + "::StandardMaterial3D_des0f",
]
const EXPECTED_ANIMATION_RESOURCE_PATHS := {
	&"RESET": ASSET_PATH + "::Animation_78yge",
	&"airborne": ASSET_PATH + "::Animation_ptm1b",
	&"landing_recovery": ASSET_PATH + "::Animation_hq1nq",
	&"boarding": ASSET_PATH + "::Animation_5fek6",
	&"disembark_recovery": ASSET_PATH + "::Animation_bp0df",
	&"idle": ASSET_PATH + "::Animation_iusdu",
	&"jump": ASSET_PATH + "::Animation_yxp60",
	&"run": ASSET_PATH + "::Animation_3a2f5",
	&"seated_control": ASSET_PATH + "::Animation_at33j",
	&"walk": ASSET_PATH + "::Animation_spexa",
}

const EXPECTED_NODE_PATHS := {
	"PilotMotionImport": "Node3D",
	"PilotMotionImport/PilotArt": "Node3D",
	"PilotMotionImport/PilotArt/PilotRig": "Node3D",
	"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton": "Skeleton3D",
	"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/PilotSuit": "MeshInstance3D",
	"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/HarnessReleaseAttachment": "BoneAttachment3D",
	"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/HarnessReleaseAttachment/HarnessRelease": "MeshInstance3D",
	"PilotMotionImport/PilotAnimationPlayer": "AnimationPlayer",
}

const REQUIRED_BONE_PARENTS := {
	&"root": &"",
	&"pelvis": &"root",
	&"spine_01": &"pelvis",
	&"spine_02": &"spine_01",
	&"chest": &"spine_02",
	&"neck": &"chest",
	&"head": &"neck",
	&"clavicle_l": &"chest",
	&"upper_arm_l": &"clavicle_l",
	&"forearm_l": &"upper_arm_l",
	&"hand_l": &"forearm_l",
	&"clavicle_r": &"chest",
	&"upper_arm_r": &"clavicle_r",
	&"forearm_r": &"upper_arm_r",
	&"hand_r": &"forearm_r",
	&"thigh_l": &"pelvis",
	&"calf_l": &"thigh_l",
	&"foot_l": &"calf_l",
	&"toe_l": &"foot_l",
	&"thigh_r": &"pelvis",
	&"calf_r": &"thigh_r",
	&"foot_r": &"calf_r",
	&"toe_r": &"foot_r",
}

const REQUIRED_CLIP_DURATIONS := {
	&"RESET": 0.001,
	&"idle": 2.4,
	&"walk": 0.8,
	&"run": 0.56,
	&"jump": 0.42,
	&"airborne": 0.9,
	&"landing_recovery": 0.34,
	&"boarding": 1.1,
	&"seated_control": 2.4,
	&"disembark_recovery": 0.9,
}

const LOOPING_CLIPS := [&"idle", &"walk", &"run", &"airborne", &"seated_control"]
## Semantic mesh evidence (visor, chest plate and face status light) establishes
## that the raw imported suit looks along local +Z. PlayerController applies the
## mount-only PI yaw that converts this to its canonical local -Z travel/seat
## forward without altering the Blender resource or animation playback.
const IMPORTED_VISUAL_FORWARD_AXIS := Vector3.BACK
const PLAYER_CANONICAL_FORWARD_AXIS := Vector3.FORWARD
## The imported ankle joint is 0.15 m above the authored flat boot sole. The
## gameplay owner supplies a support point and its own movement-up direction;
## this presentation converts that detached observation back into an ankle
## target without moving the Player root. Its only physics access is one
## read-only toe ray per foot per tick (see [PilotFootIK]), cast in the same
## collision frame as the owner's ankle ray and skipped when gated.
const FOOT_SOLE_CLEARANCE_M := 0.15
const FOOT_PLACEMENT_MAX_CORRECTION_M := 0.10
const FOOT_PLACEMENT_MAX_SOLE_LIFT_M := 0.16
const FOOT_PLACEMENT_IDLE_BLEND_SECONDS := 0.12
const FOOT_PLACEMENT_CONTACT_LIMIT_M := 0.08
const FOOT_PLACEMENT_MAX_SOLE_TILT_RAD := PI / 6.0
const FOOT_PLACEMENT_SLOPE_FADE_RAD := PI / 180.0
const FOOT_PLACEMENT_MAX_PELVIS_DROP_M := 0.04
const FOOT_PLACEMENT_PELVIS_SPEED_MPS := 0.36
const FOOT_PLACEMENT_PLANTED_CORRECTION_M := 0.045
const FOOT_PLACEMENT_MOTION_STATES := [&"idle", &"walk", &"run", &"landing_recovery"]
const FOOT_CHAIN_BONES := {
	&"l": [&"thigh_l", &"calf_l", &"foot_l"],
	&"r": [&"thigh_r", &"calf_r", &"foot_r"],
}
## Per-foot IK on stepped support (stairs, deck lips, uneven terrain) while
## standing. A foot whose support is more than the planted tolerance below the
## other foot lowers the visual pelvis far enough for its leg to reach, and the
## higher foot folds its knee to stay on its own tread. Bounded by the
## controller's own step-up height so a ledge can never fold the pilot down.
const FOOT_IK_MAX_STEP_DROP_M := 0.32
const FOOT_IK_MAX_STEP_RISE_M := 0.32
const FOOT_IK_MAX_STEP_PELVIS_DROP_M := 0.26
## Leaves the reaching leg a centimetre short of locked straight.
const FOOT_IK_STEP_KNEE_SLACK_M := 0.01
## Pelvis travel speed while any part of a drop exceeds the ramp limit, so a
## stair stance settles in about a fifth of a second instead of seconds.
const FOOT_IK_STEP_PELVIS_SPEED_MPS := 0.9
## Rigid-boot bind-space point probed by the supplementary toe ray.
const FOOT_IK_TOE_PROBE_BIND_Z := 0.26
## Locomotion IK (walk/run). Each boot's stance weight comes from the live clip
## pose (see [PilotFootIK]): a stance boot's lowest sole corner is planted on
## its ray-found support within one stair step, a swing boot stays on the clip
## and only lifts to clear the support under or just ahead of its toe, and the
## visual pelvis follows continuously so the lower stance leg reaches its tread.
const FOOT_IK_LOCOMOTION_STATES := [&"walk", &"run"]
## Gap a planted sole keeps above its support, matching the sole-lift guard.
const FOOT_IK_PLANT_SOLE_GAP_M := 0.001
## Clearance a swing sole keeps over a tread that is higher than the deck the
## capsule stands on (the next stair nosing going up, a rising ramp).
const FOOT_IK_SWING_TREAD_CLEARANCE_M := 0.03
## A swing boot's toe ray looks this far ahead of the toe, so the boot starts
## to lift before it reaches the next riser instead of after it has cut in.
const FOOT_IK_SWING_TOE_PROBE_LEAD_M := 0.14
## While walking or running on stairs the pelvis may travel faster than the
## standing stair speed: this fraction of the capsule's planar speed, so it can
## always keep up with a 30/70 flight's average descent (0.43 x speed).
const FOOT_IK_LOCOMOTION_PELVIS_SPEED_PER_MPS := 0.6
## Bounds on the pelvis offset while it absorbs a capsule stair snap: negative
## raises the pelvis to hide a floor-snap drop, positive lowers it to hide a
## step-up.
const FOOT_IK_MIN_PELVIS_OFFSET_M := -0.32
const FOOT_IK_MAX_ABSORBED_PELVIS_DROP_M := 0.45
const PilotFootIKScript := preload("res://scripts/player/pilot_foot_ik.gd")
## 22 bone rotation tracks plus one pelvis position track. The import drops
## immutable tracks, so this is exactly the set of bones the authored clips
## actually move: everything but `root`, which stays invariant by contract
## because this asset never owns traversal or yaw.
const EXPECTED_CLIP_TRACK_COUNTS := {
	&"RESET": 23,
	&"idle": 23,
	&"walk": 23,
	&"run": 23,
	&"jump": 23,
	&"airborne": 23,
	&"landing_recovery": 23,
	&"boarding": 23,
	&"seated_control": 23,
	&"disembark_recovery": 23,
}
## Godot's platform glTF decoders can differ below one micro-unit when they
## normalize derived normals and tangents. Geometry, UVs, indices, skinning and
## authored animation data remain exact; only these unit-direction channels use
## a portable precision when the untouched source graph is first identified.
## The captured live integrity contract still hashes the full runtime arrays.
const SOURCE_DIRECTION_PRECISION := 0.000001
## Render layer reserved for "this avatar's own body, as seen by the observer
## riding it". Nothing else in the project uses a render layer other than 1, and
## every camera in the project keeps Godot's default all-layers cull mask, so a
## suit parked here is still drawn by every other camera in the scene -- the
## ship's chase camera, a second occupant's camera, and every capture harness.
## Only the one camera that has deliberately cleared this bit stops seeing it.
##
## This is the ONLY sanctioned mutation of the suit's render state, and it is
## sanctioned precisely because it is per-observer: hiding the pilot by
## `visible`, `transparency` or `cast_shadow` would remove him for everyone, and
## is exactly what the integrity contract below exists to catch.
const LOCAL_OBSERVER_CULL_LAYER := 20
const LOCAL_OBSERVER_CULL_MASK := 1 << (LOCAL_OBSERVER_CULL_LAYER - 1)

const FORBIDDEN_AUTHORITY_TYPES := [
	"CollisionObject3D",
	"CollisionShape3D",
	"Area3D",
	"Camera3D",
	"AudioStreamPlayer3D",
	"NavigationRegion3D",
	"NavigationAgent3D",
]

# Source-file digests, re-read only when a file's size or modified time changes.
static var _file_sha256_cache: Dictionary = {}
# Portable source signature of a mesh, keyed by the signature of the exact raw
# content it was derived from. Every instance still signs its own freshly loaded
# raw content; only the per-vertex canonicalisation is shared.
static var _portable_mesh_signature_cache: Dictionary = {}

var _import_root: Node3D
var _visual_root: Node3D
var _rig_root: Node3D
var _skeleton: Skeleton3D
var _animation_player: AnimationPlayer
var _harness_release_attachment: BoneAttachment3D
var _harness_release: MeshInstance3D
var _skinned_meshes: Array[MeshInstance3D] = []
# Only resource content is cached. Hierarchy, rig, skin, material and motion
# authority checks still observe the live graph on each runtime probe.
var _mesh_signature_cache: Dictionary = {}
var _animation_signature_cache: Dictionary = {}
# Per-key content of each clip, kept only while `_build_once()` signs every clip
# twice (before and after its track paths are retargeted).
var _animation_key_content_cache: Dictionary = {}
# Cache material metadata only; signatures still read every live storage value.
var _material_property_names_cache: Dictionary = {}
var _force_resource_scan := true
var _built := false
var _built_contract_captured := false
var _local_observer_culled := false
var _integrity_contract: Dictionary = {}
var _canonical_resource_contract: Dictionary = {}
var _foot_placement_attachment_generation := 0
var _foot_placement_attached := false
var _last_foot_placement_physics_frame := -1
var _idle_blend_sole_guard_until_frame := -1
var _foot_placement_snapshot: Dictionary = {}
var _visual_pelvis_drop_m := 0.0
var _visual_pelvis_source_position := Vector3.ZERO
var _visual_pelvis_applied_position := Vector3.ZERO
var _visual_pelvis_offset_applied := false
var _visual_pelvis_up_world := Vector3.UP
var _last_pelvis_release_physics_frame := -1
var _last_pelvis_animation_name := StringName()
var _last_pelvis_animation_time := -INF
var _foot_ik: PilotFootIKScript = PilotFootIKScript.new()
# Live integrity monitor. Armed by a passing audit; a watched change signal marks
# it dirty, which sends the next live probe back through the complete audit.
var _live_monitor_armed := false
var _live_monitor_dirty := true
var _live_watch_stale := true
var _live_watch_connections: Array = []
var _live_sweep_cursor := 0
var _live_node_records: Array = []
var _live_material_records: Array = []
var _live_animation_records: Array = []
var _live_mesh_records: Array = []
var _manifest_cache: Dictionary = {}


func _enter_tree() -> void:
	_release_live_watches()
	_clear_material_property_names_cache()
	_mesh_signature_cache.clear()
	_animation_signature_cache.clear()
	_foot_placement_attachment_generation += 1
	_foot_placement_attached = true
	_last_foot_placement_physics_frame = -1
	_idle_blend_sole_guard_until_frame = -1
	_visual_pelvis_drop_m = 0.0
	_visual_pelvis_offset_applied = false
	_visual_pelvis_up_world = Vector3.UP
	_last_pelvis_release_physics_frame = -1
	_last_pelvis_animation_name = &""
	_last_pelvis_animation_time = -INF
	# A fresh attachment snaps in at full weight; blend-in only follows a real
	# blend-out (seated, airborne, gated) on this attachment.
	_foot_ik.reset()
	_foot_placement_snapshot = _empty_foot_placement_snapshot(&"attached")


func _exit_tree() -> void:
	_release_live_watches()
	_clear_material_property_names_cache()
	_restore_visual_pelvis_source()
	_foot_ik.release(
		_skeleton if is_instance_valid(_skeleton) else null, _leg_ik_bone_indices()
	)
	_visual_pelvis_drop_m = 0.0
	_last_pelvis_release_physics_frame = -1
	_foot_placement_attached = false
	_last_foot_placement_physics_frame = -1
	_idle_blend_sole_guard_until_frame = -1
	_foot_placement_snapshot = _empty_foot_placement_snapshot(&"detached")


func _ready() -> void:
	_build_once()


## Children leave the tree before this presentation's `_exit_tree`, and a
## Skeleton3D outside the tree does not dirty its global poses on
## `set_bone_pose_*`. Put the clip pose back while the skeleton is still in the
## tree, or its stale IK global pose survives re-entry and the integrity audit
## rejects it as a persistent override (the pilot then falls back for good).
func _on_skeleton_tree_exiting() -> void:
	_restore_visual_pelvis_source()
	_foot_ik.release(_skeleton, _leg_ik_bone_indices())


func _build_once() -> void:
	if _built:
		return
	_built = true
	# Ignore the global ResourceLoader cache deeply. Imported GLB subresources
	# are shared by default, so accepting a cached scene would let an earlier
	# instance's in-place mutation become a later instance's trusted baseline.
	var packed := ResourceLoader.load(
		ASSET_PATH,
		"PackedScene",
		ResourceLoader.CACHE_MODE_IGNORE_DEEP
	) as PackedScene
	if packed == null:
		push_error("Unable to load the Blender-authored pilot asset")
		return
	# CACHE_MODE_IGNORE_DEEP gives this adapter a fresh imported scene and fresh
	# subresources without stripping their direct-GLB resource paths. Capture the
	# untouched source graph before the one permitted normalization below, so one
	# live pilot can neither poison a later instance's baseline nor mutate another
	# player's deformation library.
	_import_root = packed.instantiate(PackedScene.GEN_EDIT_STATE_DISABLED) as Node3D
	if _import_root == null:
		push_error("Unable to instantiate the Blender-authored pilot asset")
		return
	_import_root.name = "PilotMotionImport"
	add_child(_import_root)
	_visual_root = _import_root.get_node_or_null("PilotArt") as Node3D
	if _visual_root == null:
		_visual_root = _import_root.find_child("PilotArt", true, false) as Node3D
	if _visual_root != null:
		_rig_root = _visual_root.get_node_or_null("PilotRig") as Node3D
	if _rig_root != null:
		_skeleton = _rig_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if _skeleton == null and _rig_root != null:
		_skeleton = _rig_root.find_child("PilotSkeleton", true, false) as Skeleton3D
	_animation_player = _import_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _skeleton != null:
		_skeleton.tree_exiting.connect(_on_skeleton_tree_exiting)
	# Both captures run in this one synchronous build over the same freshly
	# loaded resources, starting from empty caches. Everything is therefore
	# signed here at least once, and the integrity capture may reuse what the
	# source capture just signed wherever its guard is unchanged. The animation
	# clips retargeted in between invalidate their own entries and are signed
	# again, reusing only their guard-verified key content.
	_force_resource_scan = false
	_capture_source_resource_contract()
	_normalize_runtime_names()
	_attach_rigid_harness_release()
	_collect_skinned_meshes()
	_capture_integrity_contract()
	_built_contract_captured = true
	_animation_key_content_cache.clear()
	_force_resource_scan = true


func _capture_source_resource_contract() -> void:
	_canonical_resource_contract.clear()
	if _import_root == null or _animation_player == null:
		return
	var source_meshes := _import_root.find_children("*", "MeshInstance3D", true, false)
	if source_meshes.size() != 2:
		return
	var suit := _import_root.find_child("PilotSuit", true, false) as MeshInstance3D
	var harness_release := _import_root.find_child("HarnessRelease", true, false) as MeshInstance3D
	if (
		suit == null or suit.mesh == null or suit.skin == null
		or harness_release == null or harness_release.mesh == null
		or harness_release.skin != null
		or not harness_release.skeleton.is_empty()
	):
		return
	var material_paths := PackedStringArray()
	var material_signatures := []
	for surface_index in suit.mesh.get_surface_count():
		var material := suit.mesh.surface_get_material(surface_index)
		material_paths.append(material.resource_path if material != null else "")
		material_signatures.append({
			"path": material.resource_path if material != null else "",
			"name": material.resource_name if material != null else "",
			"signature": _resource_signature(material),
		})
	var harness_material := harness_release.get_active_material(0)
	material_paths.append(
		harness_material.resource_path if harness_material != null else ""
	)
	material_signatures.append({
		"path": harness_material.resource_path if harness_material != null else "",
		"name": harness_material.resource_name if harness_material != null else "",
		"signature": _resource_signature(harness_material),
	})
	var animation_paths := {}
	var animation_signatures := []
	for animation_name in _animation_player.get_animation_list():
		var animation := _animation_player.get_animation(animation_name)
		animation_paths[animation_name] = animation.resource_path if animation != null else ""
		animation_signatures.append({
			"name": animation_name,
			"path": animation.resource_path if animation != null else "",
			"signature": _animation_signature(animation) if animation != null else "",
		})
	var source_signature_payload := {
		"nodes": _source_node_contract(),
		"mesh_path": suit.mesh.resource_path,
		"mesh_signature": _mesh_signature(suit.mesh, true),
		"rigid_harness_mesh_path": harness_release.mesh.resource_path,
		"rigid_harness_mesh_signature": _mesh_signature(harness_release.mesh, true),
		"skin_path": suit.skin.resource_path,
		"skin_signature": _variant_sha256(&"pilot_skin_v2", _skin_contract(suit.skin)),
		"materials": material_signatures,
		"animations": animation_signatures,
	}
	_canonical_resource_contract = {
		"source_asset_path": ASSET_PATH,
		"asset_sha256": _file_sha256(ASSET_PATH),
		"mesh_source_path": suit.mesh.resource_path,
		"skin_source_path": suit.skin.resource_path,
		"rigid_harness_mesh_source_path": harness_release.mesh.resource_path,
		"material_source_paths": material_paths,
		"animation_source_paths": animation_paths,
		"source_content_signature": _variant_sha256(
			&"pilot_source_resource_graph_v2",
			source_signature_payload
		),
	}


func _attach_rigid_harness_release() -> void:
	_harness_release = null
	_harness_release_attachment = null
	if _visual_root == null or _skeleton == null:
		return
	var source := _visual_root.get_node_or_null("HarnessRelease") as MeshInstance3D
	var spine_index := _skeleton.find_bone("spine_02")
	if (
		source == null or source.mesh == null or source.skin != null
		or not source.skeleton.is_empty() or spine_index < 0
	):
		return
	var attachment := BoneAttachment3D.new()
	attachment.name = "HarnessReleaseAttachment"
	attachment.bone_name = "spine_02"
	attachment.use_external_skeleton = false
	_skeleton.add_child(attachment)
	_skeleton.force_update_all_bone_transforms()
	# Preserve the authored rest-space placement while transferring ownership to
	# the live bone. Only this rigid node follows spine_02; its vertices never
	# enter a Skin or skeletal surface again.
	source.reparent(attachment, true)
	_harness_release_attachment = attachment
	_harness_release = source


func _source_node_contract() -> Array:
	var contract := []
	if _import_root == null:
		return contract
	var nodes: Array[Node] = [_import_root]
	for descendant in _import_root.find_children("*", "", true, false):
		if _is_engine_compat_simulator(descendant):
			continue
		nodes.append(descendant)
	for node in nodes:
		var script: Script = node.get_script() as Script
		var entry: Dictionary = {
			"path": String(_import_root.get_path_to(node)),
			"name": String(node.name),
			"class": node.get_class(),
			"process_mode": node.process_mode,
			"script_present": script != null,
			"script_path": script.resource_path if script != null else "",
		}
		if node is Node3D:
			var node_3d := node as Node3D
			entry["transform"] = node_3d.transform
			entry["top_level"] = node_3d.top_level
			entry["visible"] = node_3d.visible
			entry["visibility_parent"] = node_3d.visibility_parent
		if node is Skeleton3D:
			var skeleton := node as Skeleton3D
			entry["motion_scale"] = skeleton.motion_scale
			entry["show_rest_only"] = skeleton.show_rest_only
			entry["modifier_callback"] = skeleton.modifier_callback_mode_process
			entry["animate_physical_bones"] = skeleton.animate_physical_bones
			entry["bone_rest_contract"] = _skeleton_rest_contract(skeleton)
		elif node is MeshInstance3D:
			var mesh_instance := node as MeshInstance3D
			entry["mesh_path"] = (
				mesh_instance.mesh.resource_path if mesh_instance.mesh != null else ""
			)
			entry["skin_path"] = (
				mesh_instance.skin.resource_path if mesh_instance.skin != null else ""
			)
			entry["skeleton_path"] = mesh_instance.skeleton
			entry["layers"] = mesh_instance.layers
			entry["cast_shadow"] = mesh_instance.cast_shadow
			entry["transparency"] = mesh_instance.transparency
			entry["sorting_offset"] = mesh_instance.sorting_offset
			entry["sorting_use_aabb_center"] = mesh_instance.sorting_use_aabb_center
			entry["extra_cull_margin"] = mesh_instance.extra_cull_margin
			entry["custom_aabb"] = mesh_instance.custom_aabb
			entry["lod_bias"] = mesh_instance.lod_bias
			entry["ignore_occlusion_culling"] = mesh_instance.ignore_occlusion_culling
			entry["visibility_range_begin"] = mesh_instance.visibility_range_begin
			entry["visibility_range_begin_margin"] = mesh_instance.visibility_range_begin_margin
			entry["visibility_range_end"] = mesh_instance.visibility_range_end
			entry["visibility_range_end_margin"] = mesh_instance.visibility_range_end_margin
			entry["visibility_range_fade_mode"] = mesh_instance.visibility_range_fade_mode
		elif node is AnimationPlayer:
			var player := node as AnimationPlayer
			entry["root_node"] = player.root_node
			entry["root_motion_track"] = player.root_motion_track
			entry["root_motion_local"] = player.root_motion_local
			entry["deterministic"] = player.deterministic
			entry["callback_process"] = player.callback_mode_process
			entry["callback_method"] = player.callback_mode_method
			entry["callback_discrete"] = player.callback_mode_discrete
			entry["active"] = player.active
		contract.append(entry)
	return contract


func _normalize_runtime_names() -> void:
	if _animation_player != null:
		_animation_player.name = "PilotAnimationPlayer"
		_animation_player.callback_mode_process = (
			AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		)
	# Godot names a glTF armature node Skeleton3D regardless of Blender's
	# armature-data name. Publish the source contract at runtime and retarget the
	# imported track paths in place; no animations are allocated or copied.
	if _skeleton == null or _skeleton.name == &"PilotSkeleton":
		return
	var former_name := String(_skeleton.name)
	_skeleton.name = "PilotSkeleton"
	if _animation_player == null:
		return
	for clip_name in _animation_player.get_animation_list():
		var animation := _animation_player.get_animation(clip_name)
		if animation == null:
			continue
		for track_index in animation.get_track_count():
			var old_path := String(animation.track_get_path(track_index))
			var old_token := "/%s:" % former_name
			if old_path.contains(old_token):
				animation.track_set_path(
					track_index,
					NodePath(old_path.replace(old_token, "/PilotSkeleton:"))
				)


func _collect_skinned_meshes() -> void:
	_skinned_meshes.clear()
	if _visual_root == null or _skeleton == null:
		return
	for candidate in _visual_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := candidate as MeshInstance3D
		var linked_skeleton := mesh_instance.get_node_or_null(mesh_instance.skeleton)
		if mesh_instance.skin != null and linked_skeleton == _skeleton:
			_skinned_meshes.append(mesh_instance)


func _capture_integrity_contract() -> void:
	_integrity_contract.clear()
	if (
		_import_root == null
		or _visual_root == null
		or _rig_root == null
		or _skeleton == null
		or _animation_player == null
		or _harness_release_attachment == null
		or _harness_release == null
		or _skinned_meshes.size() != 1
	):
		return
	var suit := _skinned_meshes[0]
	if suit.mesh == null or suit.skin == null:
		return
	var node_contract := {}
	for relative_path in EXPECTED_NODE_PATHS:
		var node := get_node_or_null(NodePath(relative_path))
		if node == null:
			return
		node_contract[relative_path] = {
			"class": node.get_class(),
			"instance_id": node.get_instance_id(),
			"parent_id": (
				node.get_parent().get_instance_id()
				if node.get_parent() != null else 0
			),
			"transform": node.transform if node is Node3D else Transform3D.IDENTITY,
			"top_level": (node as Node3D).top_level if node is Node3D else false,
			"visible": (node as Node3D).visible if node is Node3D else true,
			"visibility_parent": (
				(node as Node3D).visibility_parent if node is Node3D else NodePath()
			),
			"script_id": (
				node.get_script().get_instance_id()
				if node.get_script() != null else 0
			),
			"process_mode": node.process_mode,
		}
	var rest_contract := []
	for bone_index in _skeleton.get_bone_count():
		rest_contract.append({
			"name": _skeleton.get_bone_name(bone_index),
			"parent": _skeleton.get_bone_parent(bone_index),
			"rest": _skeleton.get_bone_rest(bone_index),
			"enabled": _skeleton.is_bone_enabled(bone_index),
		})
	var bind_contract := []
	for bind_index in suit.skin.get_bind_count():
		bind_contract.append({
			"bone": suit.skin.get_bind_bone(bind_index),
			"name": suit.skin.get_bind_name(bind_index),
			"pose": suit.skin.get_bind_pose(bind_index),
		})
	var material_contract := []
	for surface_index in suit.mesh.get_surface_count():
		var material := suit.get_active_material(surface_index)
		material_contract.append({
			"instance_id": material.get_instance_id() if material != null else 0,
			"path": material.resource_path if material != null else "",
			"name": material.resource_name if material != null else "",
			"signature": _resource_signature(material),
		})
	var animation_contract := {}
	for clip_name in _animation_player.get_animation_list():
		var animation := _animation_player.get_animation(clip_name)
		animation_contract[clip_name] = {
			"instance_id": animation.get_instance_id(),
			"path": animation.resource_path,
			"signature": _animation_signature(animation),
		}
	_integrity_contract = {
		"node_contract": node_contract,
		"mesh_instance_id": suit.mesh.get_instance_id(),
		"mesh_path": suit.mesh.resource_path,
		"mesh_signature": _mesh_signature(suit.mesh),
		"suit_skeleton_path": suit.skeleton,
		"suit_material_override_id": (
			suit.material_override.get_instance_id()
			if suit.material_override != null else 0
		),
		"suit_material_overlay_id": (
			suit.material_overlay.get_instance_id()
			if suit.material_overlay != null else 0
		),
		"suit_layers": suit.layers,
		"suit_cast_shadow": suit.cast_shadow,
		"suit_transparency": suit.transparency,
		"suit_sorting_offset": suit.sorting_offset,
		"suit_sorting_use_aabb_center": suit.sorting_use_aabb_center,
		"suit_extra_cull_margin": suit.extra_cull_margin,
		"suit_custom_aabb": suit.custom_aabb,
		"suit_lod_bias": suit.lod_bias,
		"suit_ignore_occlusion_culling": suit.ignore_occlusion_culling,
		"suit_visibility_parent": suit.visibility_parent,
		"suit_visibility_range_begin": suit.visibility_range_begin,
		"suit_visibility_range_begin_margin": suit.visibility_range_begin_margin,
		"suit_visibility_range_end": suit.visibility_range_end,
		"suit_visibility_range_end_margin": suit.visibility_range_end_margin,
		"suit_visibility_range_fade_mode": suit.visibility_range_fade_mode,
		"skin_instance_id": suit.skin.get_instance_id(),
		"skin_path": suit.skin.resource_path,
		"bind_contract": bind_contract,
		"rest_contract": rest_contract,
		"skeleton_show_rest_only": _skeleton.show_rest_only,
		"skeleton_motion_scale": _skeleton.motion_scale,
		"skeleton_animate_physical_bones": _skeleton.animate_physical_bones,
		"skeleton_modifier_callback": _skeleton.modifier_callback_mode_process,
		"material_contract": material_contract,
		"harness_mesh_instance_id": _harness_release.mesh.get_instance_id(),
		"harness_mesh_path": _harness_release.mesh.resource_path,
		"harness_mesh_signature": _mesh_signature(_harness_release.mesh),
		"harness_material_instance_id": (
			_harness_release.get_active_material(0).get_instance_id()
			if _harness_release.get_active_material(0) != null else 0
		),
		"harness_material_path": (
			_harness_release.get_active_material(0).resource_path
			if _harness_release.get_active_material(0) != null else ""
		),
		"harness_material_signature": _resource_signature(
			_harness_release.get_active_material(0)
		),
		"harness_layers": _harness_release.layers,
		"harness_cast_shadow": _harness_release.cast_shadow,
		"harness_bone_name": _harness_release_attachment.bone_name,
		"harness_external_skeleton": _harness_release_attachment.use_external_skeleton,
		"animation_library_id": (
			_animation_player.get_animation_library(&"").get_instance_id()
			if _animation_player.get_animation_library(&"") != null else 0
		),
		"animation_root_node": _animation_player.root_node,
		"animation_root_motion_track": _animation_player.root_motion_track,
		"animation_root_motion_local": _animation_player.root_motion_local,
		"animation_deterministic": _animation_player.deterministic,
		"animation_callback_process": _animation_player.callback_mode_process,
		"animation_callback_method": _animation_player.callback_mode_method,
		"animation_callback_discrete": _animation_player.callback_mode_discrete,
		"animation_active": _animation_player.active,
		"animation_contract": animation_contract,
		"asset_sha256": _file_sha256(ASSET_PATH),
	}


func _append_integrity_errors(errors: PackedStringArray) -> void:
	if _integrity_contract.is_empty():
		errors.append("immutable pilot integrity contract was not captured")
		return
	# Export packs contain Godot's imported scene plus its remap rather than the
	# raw .glb/.blend authoring files. Direct source hashes are therefore an
	# editor/development assertion; exported builds retain the manifest and the
	# exact live resource/content contract below.
	if _force_resource_scan and FileAccess.file_exists(ASSET_PATH) and FileAccess.file_exists(SOURCE_PATH):
		if _file_sha256(ASSET_PATH) != str(_integrity_contract.get("asset_sha256", "")):
			errors.append("checked-in pilot GLB changed after contract capture")
		if (
			_file_sha256(ASSET_PATH) != EXPECTED_ASSET_SHA256
			or _file_sha256(SOURCE_PATH) != EXPECTED_SOURCE_SHA256
		):
			errors.append("pilot Blender source or runtime GLB hash drift")
	# Only an explicit audit re-reads the manifest; the live probe reuses the
	# copy that audit parsed, so play never touches the disk on a timer.
	if _force_resource_scan or _manifest_cache.is_empty():
		_manifest_cache = _read_manifest()
	var manifest := _manifest_cache
	if (
		str(manifest.get("glb_sha256", "")) != EXPECTED_ASSET_SHA256
		or str(manifest.get("blend_sha256", "")) != EXPECTED_SOURCE_SHA256
	):
		errors.append("pilot asset manifest hash contract drift")
	var source_animation_paths := _canonical_resource_contract.get(
		"animation_source_paths", {}
	) as Dictionary
	var source_material_paths := _canonical_resource_contract.get(
		"material_source_paths", PackedStringArray()
	) as PackedStringArray
	if (
		str(_canonical_resource_contract.get("source_asset_path", "")) != ASSET_PATH
		or str(_canonical_resource_contract.get("mesh_source_path", ""))
			!= EXPECTED_MESH_RESOURCE_PATH
		or str(_canonical_resource_contract.get("skin_source_path", ""))
			!= EXPECTED_SKIN_RESOURCE_PATH
		or str(_canonical_resource_contract.get("rigid_harness_mesh_source_path", ""))
			!= EXPECTED_RIGID_HARNESS_MESH_RESOURCE_PATH
		or source_material_paths != PackedStringArray(EXPECTED_MATERIAL_RESOURCE_PATHS)
		or source_animation_paths != EXPECTED_ANIMATION_RESOURCE_PATHS
	):
		errors.append("pilot source subresource provenance contract drift")
	if (
		str(_canonical_resource_contract.get("source_content_signature", ""))
			!= EXPECTED_SOURCE_CONTENT_SHA256
	):
		errors.append("pilot pre-normalization source content signature drift")
	if FileAccess.file_exists(ASSET_PATH) and (
		str(_canonical_resource_contract.get("asset_sha256", ""))
			!= EXPECTED_ASSET_SHA256
	):
		errors.append("pilot source GLB hash was not canonical before normalization")
	if name != &"PilotSkinnedPresentation":
		errors.append("pilot presentation wrapper identity drift")
	var expected_nodes := _integrity_contract.get("node_contract", {}) as Dictionary
	for relative_path in EXPECTED_NODE_PATHS:
		var node := get_node_or_null(NodePath(relative_path))
		var expected := expected_nodes.get(relative_path, {}) as Dictionary
		if node == null:
			errors.append("required runtime node is missing or detached: %s" % relative_path)
			continue
		if (
			node.get_class() != str(expected.get("class", ""))
			or node.get_instance_id() != int(expected.get("instance_id", 0))
			or node.get_parent() == null
			or node.get_parent().get_instance_id() != int(expected.get("parent_id", 0))
		):
			errors.append("runtime node identity or parent drift: %s" % relative_path)
		if (
			(node.get_script().get_instance_id() if node.get_script() != null else 0)
				!= int(expected.get("script_id", 0))
			or node.process_mode != int(expected.get("process_mode", -1))
		):
			errors.append("runtime node script or process-mode drift: %s" % relative_path)
		if node is Node3D:
			var node_3d := node as Node3D
			if (
				not (node_3d is BoneAttachment3D)
				and not node_3d.transform.is_equal_approx(
					expected.get("transform", Transform3D.IDENTITY)
				)
			):
				errors.append("runtime node transform drift: %s" % relative_path)
			if node_3d.top_level != bool(expected.get("top_level", false)):
				errors.append("runtime node top-level drift: %s" % relative_path)
			if (
				node_3d.visible != bool(expected.get("visible", false))
				or node_3d.visibility_parent
					!= expected.get("visibility_parent", NodePath("__missing__"))
			):
				errors.append("runtime node visibility contract drift: %s" % relative_path)
	var observed_paths := {}
	for node in find_children("*", "", true, false):
		if _is_engine_compat_simulator(node):
			continue
		observed_paths[String(get_path_to(node))] = node.get_class()
	if observed_paths != EXPECTED_NODE_PATHS:
		errors.append("authored pilot runtime node roster drift")
	var simulators := find_children("*", "PhysicalBoneSimulator3D", true, false)
	if (
		simulators.size() != 1
		or not _is_engine_compat_simulator(simulators[0])
		or simulators[0].get_script() != null
		or simulators[0].process_mode != Node.PROCESS_MODE_INHERIT
		or (simulators[0] as PhysicalBoneSimulator3D).is_simulating_physics()
		or not find_children("*", "PhysicalBone3D", true, false).is_empty()
	):
		errors.append("engine pilot compatibility simulator contract drift")
	if not visible or not is_visible_in_tree():
		errors.append("pilot presentation wrapper is hidden")
	for required_visual in [_import_root, _visual_root, _rig_root, _skeleton]:
		if is_instance_valid(required_visual) and (
			not required_visual.visible
			or not required_visual.is_visible_in_tree()
		):
			errors.append("required pilot visual hierarchy is hidden: %s" % required_visual.name)

	var suit := get_node_or_null(
		"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/PilotSuit"
	) as MeshInstance3D
	if suit == null:
		return
	if not suit.visible or not suit.is_visible_in_tree():
		errors.append("PilotSuit is hidden")
	if suit.mesh == null or (
		suit.mesh.get_instance_id() != int(_integrity_contract.get("mesh_instance_id", 0))
		or suit.mesh.resource_path != str(_integrity_contract.get("mesh_path", ""))
		or _mesh_signature(suit.mesh) != str(_integrity_contract.get("mesh_signature", ""))
	):
		errors.append("PilotSuit mesh resource or content drift")
	if not _suit_render_state_matches(suit):
		errors.append("PilotSuit deformation target or render-state drift")
	if suit.skin == null or (
		suit.skin.get_instance_id() != int(_integrity_contract.get("skin_instance_id", 0))
		or suit.skin.resource_path != str(_integrity_contract.get("skin_path", ""))
		or _skin_contract(suit.skin) != _integrity_contract.get("bind_contract", [])
	):
		errors.append("PilotSuit Skin resource or bind contract drift")
	if is_instance_valid(_skeleton) and _skeleton_rest_contract(_skeleton) != _integrity_contract.get("rest_contract", []):
		errors.append("PilotSkeleton rest or topology contract drift")
	if is_instance_valid(_skeleton) and _has_effective_bone_pose_override(_skeleton):
		errors.append("PilotSkeleton contains a persistent global-pose override")
	if is_instance_valid(_skeleton) and not _skeleton_processing_matches():
		errors.append("PilotSkeleton deformation processing drift")
	if suit.mesh != null:
		var expected_materials := _integrity_contract.get("material_contract", []) as Array
		if suit.mesh.get_surface_count() != expected_materials.size():
			errors.append("PilotSuit material surface roster drift")
		else:
			for surface_index in suit.mesh.get_surface_count():
				var material := suit.get_active_material(surface_index)
				var expected_material := expected_materials[surface_index] as Dictionary
				if (
					material == null
					or material.get_instance_id() != int(expected_material.get("instance_id", 0))
					or material.resource_path != str(expected_material.get("path", ""))
					or material.resource_name != str(expected_material.get("name", ""))
					or _resource_signature(material) != str(expected_material.get("signature", ""))
				):
					errors.append("PilotSuit active material drift at surface %d" % surface_index)

	var harness_material := (
		_harness_release.get_active_material(0)
		if is_instance_valid(_harness_release) else null
	)
	if (
		not _harness_attachment_state_matches()
		or _mesh_signature(_harness_release.mesh)
			!= str(_integrity_contract.get("harness_mesh_signature", ""))
		or _resource_signature(harness_material)
			!= str(_integrity_contract.get("harness_material_signature", ""))
	):
		errors.append("rigid harness-release attachment contract drift")

	var animation_players := find_children("*", "AnimationPlayer", true, false)
	if animation_players.size() != 1 or animation_players[0] != _animation_player:
		errors.append("pilot must own exactly one imported AnimationPlayer")
	if not is_instance_valid(_animation_player):
		return
	if not _animation_player_sampling_matches():
		errors.append("imported AnimationPlayer sampling contract drift")
	var library := _animation_player.get_animation_library(&"")
	if library == null or library.get_instance_id() != int(_integrity_contract.get("animation_library_id", 0)):
		errors.append("imported AnimationLibrary identity drift")
	var expected_animations := _integrity_contract.get("animation_contract", {}) as Dictionary
	if _animation_player.get_animation_list().size() != expected_animations.size():
		errors.append("imported animation roster drift")
	for clip_name in expected_animations:
		var animation := _animation_player.get_animation(clip_name)
		var expected_animation := expected_animations[clip_name] as Dictionary
		if (
			animation == null
			or animation.get_instance_id() != int(expected_animation.get("instance_id", 0))
			or animation.resource_path != str(expected_animation.get("path", ""))
			or _animation_signature(animation) != str(expected_animation.get("signature", ""))
		):
			errors.append("imported animation resource or track drift: %s" % clip_name)


func _suit_render_state_matches(suit: MeshInstance3D) -> bool:
	return not (
		suit.skeleton != _integrity_contract.get("suit_skeleton_path", NodePath())
		or suit.get_node_or_null(suit.skeleton) != _skeleton
		or (suit.material_override.get_instance_id() if suit.material_override != null else 0)
			!= int(_integrity_contract.get("suit_material_override_id", 0))
		or (suit.material_overlay.get_instance_id() if suit.material_overlay != null else 0)
			!= int(_integrity_contract.get("suit_material_overlay_id", 0))
		or suit.layers != get_expected_suit_render_layers()
		or suit.cast_shadow != int(_integrity_contract.get("suit_cast_shadow", 0))
		or not is_equal_approx(
			suit.transparency,
			float(_integrity_contract.get("suit_transparency", -1.0))
		)
		or not is_equal_approx(
			suit.sorting_offset,
			float(_integrity_contract.get("suit_sorting_offset", INF))
		)
		or suit.sorting_use_aabb_center
			!= bool(_integrity_contract.get("suit_sorting_use_aabb_center", false))
		or not is_equal_approx(
			suit.extra_cull_margin,
			float(_integrity_contract.get("suit_extra_cull_margin", INF))
		)
		or not suit.custom_aabb.is_equal_approx(
			_integrity_contract.get("suit_custom_aabb", AABB(Vector3.ZERO, Vector3(INF, INF, INF)))
		)
		or not is_equal_approx(
			suit.lod_bias,
			float(_integrity_contract.get("suit_lod_bias", INF))
		)
		or suit.ignore_occlusion_culling
			!= bool(_integrity_contract.get("suit_ignore_occlusion_culling", true))
		or suit.visibility_parent
			!= _integrity_contract.get("suit_visibility_parent", NodePath("__missing__"))
		or not is_equal_approx(
			suit.visibility_range_begin,
			float(_integrity_contract.get("suit_visibility_range_begin", -1.0))
		)
		or not is_equal_approx(
			suit.visibility_range_begin_margin,
			float(_integrity_contract.get("suit_visibility_range_begin_margin", -1.0))
		)
		or not is_equal_approx(
			suit.visibility_range_end,
			float(_integrity_contract.get("suit_visibility_range_end", -1.0))
		)
		or not is_equal_approx(
			suit.visibility_range_end_margin,
			float(_integrity_contract.get("suit_visibility_range_end_margin", -1.0))
		)
		or suit.visibility_range_fade_mode
			!= int(_integrity_contract.get("suit_visibility_range_fade_mode", -1))
	)


func _skeleton_processing_matches() -> bool:
	return not (
		_skeleton.show_rest_only
			!= bool(_integrity_contract.get("skeleton_show_rest_only", true))
		or not is_equal_approx(
			_skeleton.motion_scale,
			float(_integrity_contract.get("skeleton_motion_scale", -1.0))
		)
		or _skeleton.animate_physical_bones
			!= bool(_integrity_contract.get("skeleton_animate_physical_bones", false))
		or _skeleton.modifier_callback_mode_process
			!= int(_integrity_contract.get("skeleton_modifier_callback", -1))
	)


## Everything in the rigid harness-release contract except resource content.
func _harness_attachment_state_matches() -> bool:
	if not is_instance_valid(_harness_release_attachment) or not is_instance_valid(_harness_release):
		return false
	var harness_material := _harness_release.get_active_material(0)
	return not (
		_harness_release_attachment.get_parent() != _skeleton
		or _harness_release_attachment.bone_name
			!= StringName(_integrity_contract.get("harness_bone_name", &""))
		or _harness_release_attachment.use_external_skeleton
			!= bool(_integrity_contract.get("harness_external_skeleton", true))
		or _harness_release.get_parent() != _harness_release_attachment
		or _harness_release.skin != null
		or not _harness_release.skeleton.is_empty()
		or _harness_release.mesh == null
		or _harness_release.mesh.get_instance_id()
			!= int(_integrity_contract.get("harness_mesh_instance_id", 0))
		or _harness_release.mesh.resource_path
			!= str(_integrity_contract.get("harness_mesh_path", ""))
		or harness_material == null
		or harness_material.get_instance_id()
			!= int(_integrity_contract.get("harness_material_instance_id", 0))
		or harness_material.resource_path
			!= str(_integrity_contract.get("harness_material_path", ""))
		or _harness_release.layers != get_expected_suit_render_layers()
		or _harness_release.cast_shadow
			!= int(_integrity_contract.get("harness_cast_shadow", 0))
	)


func _animation_player_sampling_matches() -> bool:
	return not (
		_animation_player.root_node
			!= _integrity_contract.get("animation_root_node", NodePath())
		or _animation_player.root_motion_track
			!= _integrity_contract.get("animation_root_motion_track", NodePath("__missing__"))
		or _animation_player.root_motion_local
			!= bool(_integrity_contract.get("animation_root_motion_local", true))
		or _animation_player.deterministic
			!= bool(_integrity_contract.get("animation_deterministic", true))
		or _animation_player.callback_mode_process
			!= int(_integrity_contract.get("animation_callback_process", -1))
		or _animation_player.callback_mode_method
			!= int(_integrity_contract.get("animation_callback_method", -1))
		or _animation_player.callback_mode_discrete
			!= int(_integrity_contract.get("animation_callback_discrete", -1))
		or _animation_player.active
			!= bool(_integrity_contract.get("animation_active", false))
	)


## Cheap periodic integrity probe for the owning Player.
##
## `get_asset_audit_report()` remains the only authority that can declare this
## presentation invalid. Once an audit has passed, the monitor is armed and this
## probe only has to establish that nothing can have changed that verdict:
##
## - every engine change signal on the audited hierarchy and resources marks the
##   monitor dirty, and a dirty (or never armed) monitor re-runs the complete
##   live audit;
## - node, render, driver and identity state that changes without a signal is
##   compared against the captured contract on every probe;
## - resource content the engine can change silently (material parameters,
##   animation keys, rest and bind poses) is re-signed one resource per probe,
##   so the whole set is revisited every few seconds without a frame spike.
##
## Any doubt falls back to the complete live audit, so the probe can never
## reject on its own. It reads no file and downloads no mesh buffer.
func probe_live_integrity() -> bool:
	if (
		_live_monitor_armed
		and not _live_monitor_dirty
		and is_inside_tree()
		and _live_invariants_hold()
		and _advance_live_sweep()
	):
		return true
	return bool(get_asset_audit_report(false).get("valid", false))


## Makes the next live probe re-run the complete live audit.
func request_complete_live_probe() -> void:
	_live_monitor_dirty = true


func _mark_live_monitor_dirty() -> void:
	_live_monitor_dirty = true


func _mark_live_watches_stale() -> void:
	_live_monitor_dirty = true
	_live_watch_stale = true


func _watch_live_signal(source: Object, signal_name: StringName, handler: Callable) -> void:
	if source == null or not source.has_signal(signal_name):
		return
	if not source.is_connected(signal_name, handler):
		source.connect(signal_name, handler)
	_live_watch_connections.append([source.get_instance_id(), signal_name, handler])


func _release_live_watches() -> void:
	for watch: Array in _live_watch_connections:
		var source := instance_from_id(int(watch[0]))
		if source != null and source.is_connected(watch[1], watch[2]):
			source.disconnect(watch[1], watch[2])
	_live_watch_connections.clear()
	_live_node_records.clear()
	_live_material_records.clear()
	_live_animation_records.clear()
	_live_mesh_records.clear()
	_live_watch_stale = true
	_live_monitor_dirty = true
	_live_monitor_armed = false


## Called only when an audit has just passed.
func _arm_live_monitor() -> void:
	if not is_inside_tree() or _integrity_contract.is_empty():
		_live_monitor_armed = false
		return
	if _live_watch_stale:
		_rebind_live_watches()
	_live_monitor_armed = not _live_watch_stale
	_live_monitor_dirty = _live_watch_stale


func _rebind_live_watches() -> void:
	_release_live_watches()
	var suit := get_node_or_null(
		"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/PilotSuit"
	) as MeshInstance3D
	if (
		suit == null or suit.mesh == null or suit.skin == null
		or not is_instance_valid(_skeleton)
		or not is_instance_valid(_animation_player)
		or not is_instance_valid(_harness_release)
		or _harness_release.mesh == null
	):
		return
	var library := _animation_player.get_animation_library(&"")
	if library == null:
		return
	var changed := _mark_live_monitor_dirty
	var restructured := _mark_live_watches_stale
	var restructured_child := restructured.unbind(1)
	var expected_nodes := _integrity_contract.get("node_contract", {}) as Dictionary
	_watch_live_signal(self, &"child_entered_tree", restructured_child)
	_watch_live_signal(self, &"child_exiting_tree", restructured_child)
	_watch_live_signal(self, &"renamed", changed)
	_watch_live_signal(self, &"visibility_changed", changed)
	for relative_path in EXPECTED_NODE_PATHS:
		var node := get_node_or_null(NodePath(relative_path))
		if node == null or not expected_nodes.has(relative_path):
			_release_live_watches()
			return
		_watch_live_signal(node, &"child_entered_tree", restructured_child)
		_watch_live_signal(node, &"child_exiting_tree", restructured_child)
		_watch_live_signal(node, &"renamed", restructured)
		_watch_live_signal(node, &"script_changed", changed)
		_watch_live_signal(node, &"visibility_changed", changed)
		_live_node_records.append([node, expected_nodes[relative_path]])
	# The engine's internal compatibility simulator is outside the path roster.
	for child in _skeleton.get_children(true):
		_watch_live_signal(child, &"child_entered_tree", restructured_child)
		_watch_live_signal(child, &"script_changed", changed)
	_watch_live_signal(_skeleton, &"bone_enabled_changed", changed.unbind(1))
	_watch_live_signal(_skeleton, &"show_rest_only_changed", changed)
	_watch_live_signal(suit.skin, &"changed", changed)
	for mesh: Mesh in [suit.mesh, _harness_release.mesh]:
		_watch_live_signal(mesh, &"changed", changed)
		_live_mesh_records.append([mesh, _mesh_shape_guard(mesh)])
	var expected_materials := _integrity_contract.get("material_contract", []) as Array
	for surface_index in suit.mesh.get_surface_count():
		if surface_index >= expected_materials.size():
			_release_live_watches()
			return
		var material := suit.get_active_material(surface_index)
		var expected_material := expected_materials[surface_index] as Dictionary
		_watch_live_signal(material, &"changed", changed)
		_watch_live_signal(material, &"property_list_changed", changed)
		_live_material_records.append([
			suit, surface_index, int(expected_material.get("instance_id", 0)),
			str(expected_material.get("signature", "")),
		])
	var harness_material := _harness_release.get_active_material(0)
	_watch_live_signal(harness_material, &"changed", changed)
	_watch_live_signal(harness_material, &"property_list_changed", changed)
	_live_material_records.append([
		_harness_release, 0, int(_integrity_contract.get("harness_material_instance_id", 0)),
		str(_integrity_contract.get("harness_material_signature", "")),
	])
	_watch_live_signal(_animation_player, &"animation_list_changed", restructured)
	_watch_live_signal(_animation_player, &"animation_libraries_updated", restructured)
	_watch_live_signal(library, &"animation_added", restructured_child)
	_watch_live_signal(library, &"animation_removed", restructured_child)
	_watch_live_signal(library, &"animation_renamed", restructured.unbind(2))
	_watch_live_signal(library, &"changed", changed)
	var expected_animations := _integrity_contract.get("animation_contract", {}) as Dictionary
	for clip_name in expected_animations:
		var animation := _animation_player.get_animation(clip_name)
		var expected_animation := expected_animations[clip_name] as Dictionary
		_watch_live_signal(animation, &"changed", changed)
		_live_animation_records.append([
			clip_name, int(expected_animation.get("instance_id", 0)),
			str(expected_animation.get("signature", "")),
		])
	_live_watch_stale = false


## Signal-free state, compared against the captured contract on every probe.
func _live_invariants_hold() -> bool:
	if (
		name != &"PilotSkinnedPresentation"
		or not visible
		or not is_visible_in_tree()
		or top_level
		or not transform.is_equal_approx(Transform3D.IDENTITY)
		or _integrity_contract.is_empty()
		or not is_instance_valid(_import_root)
		or not is_instance_valid(_visual_root)
		or not is_instance_valid(_rig_root)
		or not is_instance_valid(_skeleton)
		or not is_instance_valid(_animation_player)
		or _skinned_meshes.size() != 1
		or not is_instance_valid(_skinned_meshes[0])
	):
		return false
	for record: Array in _live_node_records:
		var node := record[0] as Node
		var expected := record[1] as Dictionary
		if not is_instance_valid(node):
			return false
		var parent := node.get_parent()
		if (
			parent == null
			or parent.get_instance_id() != int(expected.get("parent_id", 0))
			or node.process_mode != int(expected.get("process_mode", -1))
			or (node.get_script().get_instance_id() if node.get_script() != null else 0)
				!= int(expected.get("script_id", 0))
		):
			return false
		if node is Node3D:
			var node_3d := node as Node3D
			if (
				node_3d.top_level != bool(expected.get("top_level", false))
				or node_3d.visible != bool(expected.get("visible", false))
				or node_3d.visibility_parent
					!= expected.get("visibility_parent", NodePath("__missing__"))
				or (
					not (node_3d is BoneAttachment3D)
					and not node_3d.transform.is_equal_approx(
						expected.get("transform", Transform3D.IDENTITY)
					)
				)
			):
				return false
	for source_node: Node3D in [_visual_root, _rig_root, _skeleton]:
		if not source_node.transform.is_equal_approx(Transform3D.IDENTITY):
			return false
	var suit := _skinned_meshes[0]
	if (
		suit.mesh == null
		or suit.mesh.get_instance_id() != int(_integrity_contract.get("mesh_instance_id", 0))
		or suit.skin == null
		or suit.skin.get_instance_id() != int(_integrity_contract.get("skin_instance_id", 0))
		or not _suit_render_state_matches(suit)
		or not _skeleton_processing_matches()
		or not _harness_attachment_state_matches()
		or not _animation_player_sampling_matches()
		or _animation_player.callback_mode_process
			!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	):
		return false
	for record: Array in _live_material_records:
		var owner_mesh := record[0] as MeshInstance3D
		if not is_instance_valid(owner_mesh):
			return false
		var material := owner_mesh.get_active_material(int(record[1]))
		if material == null or material.get_instance_id() != int(record[2]):
			return false
	var library := _animation_player.get_animation_library(&"")
	if (
		library == null
		or library.get_instance_id() != int(_integrity_contract.get("animation_library_id", 0))
	):
		return false
	for record: Array in _live_animation_records:
		var animation := _animation_player.get_animation(record[0])
		if animation == null or animation.get_instance_id() != int(record[1]):
			return false
	for record: Array in _live_mesh_records:
		var mesh := record[0] as Mesh
		if mesh == null or _mesh_shape_guard(mesh) != record[1]:
			return false
	return true


## Mesh state that can be read without downloading any vertex buffer.
func _mesh_shape_guard(mesh: Mesh) -> Array:
	var guard := [
		mesh.get_surface_count(), mesh.get_blend_shape_mode(), mesh.get_blend_shape_count(),
		mesh.get_aabb(), mesh.custom_aabb,
	]
	if mesh is ArrayMesh:
		var shadow := (mesh as ArrayMesh).shadow_mesh
		guard.append(shadow.get_instance_id() if shadow != null else 0)
	return guard


## Re-signs one silently mutable resource per probe, round-robin.
func _advance_live_sweep() -> bool:
	var material_count := _live_material_records.size()
	var animation_count := _live_animation_records.size()
	var cursor := _live_sweep_cursor % (material_count + animation_count + 1)
	_live_sweep_cursor = cursor + 1
	_force_resource_scan = false
	if cursor < material_count:
		var record := _live_material_records[cursor] as Array
		var material := (record[0] as MeshInstance3D).get_active_material(int(record[1]))
		return _resource_signature(material) == str(record[3])
	if cursor < material_count + animation_count:
		var record := _live_animation_records[cursor - material_count] as Array
		var animation := _animation_player.get_animation(record[0])
		return animation != null and _animation_signature(animation) == str(record[2])
	var suit := _skinned_meshes[0]
	return (
		_skin_contract(suit.skin) == _integrity_contract.get("bind_contract", [])
		and _skeleton_rest_contract(_skeleton) == _integrity_contract.get("rest_contract", [])
		and not _has_effective_bone_pose_override(_skeleton)
	)


func _is_engine_compat_simulator(node: Node) -> bool:
	if not is_instance_valid(_skeleton):
		return false
	var runtime_name := String(node.name)
	const GENERATED_PREFIX := "@PhysicalBoneSimulator3D@"
	return (
		node is PhysicalBoneSimulator3D
		and node.get_parent() == _skeleton
		and runtime_name.begins_with(GENERATED_PREFIX)
		and runtime_name.trim_prefix(GENERATED_PREFIX).is_valid_int()
		and _skeleton.get_children(true).has(node)
		and not _skeleton.get_children(false).has(node)
	)


static func _file_sha256(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var stamp := [FileAccess.get_modified_time(path), FileAccess.get_size(path)]
	var cached: Variant = _file_sha256_cache.get(path)
	if cached is Array and (cached as Array)[0] == stamp:
		return str((cached as Array)[1])
	var digest := FileAccess.get_sha256(path)
	_file_sha256_cache[path] = [stamp, digest]
	return digest


func _read_manifest() -> Dictionary:
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed as Dictionary if parsed is Dictionary else {}


func _skeleton_rest_contract(skeleton: Skeleton3D) -> Array:
	var result := []
	for bone_index in skeleton.get_bone_count():
		result.append({
			"name": skeleton.get_bone_name(bone_index),
			"parent": skeleton.get_bone_parent(bone_index),
			"rest": skeleton.get_bone_rest(bone_index),
			"enabled": skeleton.is_bone_enabled(bone_index),
		})
	return result


func _has_effective_bone_pose_override(skeleton: Skeleton3D) -> bool:
	skeleton.force_update_all_bone_transforms()
	var expected_global_poses := _expected_global_bone_poses(skeleton)
	for bone_index in skeleton.get_bone_count():
		if not skeleton.get_bone_global_pose(bone_index).is_equal_approx(
			expected_global_poses[bone_index]
		):
			return true
	# Godot exposes an override's transform but not its blend amount. An active
	# persistent override can exactly equal the current animated pose and thus arm
	# a future freeze while the comparison above is still equal. Perturb the root
	# pose once, compare the complete hierarchy, and synchronously restore it. An
	# inactive cleared override follows the root; an active skeleton-space override
	# does not. No sampled pose is retained or included in the immutable contract.
	if skeleton.get_bone_count() > 0:
		var root_index := 0
		for bone_index in skeleton.get_bone_count():
			if skeleton.get_bone_parent(bone_index) < 0:
				root_index = bone_index
				break
		var original_root_pose := skeleton.get_bone_pose(root_index)
		var probe_root_pose := original_root_pose
		probe_root_pose.origin += Vector3(0.173, -0.119, 0.137)
		skeleton.set_bone_pose(root_index, probe_root_pose)
		skeleton.force_update_all_bone_transforms()
		var probe_expected := _expected_global_bone_poses(skeleton)
		var override_is_active := false
		for bone_index in skeleton.get_bone_count():
			if not skeleton.get_bone_global_pose(bone_index).is_equal_approx(
				probe_expected[bone_index]
			):
				override_is_active = true
				break
		skeleton.set_bone_pose(root_index, original_root_pose)
		skeleton.force_update_all_bone_transforms()
		if override_is_active:
			return true
	return false


func _expected_global_bone_poses(skeleton: Skeleton3D) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for bone_index in skeleton.get_bone_count():
		var parent_index := skeleton.get_bone_parent(bone_index)
		var local_pose := skeleton.get_bone_pose(bone_index)
		result.append(
			result[parent_index] * local_pose
			if parent_index >= 0 else local_pose
		)
	return result


func _skin_contract(skin: Skin) -> Array:
	var result := []
	for bind_index in skin.get_bind_count():
		result.append({
			"bone": skin.get_bind_bone(bind_index),
			"name": skin.get_bind_name(bind_index),
			"pose": skin.get_bind_pose(bind_index),
		})
	return result


func _resource_signature(resource: Resource) -> String:
	if resource == null:
		return ""
	var properties := {}
	for property_name in _resource_storage_property_names(resource):
		var value: Variant = resource.get(property_name)
		if value is Resource:
			var child_resource := value as Resource
			properties[property_name] = {
				"class": child_resource.get_class(),
				"path": child_resource.resource_path,
				"name": child_resource.resource_name,
			}
		else:
			properties[property_name] = value
	return _variant_sha256(&"pilot_resource_v2", properties)


func _resource_storage_property_names(resource: Resource) -> Array[StringName]:
	# Scripted/custom resources can change storage usage without notification.
	# Built-in BaseMaterial3D setters notify property-list changes synchronously.
	if (
		_force_resource_scan
		or resource.get_class() != &"StandardMaterial3D"
		or resource.get_script() != null
	):
		return _scan_resource_storage_property_names(resource)
	var physical_light_units := bool(ProjectSettings.get_setting(
		"rendering/lights_and_shadows/use_physical_light_units", false
	))
	var instance_id := resource.get_instance_id()
	var cached: Dictionary = _material_property_names_cache.get(instance_id, {})
	if not cached.is_empty() and (cached["resource"] as WeakRef).get_ref() == resource:
		if cached["names"] != null and cached["physical_light_units"] == physical_light_units:
			return cached["names"]
	var names := _scan_resource_storage_property_names(resource)
	var invalidate := _invalidate_material_property_names.bind(instance_id)
	if not resource.property_list_changed.is_connected(invalidate):
		resource.property_list_changed.connect(invalidate)
	_material_property_names_cache[instance_id] = {
		"resource": weakref(resource), "names": names,
		"physical_light_units": physical_light_units,
	}
	return names


func _scan_resource_storage_property_names(resource: Resource) -> Array[StringName]:
	var names: Array[StringName] = []
	for property in resource.get_property_list():
		if (int(property.get("usage", 0)) & PROPERTY_USAGE_STORAGE) == 0:
			continue
		var property_name := StringName(property.get("name", &""))
		if property_name not in [&"resource_path", &"resource_name", &"resource_local_to_scene"]:
			names.append(property_name)
	return names


func _invalidate_material_property_names(instance_id: int) -> void:
	# Retain the weak reference so detach can disconnect even invalidated entries.
	if _material_property_names_cache.has(instance_id):
		_material_property_names_cache[instance_id]["names"] = null


func _clear_material_property_names_cache() -> void:
	for instance_id: int in _material_property_names_cache:
		var resource := (
			_material_property_names_cache[instance_id]["resource"] as WeakRef
		).get_ref() as Resource
		if resource == null:
			continue
		var invalidate := _invalidate_material_property_names.bind(instance_id)
		if resource.property_list_changed.is_connected(invalidate):
			resource.property_list_changed.disconnect(invalidate)
	_material_property_names_cache.clear()


func _mesh_signature(mesh: Mesh, portable_source: bool = false) -> String:
	var instance_id := mesh.get_instance_id()
	# Metadata setters and deserialization through _surfaces can be silent.
	# Supported engines track server mutations without downloading GPU buffers.
	# Keep the packed-buffer guard for official and unsupported renderers.
	var guard := [
		mesh.get_surface_count(), mesh.get_blend_shape_mode(),
		mesh.get_aabb(), mesh.custom_aabb,
	]
	for index in mesh.get_blend_shape_count():
		guard.append(mesh.get_blend_shape_name(index))
	if mesh is ArrayMesh:
		var mesh_rid := mesh.get_rid()
		var content_revision := 0
		if RenderingServer.has_method(&"mesh_get_content_revision"):
			content_revision = int(RenderingServer.call(&"mesh_get_content_revision", mesh_rid))
		if content_revision > 0:
			guard.append([mesh_rid, content_revision])
		else:
			guard.append(mesh.get("_surfaces"))
		var shadow := (mesh as ArrayMesh).shadow_mesh
		guard.append(shadow != null)
		guard.append(shadow.resource_path if shadow != null else "")
	var cached: Dictionary = _mesh_signature_cache.get(instance_id, {})
	if not portable_source and not _force_resource_scan and cached.get("guard") == guard:
		return str(cached.signature)
	var raw_signature := ""
	if portable_source:
		raw_signature = _mesh_signature(mesh)
		var portable: Variant = _portable_mesh_signature_cache.get(raw_signature)
		if portable is String and not raw_signature.is_empty():
			return portable
	var invalidate := _invalidate_mesh_signature.bind(instance_id)
	if not mesh.changed.is_connected(invalidate):
		mesh.changed.connect(invalidate)
	var content := [{
		"aabb": mesh.get_aabb(),
		"custom_aabb": mesh.custom_aabb,
	}]
	for surface_index in mesh.get_surface_count():
		var server_surface := RenderingServer.mesh_get_surface(
			mesh.get_rid(),
			surface_index
		) as Dictionary
		content.append({
			"primitive": mesh.surface_get_primitive_type(surface_index),
			"format": mesh.surface_get_format(surface_index),
			"arrays": (
				_canonical_source_surface_arrays(mesh.surface_get_arrays(surface_index))
				if portable_source else mesh.surface_get_arrays(surface_index)
			),
			"lods": server_surface.get("lods", {}),
		})
	var blend_shapes := []
	for blend_shape_index in mesh.get_blend_shape_count():
		blend_shapes.append({
			"name": mesh.get_blend_shape_name(blend_shape_index),
			"arrays": mesh.surface_get_blend_shape_arrays(blend_shape_index),
		})
	content.append({
		"blend_shape_mode": mesh.get_blend_shape_mode(),
		"blend_shapes": blend_shapes,
		"shadow_mesh_present": (
			mesh is ArrayMesh and (mesh as ArrayMesh).shadow_mesh != null
		),
		"shadow_mesh_path": (
			(mesh as ArrayMesh).shadow_mesh.resource_path
			if mesh is ArrayMesh and (mesh as ArrayMesh).shadow_mesh != null else ""
		),
	})
	var signature_domain: StringName = (
		&"pilot_source_mesh_v2" if portable_source else &"pilot_mesh_v2"
	)
	var signature := _variant_sha256(signature_domain, content)
	if not portable_source:
		_mesh_signature_cache[instance_id] = {"guard": guard, "signature": signature}
	elif not raw_signature.is_empty() and not signature.is_empty():
		_portable_mesh_signature_cache[raw_signature] = signature
	return signature


func _invalidate_mesh_signature(instance_id: int) -> void:
	_mesh_signature_cache.erase(instance_id)


func _invalidate_animation_signature(instance_id: int) -> void:
	_animation_signature_cache.erase(instance_id)


func _canonical_source_surface_arrays(surface_arrays: Array) -> Array:
	# Only the two direction arrays are rewritten, so only they are copied. Adding
	# +0.0 is `_canonical_source_direction()`'s signed-zero fold: it turns -0.0
	# into 0.0 and leaves every other value bit-identical.
	var canonical := surface_arrays.duplicate()
	var normals := (canonical[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	for normal_index in normals.size():
		var normal := normals[normal_index]
		normals[normal_index] = Vector3(
			snappedf(normal.x, SOURCE_DIRECTION_PRECISION) + 0.0,
			snappedf(normal.y, SOURCE_DIRECTION_PRECISION) + 0.0,
			snappedf(normal.z, SOURCE_DIRECTION_PRECISION) + 0.0
		)
	canonical[Mesh.ARRAY_NORMAL] = normals
	var tangents := (canonical[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate()
	for tangent_index in tangents.size():
		tangents[tangent_index] = snappedf(tangents[tangent_index], SOURCE_DIRECTION_PRECISION) + 0.0
	canonical[Mesh.ARRAY_TANGENT] = tangents
	return canonical


func _canonical_source_direction(value: float) -> float:
	var canonical := snappedf(value, SOURCE_DIRECTION_PRECISION)
	return 0.0 if canonical == 0.0 else canonical


func _animation_signature(animation: Animation) -> String:
	var instance_id := animation.get_instance_id()
	# Key-time and imported-flag setters can be silent. Serialized key arrays
	# also catch property-based key replacement, without rebuilding per-key
	# dictionaries and hashing every authored clip during normal movement.
	var guard := [animation.length, animation.loop_mode, animation.step]
	for index in animation.get_track_count():
		guard.append(animation.track_is_imported(index))
		guard.append(animation.get("tracks/%d/keys" % index))
		# Serialized transform keys narrow times to real_t, while the live API
		# stores doubles. Preserve exact detection of silent key-time edits.
		var key_times := PackedFloat64Array()
		key_times.resize(animation.track_get_key_count(index))
		for key_index in key_times.size():
			key_times[key_index] = animation.track_get_key_time(index, key_index)
		guard.append(key_times)
	var cached: Dictionary = _animation_signature_cache.get(instance_id, {})
	if not _force_resource_scan and cached.get("guard") == guard:
		return str(cached.signature)
	var invalidate := _invalidate_animation_signature.bind(instance_id)
	if not animation.changed.is_connected(invalidate):
		animation.changed.connect(invalidate)
	var content := {
		"length": animation.length,
		"loop_mode": animation.loop_mode,
		"step": animation.step,
		"tracks": [],
	}
	# The guard above carries every key time, transition and value, so equal
	# guards mean the per-key content built for the previous signing is current.
	var key_cache: Dictionary = _animation_key_content_cache.get(instance_id, {})
	var reusable_keys: Array = []
	if (
		not _force_resource_scan
		and key_cache.get("guard") == guard
		and (key_cache.tracks as Array).size() == animation.get_track_count()
	):
		reusable_keys = key_cache.tracks as Array
	var built_keys := []
	for track_index in animation.get_track_count():
		var track := {
			"type": animation.track_get_type(track_index),
			"path": animation.track_get_path(track_index),
			"imported": animation.track_is_imported(track_index),
			"enabled": animation.track_is_enabled(track_index),
			"interpolation": animation.track_get_interpolation_type(track_index),
			"loop_wrap": animation.track_get_interpolation_loop_wrap(track_index),
			"keys": [],
		}
		if track_index < reusable_keys.size():
			track.keys = reusable_keys[track_index]
		else:
			for key_index in animation.track_get_key_count(track_index):
				track.keys.append({
					"time": animation.track_get_key_time(track_index, key_index),
					"transition": animation.track_get_key_transition(track_index, key_index),
					"value": animation.track_get_key_value(track_index, key_index),
				})
		built_keys.append(track.keys)
		content.tracks.append(track)
	if _animation_key_content_cache.has(instance_id) or not _built_contract_captured:
		_animation_key_content_cache[instance_id] = {"guard": guard, "tracks": built_keys}
	var signature := _variant_sha256(&"pilot_animation_v2", content)
	_animation_signature_cache[instance_id] = {"guard": guard, "signature": signature}
	return signature


func _variant_sha256(domain: StringName, value: Variant) -> String:
	var hashing := HashingContext.new()
	if hashing.start(HashingContext.HASH_SHA256) != OK:
		return ""
	hashing.update(var_to_bytes([domain, value]))
	return hashing.finish().hex_encode()


# Explicit audits always rescan source bytes and resources. The player uses a
# live resource probe: disk source changes cannot alter an already loaded pilot.
func get_asset_audit_report(full_resource_scan: bool = true) -> Dictionary:
	_force_resource_scan = full_resource_scan
	var errors := PackedStringArray()
	_append_integrity_errors(errors)
	if _import_root == null or not is_instance_valid(_import_root):
		errors.append("imported pilot container is missing")
	if _visual_root == null or not is_instance_valid(_visual_root):
		errors.append("PilotArt root is missing")
	if not is_instance_valid(_rig_root) or _rig_root.name != &"PilotRig":
		errors.append("PilotRig root is missing")
	if not is_instance_valid(_skeleton) or _skeleton.name != &"PilotSkeleton":
		errors.append("PilotSkeleton runtime root is missing")
	if not is_instance_valid(_animation_player) or _animation_player.name != &"PilotAnimationPlayer":
		errors.append("PilotAnimationPlayer is missing")

	if not transform.is_equal_approx(Transform3D.IDENTITY) or top_level:
		errors.append("presentation adapter transform is not identity")
	for source_node in [_visual_root, _rig_root, _skeleton]:
		if is_instance_valid(source_node) and not source_node.transform.is_equal_approx(Transform3D.IDENTITY):
			errors.append("imported hierarchy transform is not identity: %s" % source_node.name)

	var observed_bones := PackedStringArray()
	if is_instance_valid(_skeleton):
		for bone_index in _skeleton.get_bone_count():
			observed_bones.append(String(_skeleton.get_bone_name(bone_index)))
		if _skeleton.get_bone_count() != REQUIRED_BONE_PARENTS.size():
			errors.append("skeleton does not contain the exact authored bone set")
		for bone_name: StringName in REQUIRED_BONE_PARENTS:
			var bone_index := _skeleton.find_bone(String(bone_name))
			if bone_index < 0:
				errors.append("required bone is missing: %s" % bone_name)
				continue
			var expected_parent := REQUIRED_BONE_PARENTS[bone_name] as StringName
			var actual_parent_index := _skeleton.get_bone_parent(bone_index)
			var actual_parent: StringName = (
				_skeleton.get_bone_name(actual_parent_index)
				if actual_parent_index >= 0 else &""
			)
			if actual_parent != expected_parent:
				errors.append("bone parent drift: %s" % bone_name)

	var imported_track_count := 0
	var root_motion := _audit_root_motion()
	if is_instance_valid(_animation_player):
		if (
			_animation_player.callback_mode_process
			!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		):
			errors.append("imported motion is not configured for deterministic manual sampling")
		var animation_names := _animation_player.get_animation_list()
		if animation_names.size() != REQUIRED_CLIP_DURATIONS.size():
			errors.append("animation player does not contain the exact imported clip library")
		for clip_name: StringName in REQUIRED_CLIP_DURATIONS:
			if not _animation_player.has_animation(clip_name):
				errors.append("required imported clip is missing: %s" % clip_name)
				continue
			var animation := _animation_player.get_animation(clip_name)
			var expected_duration := float(REQUIRED_CLIP_DURATIONS[clip_name])
			if absf(animation.length - expected_duration) > 0.002:
				errors.append("authored clip duration drift: %s" % clip_name)
			var expected_loop := LOOPING_CLIPS.has(clip_name)
			var actual_loop := animation.loop_mode != Animation.LOOP_NONE
			if actual_loop != expected_loop:
				errors.append("authored clip loop contract drift: %s" % clip_name)
			if animation.get_track_count() == 0:
				errors.append("authored clip has no deformation tracks: %s" % clip_name)
			if animation.get_track_count() != int(EXPECTED_CLIP_TRACK_COUNTS[clip_name]):
				errors.append("authored clip track roster drift: %s" % clip_name)
			for track_index in animation.get_track_count():
				var track_path := animation.track_get_path(track_index)
				var animation_root := _animation_player.get_node_or_null(
					NodePath(_animation_player.root_node)
				)
				var track_target := animation_root.get_node_or_null(
					NodePath(track_path.get_concatenated_names())
				) if animation_root != null else null
				var bone_name := (
					String(track_path.get_subname(0))
					if track_path.get_subname_count() == 1 else ""
				)
				if (
					not is_instance_valid(_skeleton)
					or track_target != _skeleton
					or _skeleton.find_bone(bone_name) < 0
					or animation.track_get_type(track_index) not in [
						Animation.TYPE_POSITION_3D,
						Animation.TYPE_ROTATION_3D,
						Animation.TYPE_SCALE_3D,
					]
				):
					errors.append("clip contains a non-skeleton or unknown-bone track: %s" % clip_name)
					break
				if animation.track_is_imported(track_index):
					imported_track_count += 1
				else:
					errors.append("clip contains a runtime-generated track: %s" % clip_name)
					break
		if _animation_player.get_animation_library_list() != [&""]:
			errors.append("imported clips are not exposed through one default library")
	if float(root_motion.horizontal_metres) > 0.0001:
		errors.append("root bone contains forbidden horizontal motion")
	if float(root_motion.yaw_radians) > 0.0001:
		errors.append("root bone contains forbidden yaw motion")

	if _skinned_meshes.size() != 1:
		errors.append("pilot must publish exactly one joined skinned mesh")
	var weighted_bone_count := 0
	var material_roles := PackedStringArray()
	for mesh_instance in _skinned_meshes:
		if not is_instance_valid(mesh_instance):
			continue
		if mesh_instance.skin != null:
			weighted_bone_count = maxi(weighted_bone_count, mesh_instance.skin.get_bind_count())
		if mesh_instance.mesh != null:
			for surface_index in mesh_instance.mesh.get_surface_count():
				var surface_material := mesh_instance.get_active_material(surface_index)
				if surface_material != null and not material_roles.has(surface_material.resource_name):
					material_roles.append(surface_material.resource_name)
	if is_instance_valid(_harness_release):
		var harness_material := _harness_release.get_active_material(0)
		if harness_material != null and not material_roles.has(harness_material.resource_name):
			material_roles.append(harness_material.resource_name)
	if weighted_bone_count != REQUIRED_BONE_PARENTS.size():
		errors.append("skin does not bind the exact authored skeleton")
	if material_roles.size() != 8:
		errors.append("pilot presentation does not preserve the exact eight-role material separation")

	var forbidden_count := 0
	for type_name in FORBIDDEN_AUTHORITY_TYPES:
		forbidden_count += find_children("*", type_name, true, false).size()
	if forbidden_count != 0:
		errors.append("imported pilot subtree contains gameplay-authority nodes")
	var bounds := _calculate_bind_bounds()
	if bounds.size.y < 1.85 or bounds.size.y > 2.0:
		errors.append("pilot bind silhouette is outside the practical architecture envelope")
	if absf(bounds.position.y) > 0.002:
		errors.append("pilot boot soles do not meet the authored ground plane")
	var source_material_paths := PackedStringArray(
		_canonical_resource_contract.get("material_source_paths", PackedStringArray())
	)
	var source_animation_paths := (
		_canonical_resource_contract.get("animation_source_paths", {}) as Dictionary
	).duplicate(true)
	if errors.is_empty():
		_arm_live_monitor()
	else:
		_live_monitor_armed = false

	return {
		"schema_version": SCHEMA_VERSION,
		"valid": errors.is_empty(),
		"errors": errors,
		"version": &"blender_skinned_v2",
		"authorship": &"original_script_assisted_blender",
		"motion_capture": false,
		"runtime_clip_generation": false,
		"asset_path": ASSET_PATH,
		"source_path": SOURCE_PATH,
		"source_asset_path": str(
			_canonical_resource_contract.get("source_asset_path", "")
		),
		"source_mesh_resource_path": str(
			_canonical_resource_contract.get("mesh_source_path", "")
		),
		"source_skin_resource_path": str(
			_canonical_resource_contract.get("skin_source_path", "")
		),
		"source_rigid_harness_mesh_resource_path": str(
			_canonical_resource_contract.get("rigid_harness_mesh_source_path", "")
		),
		"source_material_resource_paths": source_material_paths,
		"source_animation_resource_paths": source_animation_paths,
		"source_content_signature": str(
			_canonical_resource_contract.get("source_content_signature", "")
		),
		"resource_cache_isolated": not _canonical_resource_contract.is_empty(),
		"gameplay_authority": false,
		"visual_root": _visual_root,
		"skeleton": _skeleton,
		"animation_player": _animation_player,
		"bone_count": observed_bones.size(),
		"bone_names": observed_bones,
		"clip_count": REQUIRED_CLIP_DURATIONS.size(),
		"imported_track_count": imported_track_count,
		"skinned_mesh_count": _skinned_meshes.size(),
		"rigid_harness_mesh_count": 1 if is_instance_valid(_harness_release) else 0,
		"weighted_bone_count": weighted_bone_count,
		"material_roles": material_roles,
		"material_role_count": material_roles.size(),
		"bind_bounds": bounds,
		"ground_contact_y_bind": bounds.position.y,
		"root_motion_horizontal_m": root_motion.horizontal_metres,
		"root_motion_yaw_rad": root_motion.yaw_radians,
		"imported_visual_forward_axis": IMPORTED_VISUAL_FORWARD_AXIS,
		"player_canonical_forward_axis": PLAYER_CANONICAL_FORWARD_AXIS,
		"visual_forward_direction": get_visual_forward_direction(),
		"forbidden_authority_node_count": forbidden_count,
		"identity_transform": transform.is_equal_approx(Transform3D.IDENTITY),
		"integrity_contract_captured": not _integrity_contract.is_empty(),
	}


func _audit_root_motion() -> Dictionary:
	var maximum_horizontal := 0.0
	var maximum_yaw := 0.0
	if not is_instance_valid(_animation_player):
		return {"horizontal_metres": maximum_horizontal, "yaw_radians": maximum_yaw}
	for clip_name in _animation_player.get_animation_list():
		var animation := _animation_player.get_animation(clip_name)
		if animation == null:
			continue
		for track_index in animation.get_track_count():
			var track_path := animation.track_get_path(track_index)
			if track_path.get_subname_count() == 0 or track_path.get_subname(0) != &"root":
				continue
			for key_index in animation.track_get_key_count(track_index):
				var value: Variant = animation.track_get_key_value(track_index, key_index)
				if value is Vector3 and animation.track_get_type(track_index) == Animation.TYPE_POSITION_3D:
					var translation := value as Vector3
					maximum_horizontal = maxf(
						maximum_horizontal,
						Vector2(translation.x, translation.z).length()
					)
				elif value is Quaternion and animation.track_get_type(track_index) == Animation.TYPE_ROTATION_3D:
					maximum_yaw = maxf(maximum_yaw, absf((value as Quaternion).get_euler().y))
	return {"horizontal_metres": maximum_horizontal, "yaw_radians": maximum_yaw}


func _calculate_bind_bounds() -> AABB:
	var has_bounds := false
	var minimum := Vector3.ZERO
	var maximum := Vector3.ZERO
	if not is_instance_valid(_visual_root) or not _visual_root.is_inside_tree():
		return AABB()
	var to_visual := _visual_root.global_transform.affine_inverse()
	for mesh_instance in _skinned_meshes:
		if not is_instance_valid(mesh_instance) or not mesh_instance.is_inside_tree():
			continue
		var transform_to_visual := to_visual * mesh_instance.global_transform
		for corner in _aabb_corners(mesh_instance.get_aabb()):
			var point := transform_to_visual * corner
			if not has_bounds:
				minimum = point
				maximum = point
				has_bounds = true
			else:
				minimum = minimum.min(point)
				maximum = maximum.max(point)
	return AABB(minimum, maximum - minimum) if has_bounds else AABB()


func _aabb_corners(bounds: AABB) -> Array[Vector3]:
	var corners: Array[Vector3] = []
	for x in [bounds.position.x, bounds.end.x]:
		for y in [bounds.position.y, bounds.end.y]:
			for z in [bounds.position.z, bounds.end.z]:
				corners.append(Vector3(x, y, z))
	return corners


## Moves the skinned suit onto [constant LOCAL_OBSERVER_CULL_LAYER] so a single
## camera can stop drawing it, and back to its captured layers when released.
##
## This exists for the on-foot first-person view: the observer riding this body
## must not be shown the inside of its own skull, while every other observer --
## a second occupant, the craft's chase camera, a capture harness -- must keep
## seeing the pilot walk, run and idle exactly as authored. Per-observer culling
## is the only mechanism that can express that; `visible` cannot.
##
## Deformation, clip playback, materials, shadow casting and the whole node
## roster are untouched. The suit keeps casting its shadow while culled, so a
## first-person player still sees his own shadow on the deck.
func set_local_observer_culled(culled: bool) -> bool:
	var suit := get_node_or_null(
		"PilotMotionImport/PilotArt/PilotRig/PilotSkeleton/PilotSuit"
	) as MeshInstance3D
	if (
		suit == null or not is_instance_valid(_harness_release)
		or _integrity_contract.is_empty()
	):
		return false
	_local_observer_culled = culled
	suit.layers = get_expected_suit_render_layers()
	_harness_release.layers = get_expected_suit_render_layers()
	return true


func is_local_observer_culled() -> bool:
	return _local_observer_culled


## Render layers the suit is contractually required to be on right now. This is
## the captured value except while [method set_local_observer_culled] is engaged,
## which is the single declared exception. Any other layer value is still drift.
func get_expected_suit_render_layers() -> int:
	if _local_observer_culled:
		return LOCAL_OBSERVER_CULL_MASK
	return int(_integrity_contract.get("suit_layers", 0))


func get_animation_player() -> AnimationPlayer:
	return _animation_player if is_instance_valid(_animation_player) else null


func get_skeleton() -> Skeleton3D:
	return _skeleton if is_instance_valid(_skeleton) else null


## Returns only the current animated ankle origins. Physics ownership remains
## outside this subtree; the caller may use these points to sample support once
## and return detached finite observations through [method apply_foot_placement].
func get_animated_foot_anchors() -> Dictionary:
	if not _foot_placement_attached or not is_instance_valid(_skeleton):
		return {}
	_skeleton.force_update_all_bone_transforms()
	var result := {}
	for side: StringName in FOOT_CHAIN_BONES:
		var foot_name: StringName = FOOT_CHAIN_BONES[side][2]
		var foot_index := _skeleton.find_bone(foot_name)
		if foot_index < 0:
			return {}
		var ankle_local := _skeleton.get_bone_global_pose(foot_index).origin
		result[side] = _skeleton.global_transform * ankle_local
	return result.duplicate(true)


func get_foot_placement_attachment_generation() -> int:
	return _foot_placement_attachment_generation


func get_foot_placement_snapshot() -> Dictionary:
	var snapshot := _foot_placement_snapshot.duplicate(true)
	# Counted when read rather than on every physics tick.
	snapshot["modifier_node_count"] = find_children(
		"*", "SkeletonModifier3D", true, false
	).size()
	return snapshot


## True when this physics tick's foot IK is gated (beyond the camera distance,
## a remote-driven body on a headless peer, a shaking carried frame) or the
## presentation is detached. Such a tick only blends the last solve out, so the
## gameplay owner can skip its own ankle support rays for it. Read-only apart
## from the gate's once-per-tick bookkeeping, which is keyed to the tick.
func is_foot_support_sampling_gated() -> bool:
	if not _foot_placement_attached or not is_inside_tree():
		return true
	return not _foot_ik.evaluate_gate(self, Engine.get_physics_frames()).is_empty()


## Applies one caller-physics sample after the imported AnimationPlayer has
## advanced. The operation changes only the current pelvis/thigh/calf/foot bone poses;
## it creates no modifier nodes, edits no animation resource, and has no body,
## collision, input, camera, traversal, or timing authority.
func apply_foot_placement(sample: Variant, expected_attachment_generation: int) -> Dictionary:
	var reason := step_foot_placement(sample, expected_attachment_generation)
	return _foot_placement_result(
		reason == &"foot_placement_inactive" or reason == &"foot_placement_applied", reason
	)


## Per-tick form of [method apply_foot_placement] for the owning Player: the same
## solve, returning only the outcome reason instead of a detached result tree.
func step_foot_placement(sample: Variant, expected_attachment_generation: int) -> StringName:
	if (
		not _foot_placement_attached
		or not is_inside_tree()
		or expected_attachment_generation != _foot_placement_attachment_generation
		or not sample is Dictionary
		or not is_instance_valid(_skeleton)
	):
		return &"stale_foot_placement_attachment"
	var observation := sample as Dictionary
	var physics_frame := int(observation.get("physics_frame", -1))
	var motion_state := StringName(observation.get("motion_state", &""))
	var movement_up: Variant = observation.get("movement_up", Vector3.ZERO)
	var feet: Variant = observation.get("feet", {})
	if (
		physics_frame < 0
		or physics_frame <= _last_foot_placement_physics_frame
		or not movement_up is Vector3
		or not (movement_up as Vector3).is_finite()
		or (movement_up as Vector3).is_zero_approx()
		or not feet is Dictionary
	):
		return &"invalid_foot_placement_sample"
	_last_foot_placement_physics_frame = physics_frame
	# The blend can keep an old moving sole below the floor after the controller
	# has already entered idle. Retain the sole guard only for that blend; the
	# settled idle solver needs its original ankle/plane placement on ramps.
	var previous_motion_state := StringName(_foot_placement_snapshot.get("motion_state", &""))
	if motion_state == &"idle" and previous_motion_state in [&"walk", &"run"]:
		_idle_blend_sole_guard_until_frame = physics_frame + ceili(
			FOOT_PLACEMENT_IDLE_BLEND_SECONDS * Engine.physics_ticks_per_second
		)
	elif motion_state != &"idle":
		_idle_blend_sole_guard_until_frame = -1
	var guard_idle_blend := motion_state == &"idle" and physics_frame <= _idle_blend_sole_guard_until_frame
	var animation_advanced := is_instance_valid(_animation_player) and (
		_animation_player.assigned_animation != _last_pelvis_animation_name
		or not is_equal_approx(
			_animation_player.current_animation_position, _last_pelvis_animation_time
		)
	)
	var normalized_up := (movement_up as Vector3).normalized()
	_visual_pelvis_up_world = normalized_up
	_restore_visual_pelvis_source()
	var leg_bones := _leg_ik_bone_indices()
	var gate := _foot_ik.evaluate_gate(self, physics_frame)
	if motion_state not in FOOT_PLACEMENT_MOTION_STATES or not gate.is_empty():
		_advance_visual_pelvis_release()
		_foot_ik.apply_leg_residual(_skeleton, leg_bones, physics_frame)
		_foot_placement_snapshot = _empty_foot_placement_snapshot(
			&"motion_state_inactive" if gate.is_empty() else gate,
			physics_frame, motion_state
		)
		return &"foot_placement_inactive"
	# Every solve starts from the clip pose, never from last tick's IK.
	_foot_ik.restore_leg_sources(_skeleton, leg_bones)
	if motion_state == &"idle":
		_foot_ik.step_weight(1.0, physics_frame)
	else:
		# Walk, run and landing recovery rely on the sole lift to keep a boot out
		# of the deck from the first grounded tick; only standing fades in.
		_foot_ik.snap_weight(physics_frame)
	# Stance per boot, read from the clip pose before any IK. Standing holds both
	# boots planted; the moving-to-idle blend judges by sole height alone.
	var locomotion := motion_state in FOOT_IK_LOCOMOTION_STATES
	var clip_clock := _clip_clock()
	if locomotion or guard_idle_blend:
		_foot_ik.update_stance(
			_clip_stance_samples(), StringName(clip_clock[0]), float(clip_clock[1]),
			float(clip_clock[2]), physics_frame, guard_idle_blend
		)
	else:
		_foot_ik.hold_stance_planted(StringName(clip_clock[0]), float(clip_clock[1]), physics_frame)
	var stance: Dictionary = _foot_ik.stance_weights.duplicate()
	_foot_ik.toe_probe_count = 0
	var supports := {}
	for side: StringName in FOOT_CHAIN_BONES:
		var heel_support: Variant = (feet as Dictionary).get(side, null)
		var toe_lead := 0.0
		if locomotion:
			toe_lead = FOOT_IK_SWING_TOE_PROBE_LEAD_M * (1.0 - clampf(float(stance.get(side, 1.0)), 0.0, 1.0))
		supports[side] = PilotFootIKScript.merge_toe_support(
			heel_support,
			_foot_ik.probe_toe_support(self, _toe_probe_world(side, toe_lead), normalized_up)
		)
	# A capsule stair snap (floor snap down a riser, step-up assist) moves the
	# whole suit a riser in one tick. While walking or running the pelvis offset
	# absorbs it, so the torso stays where it was and eases onto the new tread.
	var body_step := _foot_ik.take_body_step(self, normalized_up, physics_frame, locomotion)
	if body_step != 0.0:
		_visual_pelvis_drop_m = clampf(
			_visual_pelvis_drop_m + body_step,
			FOOT_IK_MIN_PELVIS_OFFSET_M, FOOT_IK_MAX_ABSORBED_PELVIS_DROP_M
		)
	var absorbed_drop := _visual_pelvis_drop_m
	if animation_advanced:
		# A shared hip drop is safe while standing on two planted boots. Walk and
		# run drop only as far as their stance boots need (weighted by stance), so
		# a swing boot is never driven through the deck by a standing drop.
		var needed_drop := 0.0
		var speed_floor := 0.0
		if motion_state == &"idle":
			needed_drop = _required_visual_pelvis_drop(supports, normalized_up)
			if not guard_idle_blend:
				needed_drop = maxf(needed_drop, _required_step_pelvis_drop(supports, normalized_up))
			else:
				# Stopping on stairs: keep the stance boot on its lower tread.
				var stopping := _required_locomotion_pelvis_drop(supports, normalized_up, stance)
				if stopping.y > 0.5:
					needed_drop = maxf(needed_drop, stopping.x)
		elif locomotion:
			needed_drop = _required_locomotion_pelvis_drop(supports, normalized_up, stance).x
			speed_floor = (
				FOOT_IK_LOCOMOTION_PELVIS_SPEED_PER_MPS
				* PilotFootIKScript.planar_speed(self, normalized_up)
			)
		var pelvis_step := _visual_pelvis_step_m(_visual_pelvis_drop_m, needed_drop, speed_floor)
		if locomotion and (body_step != 0.0 or _visual_pelvis_drop_m < 0.0):
			# An absorbed snap always eases at the stair pace, even a small one,
			# so it can never pile up tick after tick on a steep ramp.
			pelvis_step = maxf(
				pelvis_step,
				maxf(FOOT_IK_STEP_PELVIS_SPEED_MPS, speed_floor)
				/ maxf(1.0, float(Engine.physics_ticks_per_second))
			)
		_visual_pelvis_drop_m = move_toward(_visual_pelvis_drop_m, needed_drop, pelvis_step)
		if absf(_visual_pelvis_drop_m) > 0.0001:
			_apply_visual_pelvis_drop(normalized_up, _visual_pelvis_drop_m)
	else:
		_advance_visual_pelvis_release()
	if is_instance_valid(_animation_player):
		_last_pelvis_animation_name = _animation_player.assigned_animation
		_last_pelvis_animation_time = _animation_player.current_animation_position
	# A boot may lower relative to its clip pose at the descent rate plus
	# whatever the pelvis itself rose this tick (the absorbed snap excluded).
	var max_boot_descent := (
		PilotFootIKScript.LOCOMOTION_FOOT_DESCENT_MPS / maxf(1.0, float(Engine.physics_ticks_per_second))
		+ absf(_visual_pelvis_drop_m - absorbed_drop)
	)
	var corrected_feet := {}
	for side: StringName in FOOT_CHAIN_BONES:
		var support: Variant = supports.get(side, null)
		if not support is Dictionary:
			corrected_feet[side] = _inactive_foot_record(&"support_missing")
			_foot_ik.record_foot_correction(side, 0.0, physics_frame)
			continue
		var side_stance := -1.0
		if locomotion or guard_idle_blend:
			side_stance = clampf(float(stance.get(side, 0.0)), 0.0, 1.0)
		var record := _apply_foot_chain(
			side, support as Dictionary, normalized_up, motion_state, guard_idle_blend,
			side_stance, physics_frame, max_boot_descent
		)
		corrected_feet[side] = record
		_foot_ik.record_foot_correction(
			side,
			float(record.get("applied_correction_m", 0.0)) if bool(record.get("active", false)) else 0.0,
			physics_frame
		)
		var toe_raised := float((support as Dictionary).get("toe_raised_m", 0.0))
		if toe_raised > 0.0:
			record["toe_raised_m"] = toe_raised
	_foot_ik.commit_leg_solution(_skeleton, leg_bones)
	_skeleton.force_update_all_bone_transforms()
	var any_foot_active := false
	for record: Variant in corrected_feet.values():
		if record is Dictionary and bool((record as Dictionary).get("active", false)):
			any_foot_active = true
			break
	_foot_placement_snapshot = {
		"active": any_foot_active,
		"attached": true,
		"attachment_generation": _foot_placement_attachment_generation,
		"physics_frame": physics_frame,
		"motion_state": motion_state,
		"visual_pelvis_drop_m": _visual_pelvis_drop_m,
		"ik_weight": _foot_ik.weight,
		"toe_probe_count": _foot_ik.toe_probe_count,
		"stance_weights": stance,
		"body_step_absorbed_m": body_step,
		"feet": corrected_feet,
	}
	return &"foot_placement_applied"


func clear_foot_placement(expected_attachment_generation: int, reason: StringName) -> Dictionary:
	if release_foot_placement(expected_attachment_generation, reason):
		return _foot_placement_result(true, &"foot_placement_cleared")
	return _foot_placement_result(false, &"stale_foot_placement_attachment")


## Per-tick form of [method clear_foot_placement] for the owning Player.
func release_foot_placement(expected_attachment_generation: int, reason: StringName) -> bool:
	if (
		not _foot_placement_attached
		or expected_attachment_generation != _foot_placement_attachment_generation
	):
		return false
	_restore_visual_pelvis_source()
	_idle_blend_sole_guard_until_frame = -1
	_advance_visual_pelvis_release()
	# Seated, boarding, disembarking, sleeping and airborne all arrive here every
	# tick: fade the last leg solve out over the new clip instead of snapping.
	if is_instance_valid(_skeleton):
		_foot_ik.apply_leg_residual(
			_skeleton, _leg_ik_bone_indices(), Engine.get_physics_frames()
		)
	_foot_placement_snapshot = _empty_foot_placement_snapshot(reason)
	return true


func _advance_visual_pelvis_release() -> void:
	# Signed: an absorbed floor-snap raise (negative) eases back just like a drop.
	if is_zero_approx(_visual_pelvis_drop_m) or not is_instance_valid(_skeleton):
		_visual_pelvis_drop_m = 0.0
		return
	var physics_frame := Engine.get_physics_frames()
	if physics_frame != _last_pelvis_release_physics_frame:
		_visual_pelvis_drop_m = move_toward(
			_visual_pelvis_drop_m, 0.0, _visual_pelvis_step_m(_visual_pelvis_drop_m, 0.0)
		)
		_last_pelvis_release_physics_frame = physics_frame
	if absf(_visual_pelvis_drop_m) > 0.0001:
		_apply_visual_pelvis_drop(_visual_pelvis_up_world, _visual_pelvis_drop_m)


func _restore_visual_pelvis_source() -> void:
	if not _visual_pelvis_offset_applied or not is_instance_valid(_skeleton):
		return
	var pelvis_index := _skeleton.find_bone(&"pelvis")
	if pelvis_index >= 0 and _skeleton.get_bone_pose_position(pelvis_index).is_equal_approx(
		_visual_pelvis_applied_position
	):
		_skeleton.set_bone_pose_position(pelvis_index, _visual_pelvis_source_position)
	_visual_pelvis_offset_applied = false


func _apply_visual_pelvis_drop(movement_up_world: Vector3, drop_m: float) -> void:
	var pelvis_index := _skeleton.find_bone(&"pelvis")
	if pelvis_index < 0:
		return
	_skeleton.force_update_all_bone_transforms()
	var parent_index := _skeleton.get_bone_parent(pelvis_index)
	if parent_index < 0:
		return
	var up_local := _skeleton.global_basis.inverse() * movement_up_world
	var parent_basis := _skeleton.get_bone_global_pose(parent_index).basis
	_visual_pelvis_source_position = _skeleton.get_bone_pose_position(pelvis_index)
	_visual_pelvis_applied_position = (
		_visual_pelvis_source_position - parent_basis.inverse() * up_local * drop_m
	)
	_skeleton.set_bone_pose_position(pelvis_index, _visual_pelvis_applied_position)
	_visual_pelvis_offset_applied = true
	_skeleton.force_update_all_bone_transforms()


func _visual_pelvis_step_m(
		current_drop: float, target_drop: float, speed_floor_mps: float = 0.0
	) -> float:
	# Ramp-sized drops keep their original 6 mm/tick easing; only the part of a
	# stair stance (or an absorbed stair snap) beyond the ramp limit travels
	# faster, and walking/running on stairs may raise that to keep pace.
	var speed := FOOT_PLACEMENT_PELVIS_SPEED_MPS
	if maxf(absf(current_drop), absf(target_drop)) > FOOT_PLACEMENT_MAX_PELVIS_DROP_M + 0.0005:
		speed = maxf(FOOT_IK_STEP_PELVIS_SPEED_MPS, speed_floor_mps)
	return speed / maxf(1.0, Engine.physics_ticks_per_second)


func _leg_ik_bone_indices() -> Array[int]:
	var result: Array[int] = []
	if not is_instance_valid(_skeleton):
		return result
	for side: StringName in FOOT_CHAIN_BONES:
		for bone_name: StringName in FOOT_CHAIN_BONES[side]:
			var bone_index := _skeleton.find_bone(bone_name)
			if bone_index >= 0:
				result.append(bone_index)
	return result


## Clip name, playback position and length for the stance clock.
func _clip_clock() -> Array:
	if not is_instance_valid(_animation_player):
		return [&"", 0.0, 0.0]
	var clip_name := _animation_player.assigned_animation
	var clip := _animation_player.get_animation(clip_name) if _animation_player.has_animation(clip_name) else null
	return [clip_name, _animation_player.current_animation_position, clip.length if clip != null else 0.0]


## Per boot, Vector2(lowest sole corner height above the clip floor, sole
## forward coordinate) in skeleton space, from the current (clip) pose. The
## imported suit faces skeleton +Z, and its clips stand on skeleton Y = 0.
func _clip_stance_samples() -> Dictionary:
	var result := {}
	if not is_instance_valid(_skeleton):
		return result
	_skeleton.force_update_all_bone_transforms()
	for side: StringName in FOOT_CHAIN_BONES:
		var foot_index := _skeleton.find_bone(FOOT_CHAIN_BONES[side][2])
		var toe_index := _skeleton.find_bone("toe_" + String(side))
		if foot_index < 0 or toe_index < 0:
			continue
		var foot_deform := (
			_skeleton.get_bone_global_pose(foot_index)
			* _skeleton.get_bone_global_rest(foot_index).affine_inverse()
		)
		var toe_deform := (
			_skeleton.get_bone_global_pose(toe_index)
			* _skeleton.get_bone_global_rest(toe_index).affine_inverse()
		)
		var center_x := -0.14 if side == &"l" else 0.14
		var lowest := INF
		var forward := 0.0
		for offset_x in [-0.095, 0.095]:
			for z in [-0.085, 0.295]:
				var bind := Vector3(center_x + offset_x, 0.0, z)
				var deformed := foot_deform * bind * 0.62 + toe_deform * bind * 0.38
				lowest = minf(lowest, deformed.y)
				forward += deformed.z * 0.25
		result[side] = Vector2(lowest, forward)
	return result


## World position of the boot's forefoot sole under the current pose, using the
## same rigid 62/38 foot/toe weighting as the sole-contact probes. `lead_m`
## moves the probe ahead of the toe along the suit's facing (swing boots).
func _toe_probe_world(side: StringName, lead_m: float = 0.0) -> Vector3:
	if not is_instance_valid(_skeleton):
		return Vector3.INF
	var foot_index := _skeleton.find_bone(FOOT_CHAIN_BONES[side][2])
	var toe_index := _skeleton.find_bone("toe_" + String(side))
	if foot_index < 0 or toe_index < 0:
		return Vector3.INF
	_skeleton.force_update_all_bone_transforms()
	var foot_deform := (
		_skeleton.get_bone_global_pose(foot_index)
		* _skeleton.get_bone_global_rest(foot_index).affine_inverse()
	)
	var toe_deform := (
		_skeleton.get_bone_global_pose(toe_index)
		* _skeleton.get_bone_global_rest(toe_index).affine_inverse()
	)
	# The rig's `_l` side sits at negative X; keep the suffixes as authored.
	var bind := Vector3(-0.14 if side == &"l" else 0.14, 0.0, FOOT_IK_TOE_PROBE_BIND_Z)
	return _skeleton.global_transform * (
		foot_deform * bind * 0.62 + toe_deform * bind * 0.38 + IMPORTED_VISUAL_FORWARD_AXIS * lead_m
	)


## Pelvis drop for a standing pilot whose two supports differ by more than the
## planted tolerance: the smallest shared hip drop that brings the lower foot's
## support within its two-bone reach. Zero on flat decks and shallow ramps,
## which [method _required_visual_pelvis_drop] owns.
func _required_step_pelvis_drop(feet: Dictionary, movement_up_world: Vector3) -> float:
	if not is_instance_valid(_skeleton):
		return 0.0
	_skeleton.force_update_all_bone_transforms()
	var to_skeleton := _skeleton.global_transform.affine_inverse()
	var up_local := (_skeleton.global_basis.inverse() * movement_up_world).normalized()
	var corrections := {}
	var chains := {}
	for side: StringName in FOOT_CHAIN_BONES:
		var support: Variant = feet.get(side, null)
		if not support is Dictionary:
			return 0.0
		var position: Variant = (support as Dictionary).get("position", Vector3.INF)
		if not position is Vector3 or not (position as Vector3).is_finite():
			return 0.0
		var chain: Array = FOOT_CHAIN_BONES[side]
		var thigh_index := _skeleton.find_bone(chain[0])
		var calf_index := _skeleton.find_bone(chain[1])
		var foot_index := _skeleton.find_bone(chain[2])
		if thigh_index < 0 or calf_index < 0 or foot_index < 0:
			return 0.0
		var hip := _skeleton.get_bone_global_pose(thigh_index).origin
		var knee := _skeleton.get_bone_global_pose(calf_index).origin
		var ankle := _skeleton.get_bone_global_pose(foot_index).origin
		var support_local := to_skeleton * (position as Vector3)
		corrections[side] = (support_local - (ankle - up_local * FOOT_SOLE_CLEARANCE_M)).dot(up_local)
		chains[side] = [hip, knee, ankle]
	var lowest := minf(float(corrections[&"l"]), float(corrections[&"r"]))
	var highest := maxf(float(corrections[&"l"]), float(corrections[&"r"]))
	if (
		highest - lowest <= FOOT_PLACEMENT_PLANTED_CORRECTION_M
		and lowest >= -FOOT_PLACEMENT_PLANTED_CORRECTION_M
	):
		return 0.0
	if lowest < -FOOT_IK_MAX_STEP_DROP_M or highest > FOOT_IK_MAX_STEP_RISE_M:
		return 0.0
	var needed := 0.0
	for side: StringName in FOOT_CHAIN_BONES:
		var joints: Array = chains[side]
		var hip: Vector3 = joints[0]
		var knee: Vector3 = joints[1]
		var ankle: Vector3 = joints[2]
		var delta := ankle + up_local * float(corrections[side]) - hip
		var reach := (
			hip.distance_to(knee) + knee.distance_to(ankle)
			- 0.0005 - FOOT_IK_STEP_KNEE_SLACK_M
		)
		if reach <= 0.0 or delta.length() <= reach:
			continue
		var axial := delta.dot(up_local)
		var perpendicular_squared := maxf(0.0, delta.length_squared() - axial * axial)
		if perpendicular_squared >= reach * reach:
			continue
		needed = maxf(needed, -axial - sqrt(reach * reach - perpendicular_squared))
	return clampf(needed, 0.0, FOOT_IK_MAX_STEP_PELVIS_DROP_M)


## Walk/run pelvis drop: the smallest shared hip drop that lets every stance
## boot's lowest sole corner reach the support it plants on, scaled by each
## boot's stance weight so it follows heel strike and toe-off continuously.
## Returns Vector2(drop, 1.0 when a stance boot stands on stepped support such
## as a lower stair tread, else 0.0). Stepped drops may reach the stair limit;
## otherwise only a sloped support contributes, bounded by the ramp limit, and
## flat decks need none. Reads the clip pose, so call it before the drop.
func _required_locomotion_pelvis_drop(
		feet: Dictionary, movement_up_world: Vector3, stance: Dictionary
	) -> Vector2:
	if not is_instance_valid(_skeleton):
		return Vector2.ZERO
	_skeleton.force_update_all_bone_transforms()
	var to_skeleton := _skeleton.global_transform.affine_inverse()
	var up_local := (_skeleton.global_basis.inverse() * movement_up_world).normalized()
	var step_need := 0.0
	var ramp_need := 0.0
	var stepped := false
	for side: StringName in FOOT_CHAIN_BONES:
		var weight := clampf(float(stance.get(side, 0.0)), 0.0, 1.0)
		if weight <= 0.01:
			continue
		var support: Variant = feet.get(side, null)
		if not support is Dictionary:
			continue
		var position: Variant = (support as Dictionary).get("position", Vector3.INF)
		var normal: Variant = (support as Dictionary).get("normal", Vector3.ZERO)
		if (
			not position is Vector3 or not (position as Vector3).is_finite()
			or not normal is Vector3 or not (normal as Vector3).is_finite()
			or (normal as Vector3).is_zero_approx()
		):
			continue
		var chain: Array = FOOT_CHAIN_BONES[side]
		var thigh_index := _skeleton.find_bone(chain[0])
		var calf_index := _skeleton.find_bone(chain[1])
		var foot_index := _skeleton.find_bone(chain[2])
		var toe_index := _skeleton.find_bone("toe_" + String(side))
		if thigh_index < 0 or calf_index < 0 or foot_index < 0 or toe_index < 0:
			continue
		var support_local := to_skeleton * (position as Vector3)
		var normal_local := (_skeleton.global_basis.inverse() * (normal as Vector3).normalized()).normalized()
		var side_stepped := absf(support_local.dot(normal_local)) > FOOT_PLACEMENT_PLANTED_CORRECTION_M
		var gap := _boot_sole_min_gap_local(side, foot_index, toe_index, support_local, normal_local)
		var plant := (FOOT_IK_PLANT_SOLE_GAP_M - gap) / maxf(0.5, up_local.dot(normal_local))
		var down_limit := FOOT_IK_MAX_STEP_DROP_M if side_stepped else FOOT_PLACEMENT_CONTACT_LIMIT_M
		if plant < -down_limit or plant > FOOT_IK_MAX_STEP_RISE_M:
			continue
		stepped = stepped or side_stepped
		var hip := _skeleton.get_bone_global_pose(thigh_index).origin
		var knee := _skeleton.get_bone_global_pose(calf_index).origin
		var ankle := _skeleton.get_bone_global_pose(foot_index).origin
		var delta := ankle + up_local * plant - hip
		var reach := (
			hip.distance_to(knee) + knee.distance_to(ankle)
			- 0.0005 - FOOT_IK_STEP_KNEE_SLACK_M
		)
		if reach <= 0.0 or delta.length() <= reach:
			continue
		var axial := delta.dot(up_local)
		var perpendicular_squared := maxf(0.0, delta.length_squared() - axial * axial)
		if perpendicular_squared >= reach * reach:
			continue
		var drop := maxf(0.0, -axial - sqrt(reach * reach - perpendicular_squared)) * weight
		if side_stepped:
			step_need = maxf(step_need, drop)
		elif up_local.angle_to(normal_local) > 0.00001:
			ramp_need = maxf(ramp_need, drop)
	if stepped:
		return Vector2(clampf(maxf(step_need, ramp_need), 0.0, FOOT_IK_MAX_STEP_PELVIS_DROP_M), 1.0)
	return Vector2(clampf(ramp_need, 0.0, FOOT_PLACEMENT_MAX_PELVIS_DROP_M), 0.0)


func _required_visual_pelvis_drop(feet: Dictionary, movement_up_world: Vector3) -> float:
	# Find the smallest shared hip drop that puts every planted ankle within its
	# unchanged two-bone reach. Only source poses with a nearby support and a
	# sloped normal participate; a lifted swing foot cannot pull the torso down.
	var sloped_support := false
	for support: Variant in feet.values():
		if support is Dictionary:
			var normal: Variant = (support as Dictionary).get("normal", Vector3.ZERO)
			if (
				normal is Vector3 and (normal as Vector3).is_finite()
				and not (normal as Vector3).is_zero_approx()
				and movement_up_world.angle_to((normal as Vector3).normalized()) > 0.00001
			):
				sloped_support = true
				break
	if not sloped_support:
		return 0.0
	_skeleton.force_update_all_bone_transforms()
	var to_skeleton := _skeleton.global_transform.affine_inverse()
	var up_local := (_skeleton.global_basis.inverse() * movement_up_world).normalized()
	var needed := 0.0
	var available := FOOT_PLACEMENT_MAX_PELVIS_DROP_M
	var planted := 0
	for side: StringName in FOOT_CHAIN_BONES:
		var support: Variant = feet.get(side, {})
		if not support is Dictionary:
			continue
		var position: Variant = (support as Dictionary).get("position", Vector3.INF)
		var normal: Variant = (support as Dictionary).get("normal", Vector3.ZERO)
		if (
			not position is Vector3 or not (position as Vector3).is_finite()
			or not normal is Vector3 or not (normal as Vector3).is_finite()
			or (normal as Vector3).is_zero_approx()
		):
			continue
		var slope := movement_up_world.angle_to((normal as Vector3).normalized())
		var chain: Array = FOOT_CHAIN_BONES[side]
		var thigh_index := _skeleton.find_bone(chain[0])
		var calf_index := _skeleton.find_bone(chain[1])
		var foot_index := _skeleton.find_bone(chain[2])
		if thigh_index < 0 or calf_index < 0 or foot_index < 0:
			continue
		var hip := _skeleton.get_bone_global_pose(thigh_index).origin
		var knee := _skeleton.get_bone_global_pose(calf_index).origin
		var ankle := _skeleton.get_bone_global_pose(foot_index).origin
		var support_local := to_skeleton * (position as Vector3)
		var correction := (support_local - (ankle - up_local * FOOT_SOLE_CLEARANCE_M)).dot(up_local)
		if absf(correction) >= FOOT_PLACEMENT_PLANTED_CORRECTION_M:
			continue
		planted += 1
		available = minf(available, FOOT_PLACEMENT_CONTACT_LIMIT_M - absf(correction))
		if slope < 0.00001:
			continue
		var target := ankle + up_local * correction
		var delta := target - hip
		var reach := hip.distance_to(knee) + knee.distance_to(ankle) - 0.0005
		if delta.length() <= reach:
			continue
		var axial := delta.dot(up_local)
		var perpendicular_squared := maxf(0.0, delta.length_squared() - axial * axial)
		if perpendicular_squared >= reach * reach:
			continue
		var drop := maxf(0.0, -axial - sqrt(reach * reach - perpendicular_squared))
		var confidence := clampf(
			(FOOT_PLACEMENT_PLANTED_CORRECTION_M - absf(correction)) / 0.02, 0.0, 1.0
		)
		var slope_weight := clampf(slope / FOOT_PLACEMENT_SLOPE_FADE_RAD, 0.0, 1.0)
		slope_weight = slope_weight * slope_weight * (3.0 - 2.0 * slope_weight)
		needed = maxf(needed, (drop + 0.001) * confidence * slope_weight)
	if planted != 2:
		return 0.0
	return clampf(needed, 0.0, available)


## `stance_weight` < 0 keeps the standing/landing behaviour. Walk and run pass
## the boot's stance weight in [0, 1]; the moving-to-idle blend passes it too,
## and uses it only on stepped support (a stair), where it keeps the stance
## boot planted instead of popping it back to the clip for the blend.
func _apply_foot_chain(
		side: StringName, support: Dictionary, movement_up_world: Vector3,
		motion_state: StringName, guard_idle_blend: bool,
		stance_weight: float = -1.0, tick_key: int = -1, max_descent_m: float = INF
	) -> Dictionary:
	var support_position: Variant = support.get("position", Vector3.INF)
	var support_normal: Variant = support.get("normal", Vector3.ZERO)
	if (
		not support_position is Vector3
		or not (support_position as Vector3).is_finite()
		or not support_normal is Vector3
		or not (support_normal as Vector3).is_finite()
		or (support_normal as Vector3).is_zero_approx()
	):
		return _inactive_foot_record(&"support_invalid")
	var chain: Array = FOOT_CHAIN_BONES[side]
	var thigh_index := _skeleton.find_bone(chain[0])
	var calf_index := _skeleton.find_bone(chain[1])
	var foot_index := _skeleton.find_bone(chain[2])
	var toe_index := _skeleton.find_bone("toe_" + String(side))
	if thigh_index < 0 or calf_index < 0 or foot_index < 0 or toe_index < 0:
		return _inactive_foot_record(&"bone_missing")
	_skeleton.force_update_all_bone_transforms()
	var to_skeleton := _skeleton.global_transform.affine_inverse()
	var up_local := (_skeleton.global_basis.inverse() * movement_up_world).normalized()
	var support_normal_local := (
		_skeleton.global_basis.inverse() * (support_normal as Vector3).normalized()
	).normalized()
	var support_local := to_skeleton * (support_position as Vector3)
	var thigh_pose := _skeleton.get_bone_global_pose(thigh_index)
	var calf_pose := _skeleton.get_bone_global_pose(calf_index)
	var foot_pose := _skeleton.get_bone_global_pose(foot_index)
	var hip := thigh_pose.origin
	var knee := calf_pose.origin
	var ankle := foot_pose.origin
	var sole := ankle - up_local * FOOT_SOLE_CLEARANCE_M
	var requested_correction := (support_local - sole).dot(up_local)
	var source_sole_min_gap := _boot_sole_min_gap_local(
		side, foot_index, toe_index, support_local, support_normal_local
	)
	var protect_sole := motion_state != &"idle" or guard_idle_blend
	var sole_needs_lift := protect_sole and source_sole_min_gap < -0.001
	# Distance from the capsule's deck (skeleton origin) to this support plane:
	# beyond the planted tolerance the boot is over another stair tread.
	var stepped_support := absf(support_local.dot(support_normal_local)) > FOOT_PLACEMENT_PLANTED_CORRECTION_M
	var locomotion_stance := -1.0
	var correction := 0.0
	if stance_weight >= 0.0 and (
		motion_state in FOOT_IK_LOCOMOTION_STATES or (guard_idle_blend and stepped_support)
	):
		var plan := _locomotion_foot_correction(
			source_sole_min_gap, support_local, up_local, support_normal_local,
			clampf(stance_weight, 0.0, 1.0), stepped_support
		)
		locomotion_stance = plan.y
		correction = _foot_ik.limit_foot_descent(side, plan.x, tick_key, max_descent_m)
		correction = _foot_ik.limit_foot_release(
			side, correction, tick_key,
			PilotFootIKScript.LOCOMOTION_FOOT_RELEASE_MPS / maxf(1.0, float(Engine.physics_ticks_per_second)),
			(FOOT_IK_PLANT_SOLE_GAP_M - source_sole_min_gap) / maxf(0.5, up_local.dot(support_normal_local))
		)
		if absf(correction) <= 0.00001 and locomotion_stance <= 0.01:
			# A clear swing sole is the authored pose.
			return {
				"active": source_sole_min_gap <= 0.01,
				"reason": &"authored_sole_clear",
				"stance_weight": clampf(stance_weight, 0.0, 1.0),
				"requested_correction_m": requested_correction,
				"applied_correction_m": 0.0,
				"source_sole_min_gap_m": source_sole_min_gap,
				"corrected_sole_min_gap_m": source_sole_min_gap,
				"reach_saturation_m": 0.0,
				"sole_error_m": absf(requested_correction),
				"ankle_chain_error_m": 0.0,
				"support_position": support_position,
				"support_normal": (support_normal as Vector3).normalized(),
				"ankle_position": _skeleton.global_transform * ankle,
				"sole_position": _skeleton.global_transform * sole,
			}
	else:
		# A settled standing boot is planted on its own support anywhere within one
		# stair step: up onto a higher tread (the knee folds, lifted further by any
		# stair pelvis drop) or down to a lower one (reach-limited by the chain
		# solve). Not during the moving-to-idle blend, where a still-lifted swing
		# boot would otherwise be pulled to the deck in a single tick.
		var standing := motion_state == &"idle" and not guard_idle_blend
		var down_limit := FOOT_IK_MAX_STEP_DROP_M if standing else FOOT_PLACEMENT_CONTACT_LIMIT_M
		var up_limit := (
			FOOT_IK_MAX_STEP_RISE_M + _visual_pelvis_drop_m
			if standing else FOOT_PLACEMENT_CONTACT_LIMIT_M
		)
		if (
			(requested_correction > up_limit or requested_correction < -down_limit)
			and not sole_needs_lift
		):
			return {
				"active": false,
				"reason": &"foot_not_in_contact_phase",
				"requested_correction_m": requested_correction,
				"source_sole_min_gap_m": source_sole_min_gap,
			}
		correction = clampf(
			requested_correction,
			-maxf(FOOT_PLACEMENT_MAX_CORRECTION_M, down_limit if standing else 0.0),
			maxf(FOOT_PLACEMENT_MAX_CORRECTION_M, up_limit if standing else 0.0)
		)
		# During locomotion, a clear sole is the authored swing pose. The ankle
		# proxy can still sit near the support and would otherwise pull that pose
		# downward until the toe cuts through the floor.
		if motion_state != &"idle" and not sole_needs_lift:
			return {
				"active": source_sole_min_gap <= 0.01,
				"reason": &"authored_sole_clear",
				"requested_correction_m": requested_correction,
				"applied_correction_m": 0.0,
				"source_sole_min_gap_m": source_sole_min_gap,
				"corrected_sole_min_gap_m": source_sole_min_gap,
				"reach_saturation_m": 0.0,
				"sole_error_m": absf(requested_correction),
				"ankle_chain_error_m": 0.0,
				"support_position": support_position,
				"support_normal": (support_normal as Vector3).normalized(),
				"ankle_position": _skeleton.global_transform * ankle,
				"sole_position": _skeleton.global_transform * sole,
			}
		# The true skinned minimum bounds downward placement, including the first
		# frames of a moving-to-idle blend. Correct the ankle through the leg chain;
		# the foot and toe keep their authored relative orientation.
		if protect_sole:
			correction = maxf(correction, -source_sole_min_gap + 0.001)
		if sole_needs_lift:
			correction = minf(correction, FOOT_PLACEMENT_MAX_SOLE_LIFT_M)
	var target_ankle := ankle + up_local * correction
	var upper_length := hip.distance_to(knee)
	var lower_length := knee.distance_to(ankle)
	var target_delta := target_ankle - hip
	var target_distance := target_delta.length()
	if (
		upper_length <= 0.001
		or lower_length <= 0.001
		or target_distance <= 0.001
	):
		return _inactive_foot_record(&"degenerate_leg_chain")
	var minimum_reach := absf(upper_length - lower_length) + 0.0005
	var maximum_reach := upper_length + lower_length - 0.0005
	var solved_distance := clampf(target_distance, minimum_reach, maximum_reach)
	var target_direction := target_delta / target_distance
	var solved_ankle := hip + target_direction * solved_distance
	var along := (
		upper_length * upper_length - lower_length * lower_length
		+ solved_distance * solved_distance
	) / (2.0 * solved_distance)
	var bend_height := sqrt(maxf(0.0, upper_length * upper_length - along * along))
	var bend_direction := knee - (hip + target_direction * (knee - hip).dot(target_direction))
	if bend_direction.length_squared() <= 0.000001:
		bend_direction = IMPORTED_VISUAL_FORWARD_AXIS - (
			target_direction * IMPORTED_VISUAL_FORWARD_AXIS.dot(target_direction)
		)
	if bend_direction.length_squared() <= 0.000001:
		bend_direction = target_direction.cross(Vector3.RIGHT)
	bend_direction = bend_direction.normalized()
	var solved_knee := hip + target_direction * along + bend_direction * bend_height
	var original_foot_basis := foot_pose.basis
	var thigh_from := (knee - hip).normalized()
	var thigh_to := (solved_knee - hip).normalized()
	thigh_pose.basis = Basis(Quaternion(thigh_from, thigh_to)) * thigh_pose.basis
	_set_foot_chain_global_rotation(thigh_index, thigh_pose.basis)
	_skeleton.force_update_all_bone_transforms()
	calf_pose = _skeleton.get_bone_global_pose(calf_index)
	foot_pose = _skeleton.get_bone_global_pose(foot_index)
	var calf_from := (foot_pose.origin - calf_pose.origin).normalized()
	var calf_to := (solved_ankle - calf_pose.origin).normalized()
	calf_pose.basis = Basis(Quaternion(calf_from, calf_to)) * calf_pose.basis
	_set_foot_chain_global_rotation(calf_index, calf_pose.basis)
	_skeleton.force_update_all_bone_transforms()
	foot_pose = _skeleton.get_bone_global_pose(foot_index)
	# Keep the foot joint exactly where the solved calf placed it. Translating the
	# child foot bone to `target_ankle` independently can improve the sole-to-floor
	# number while physically separating the boot from the ankle whenever the
	# requested target lies beyond the two-bone chain's reachable limit.
	var chain_ankle := foot_pose.origin
	# Settled standing on a ramp keeps the existing sole-plane alignment. During
	# a moving-to-idle blend, that rotation can lift a pitched boot far above the
	# deck, so keep the authored pitch until the blend finishes.
	var support_tilt := up_local.angle_to(support_normal_local)
	if support_tilt > 0.00001 and motion_state == &"idle" and not guard_idle_blend:
		# Read the sole from the restored clip pose, not the temporary foot
		# orientation inherited from the calf solve.
		foot_pose.basis = original_foot_basis
		_set_foot_chain_global_rotation(foot_index, foot_pose.basis)
		_skeleton.force_update_all_bone_transforms()
		var sole_up := _boot_sole_up_local(side, foot_index, toe_index)
		var tilt := sole_up.angle_to(support_normal_local)
		var plane_rotation := Quaternion(sole_up, support_normal_local)
		var slope_weight := clampf(support_tilt / FOOT_PLACEMENT_SLOPE_FADE_RAD, 0.0, 1.0)
		slope_weight = slope_weight * slope_weight * (3.0 - 2.0 * slope_weight)
		var bounded_rotation := Quaternion.IDENTITY.slerp(
			plane_rotation,
			slope_weight * minf(1.0, FOOT_PLACEMENT_MAX_SOLE_TILT_RAD / maxf(tilt, 0.00001))
		)
		foot_pose.basis = Basis(bounded_rotation) * original_foot_basis
	else:
		foot_pose.basis = original_foot_basis
	_set_foot_chain_global_rotation(foot_index, foot_pose.basis)
	_skeleton.force_update_all_bone_transforms()
	var corrected_ankle := _skeleton.get_bone_global_pose(foot_index).origin
	var corrected_sole := corrected_ankle - up_local * FOOT_SOLE_CLEARANCE_M
	var sole_error := absf((support_local - corrected_sole).dot(up_local))
	var corrected_sole_min_gap := _boot_sole_min_gap_local(
		side, foot_index, toe_index, support_local, support_normal_local
	)
	var ankle_chain_error := corrected_ankle.distance_to(chain_ankle)
	var reason := &"support_corrected"
	if locomotion_stance >= 0.0:
		# A moving boot's heel or toe may be lifted by the clip, so its error is
		# the lowest sole corner's gap to the support it is planted on.
		reason = &"stance_planted" if locomotion_stance >= 0.5 else &"swing_clearance"
		sole_error = absf(corrected_sole_min_gap - FOOT_IK_PLANT_SOLE_GAP_M)
	return {
		"active": true,
		"reason": reason,
		"stance_weight": locomotion_stance,
		"stepped_support": stepped_support,
		"requested_correction_m": requested_correction,
		"applied_correction_m": correction,
		"sole_error_m": sole_error,
		"source_sole_min_gap_m": source_sole_min_gap,
		"corrected_sole_min_gap_m": corrected_sole_min_gap,
		"reach_saturation_m": target_ankle.distance_to(solved_ankle),
		"ankle_chain_error_m": ankle_chain_error,
		"support_position": support_position,
		"support_normal": (support_normal as Vector3).normalized(),
		"ankle_position": _skeleton.global_transform * corrected_ankle,
		"sole_position": _skeleton.global_transform * corrected_sole,
	}


## Walk/run correction for one boot, along movement up relative to its clip
## pose (pelvis offset included). Returns Vector2(correction, effective stance).
## Stance plants the lowest sole corner on the support within one stair step
## (down to a lower tread only on stepped support, so ramps and flat decks keep
## their contact limit); swing lifts only as far as the support needs, with
## extra clearance over a tread higher than the capsule's deck. Both keep the
## sole at or above its support, so their blend does too.
func _locomotion_foot_correction(
		sole_min_gap: float, support_local: Vector3, up_local: Vector3,
		support_normal_local: Vector3, stance_weight: float, stepped_support: bool
	) -> Vector2:
	var tilt_cos := maxf(0.5, up_local.dot(support_normal_local))
	var plant := (FOOT_IK_PLANT_SOLE_GAP_M - sole_min_gap) / tilt_cos
	# The limits are relative to the clip pose, which the pelvis offset has
	# already moved: a lowered pelvis widens the reach up, a raised one (an
	# absorbed floor snap) widens it down by the same amount.
	var down_limit := (
		(FOOT_IK_MAX_STEP_DROP_M if stepped_support else FOOT_PLACEMENT_CONTACT_LIMIT_M)
		+ maxf(0.0, -_visual_pelvis_drop_m)
	)
	var up_limit := FOOT_IK_MAX_STEP_RISE_M + maxf(0.0, _visual_pelvis_drop_m)
	var effective := stance_weight
	if plant < -down_limit or plant > up_limit:
		effective = 0.0
	var tread_rise := support_local.dot(up_local)
	var clearance := lerpf(
		FOOT_IK_PLANT_SOLE_GAP_M, FOOT_IK_SWING_TREAD_CLEARANCE_M,
		smoothstep(PilotFootIKScript.TOE_STEP_MIN_M, 0.06, tread_rise)
	)
	var swing := maxf(0.0, (clearance - sole_min_gap) / tilt_cos)
	var correction := clampf(lerpf(swing, plant, effective), -down_limit, up_limit)
	return Vector2(correction, effective)


func _boot_sole_min_gap_local(
		side: StringName, foot_index: int, toe_index: int,
		support_local: Vector3, support_normal_local: Vector3
	) -> float:
	var foot_deform := (
		_skeleton.get_bone_global_pose(foot_index)
		* _skeleton.get_bone_global_rest(foot_index).affine_inverse()
	)
	var toe_deform := (
		_skeleton.get_bone_global_pose(toe_index)
		* _skeleton.get_bone_global_rest(toe_index).affine_inverse()
	)
	var center_x := -0.14 if side == &"l" else 0.14
	var minimum := INF
	for offset_x in [-0.095, 0.095]:
		for z in [-0.085, 0.295]:
			var bind := Vector3(center_x + offset_x, 0.0, z)
			var deformed := foot_deform * bind * 0.62 + toe_deform * bind * 0.38
			minimum = minf(minimum, (deformed - support_local).dot(support_normal_local))
	return minimum


func _boot_sole_up_local(side: StringName, foot_index: int, toe_index: int) -> Vector3:
	var x := -0.14 if side == &"l" else 0.14
	var foot_deform := (
		_skeleton.get_bone_global_pose(foot_index)
		* _skeleton.get_bone_global_rest(foot_index).affine_inverse()
	)
	var toe_deform := (
		_skeleton.get_bone_global_pose(toe_index)
		* _skeleton.get_bone_global_rest(toe_index).affine_inverse()
	)
	var left := Vector3(x - 0.095, 0.0, -0.085)
	var right := Vector3(x + 0.095, 0.0, -0.085)
	var front := Vector3(x - 0.095, 0.0, 0.295)
	var across := (foot_deform * right * 0.62 + toe_deform * right * 0.38) - (
		foot_deform * left * 0.62 + toe_deform * left * 0.38
	)
	var forward := (foot_deform * front * 0.62 + toe_deform * front * 0.38) - (
		foot_deform * left * 0.62 + toe_deform * left * 0.38
	)
	return forward.cross(across).normalized()


func _set_foot_chain_global_rotation(bone_index: int, global_basis: Basis) -> void:
	# IK changes orientation only. Decomposing a whole global pose also rewrites
	# local position/scale, feeding roundoff back into unkeyed animated scales
	# until repeated foot-orientation restoration collapses an axis.
	var parent_index := _skeleton.get_bone_parent(bone_index)
	var local_basis := global_basis
	if parent_index >= 0:
		local_basis = _skeleton.get_bone_global_pose(parent_index).basis.inverse() * global_basis
	_skeleton.set_bone_pose_rotation(bone_index, local_basis.get_rotation_quaternion())


func _inactive_foot_record(reason: StringName) -> Dictionary:
	return {"active": false, "reason": reason}


func _empty_foot_placement_snapshot(
		reason: StringName,
		physics_frame: int = -1,
		motion_state: StringName = &""
	) -> Dictionary:
	return {
		"active": false,
		"attached": _foot_placement_attached,
		"attachment_generation": _foot_placement_attachment_generation,
		"physics_frame": physics_frame,
		"motion_state": motion_state,
		"reason": reason,
		"visual_pelvis_drop_m": _visual_pelvis_drop_m,
		"ik_weight": _foot_ik.weight if _foot_ik != null else 0.0,
		"toe_probe_count": 0,
		"feet": {},
	}


func _foot_placement_result(accepted: bool, reason: StringName) -> Dictionary:
	return {
		"accepted": accepted,
		"reason": reason,
		"foot_placement": get_foot_placement_snapshot(),
	}


func get_visual_root() -> Node3D:
	return _visual_root if is_instance_valid(_visual_root) else null


## World-space semantic face direction of the raw imported suit. This is +Z in
## PilotArt local space; its Player-owned BodyPivot mount supplies the PI offset.
func get_visual_forward_direction() -> Vector3:
	if not is_instance_valid(_visual_root):
		return Vector3.ZERO
	return (_visual_root.global_basis * IMPORTED_VISUAL_FORWARD_AXIS).normalized()
