class_name PlayerController
extends CharacterBody3D

## Responsive third-person controller for exploring the shipyard on foot.
##
## The scene keeps locomotion, camera orbit, and proximity sensing together so
## callers only need to toggle control when the player boards a ship.

signal interact_requested
signal boarding_completed
signal disembarking_completed
## Emitted only when the player's persistent on-foot preference actually changes.
signal camera_view_mode_changed(mode: CameraViewMode)

enum EmbodimentState {
	ON_FOOT,
	BOARDING,
	SEATED,
	DISEMBARKING,
}

## Which way round the on-foot camera is pointed. This is the player's own
## choice, not a situational override: nothing in the world changes it, and it
## survives every transition for the life of this controller.
enum CameraViewMode {
	THIRD_PERSON,
	FIRST_PERSON,
}

const GamepadLookInput := preload("res://scripts/player/gamepad_look_input.gd")

## Authored vertical FOV of the on-foot rig, and the value it falls back to
## before the settings owner pushes the player's `camera_fov`.
const DEFAULT_AUTHORED_CAMERA_FOV := 72.0
const BOARDING_ENTRY_FRACTION := 0.42
const BOARDING_STEP_HEIGHT := 0.16
const DISEMBARK_STEP_HEIGHT := 0.12
## `settle_exit_onto_support()` probes from just above an exit pose to this far
## below it; a gap within the tolerance is left to the ordinary floor snap.
const EXIT_SUPPORT_PROBE_RISE := 0.3
const EXIT_SUPPORT_MAX_DROP := 2.5
const EXIT_SUPPORT_TOLERANCE := 0.05

## Locomotion step-up assist.
##
## `CharacterBody3D` has no step solver: `move_and_slide()` treats any lip the
## capsule cannot roll over as a wall. Measured on this exact capsule the limit
## was 0.14 m — it mounted 0.14 m and failed at 0.15 m, walking or sprinting — so
## every authored lip at or above 0.15 m was a wall rather than a step and whole
## branches of the station became unreachable.
##
## `STEP_UP_MAX_HEIGHT` is chosen from the rig and the architecture, not rounded
## to taste:
##  - it equals the station's own authored stair riser (`AftJunctionStack`
##    raises 4.2 m over 14 risers = 0.300 m), so an authored stair can never be
##    a wall again;
##  - it is 58% of this avatar's measured knee-joint height (0.516 m above the
##    ground-contact plane on a 1.945 m standing suit), i.e. an unassisted step
##    rather than a climb;
##  - it is below the 0.38 m capsule radius, so the body is only ever placed
##    where the capsule's lower sphere could have rolled unaided;
##  - it is deliberately below the station's 0.40 m raised-pod slab, so a room a
##    whole slab above its approach still has to author a real threshold instead
##    of relying on the assist to paper over it.
const STEP_UP_MAX_HEIGHT := 0.30
## Minimum vertical headroom that must exist before a step is even attempted.
const STEP_UP_MIN_CLEARANCE := 0.02
## Minimum tangent progress a step must buy. Prevents lifting the body without
## actually getting it anywhere.
const STEP_UP_MIN_ADVANCE := 0.01

## Cabin containment tuning. The inset keeps the clamped body a hand's width
## inside the envelope so the very next tick does not immediately re-violate it,
## and the recall distance is the point past which a nudge is not credible any
## more and the occupant is returned bodily to the standing pose.
const CABIN_CONTAINMENT_INSET := 0.12
const CABIN_HARD_RECALL_DISTANCE := 1.5

## First-person eye placement.
##
## The eye is measured off the live rig every time the presentation authority
## changes, never written down as a height. This body is a feet-frame marker
## relationship -- the root is on the soles and everything above it is authored
## relative to that -- so any absolute eye constant here would silently stale the
## moment the suit's proportions moved, which is precisely how the Zenith pilot
## once ended up riding 0.47 m above his own seat.
##
## Two rig quantities define it, and only two:
##  - the `head` joint, taken from the skeleton's REST pose rather than its live
##    animated pose, so walking, running and idling cannot bob the camera. Head
##    bob is a comfort decision and comfort settings are owned elsewhere; this
##    view deliberately does not introduce one;
##  - the crown, which is the top of the suit's bind bounds.
##
## The eye rides half-way between them, i.e. at the centre of the skull. On the
## shipped suit that resolves to 1.560 + 0.5 * (1.945 - 1.560) = 1.7525 m, which
## lands 7.5 mm from the independently authored blockout visor at 1.745 m -- two
## art authorities that were never derived from each other agreeing on where this
## pilot's eyes are.
##
## The offset is deliberately kept on the body's own vertical axis with no
## forward component. The suit is culled for this camera anyway, so there is
## nothing to see through; keeping the eye at the skull centre instead of the
## visor also keeps the near plane the furthest possible distance inside the
## 0.38 m capsule, so leaning on a wall cannot push the view through it.
const EYE_SKULL_RISE_FRACTION := 0.5
## Where the eye sits if the rig cannot be measured at all. Not a tuning value:
## it is the authored `CameraRig` height, i.e. the one place the scene already
## says "about head height", so a failed measurement degrades to the existing
## third-person pivot rather than to a guess.
const EYE_MEASUREMENT_FLOOR := 0.2

## First person owns the whole pitch range a neck has. The third-person limits
## are boom-clearance limits -- they exist so a 5.2 m arm does not plough the
## deck or the sky -- and there is no boom here to clear.
const FIRST_PERSON_MINIMUM_PITCH_DEGREES := -85.0
const FIRST_PERSON_MAXIMUM_PITCH_DEGREES := 85.0

## Distance from the eye at which the avatar stops being drawn for this camera.
## Derived from the suit's own bind depth rather than chosen: at half the body's
## front-to-back thickness the camera is inside the head, which is the first
## frame at which not drawing the body is invisible rather than a pop.
const SELF_CULL_DEPTH_FRACTION := 0.5
const SELF_CULL_MINIMUM_DISTANCE := 0.12

const MOTION_RESET := &"RESET"
const MOTION_IDLE := &"idle"
const MOTION_WALK := &"walk"
const MOTION_RUN := &"run"
const MOTION_JUMP := &"jump"
const MOTION_AIRBORNE := &"airborne"
const MOTION_LANDING_RECOVERY := &"landing_recovery"
const MOTION_BOARDING := &"boarding"
const MOTION_SEATED_CONTROL := &"seated_control"
const MOTION_DISEMBARK_RECOVERY := &"disembark_recovery"
const MOTION_BLEND_TIME := 0.12
const LANDING_RECOVERY_LENGTH := 0.34
const LANDING_RECOVERY_BLEND_TIME := 0.065
const LANDING_MIN_FLIGHT_SECONDS := 0.12
const LANDING_MIN_DESCENT_SPEED := 1.2
const TRANSITION_MOTION_BLEND_TIME := 0.16
const PILOT_INTEGRITY_PROBE_INTERVAL := 0.2
## A sole sits 0.15 m below the imported ankle joint. Start above the ankle and
## finish below the lowest swung, skinned toe seen during the grounded motion
## blend. The presentation only acts on a sole below the sampled plane, so a
## clear swing over a valid deck keeps its authored pose.
const FOOT_SUPPORT_RAY_RISE_M := 0.18
const FOOT_SUPPORT_RAY_DROP_M := 0.37
const BOARDING_CLIP_LENGTH := 1.1
const DISEMBARK_CLIP_LENGTH := 0.9
const PILOT_MOTION_VERSION := &"blender_skinned_motion_v2"
## The imported Blender suit's semantic face (visor, chest plate and status
## lights) is +Z after glTF import. Player traversal and every native seat frame
## use -Z as forward, so the visible imported presentation needs one mount-only
## half turn. This never changes input, CharacterBody velocity, or clip playback.
const IMPORTED_PILOT_FACING_YAW_OFFSET := PI
## Frozen scene-authored fallback library. The imported GLB has one extra
## landing clip; never mutate this legacy roster to accommodate it.
const PILOT_MOTION_CLIPS: Array[StringName] = [
	MOTION_RESET,
	MOTION_IDLE,
	MOTION_WALK,
	MOTION_RUN,
	MOTION_JUMP,
	MOTION_AIRBORNE,
	MOTION_BOARDING,
	MOTION_SEATED_CONTROL,
	MOTION_DISEMBARK_RECOVERY,
]
const LEGACY_MOTION_TRACK_PATHS: Array[NodePath] = [
	NodePath("VisualRoot:position:y"),
	NodePath("VisualRoot/BodyPivot:rotation:x"),
	NodePath("VisualRoot/BodyPivot:rotation:z"),
	NodePath("VisualRoot/BodyPivot/LeftArm:rotation"),
	NodePath("VisualRoot/BodyPivot/RightArm:rotation"),
	NodePath("VisualRoot/BodyPivot/LeftLeg:rotation"),
	NodePath("VisualRoot/BodyPivot/RightLeg:rotation"),
]
const LEGACY_MOTION_LIBRARY_SHA256 := "4af3e12abb02e2dca75ac441c782c2530d7090fe816d2f9d61e30596568e8642"

@export_category("Movement")
@export_range(0.1, 20.0, 0.1) var walk_speed: float = 5.8
@export_range(0.1, 30.0, 0.1) var sprint_speed: float = 9.2
@export_range(1.0, 80.0, 0.5) var ground_acceleration: float = 34.0
@export_range(1.0, 80.0, 0.5) var ground_deceleration: float = 42.0
@export_range(1.0, 40.0, 0.5) var air_acceleration: float = 9.0
@export_range(0.1, 20.0, 0.1) var jump_velocity: float = 7.4
@export_range(0.1, 4.0, 0.05) var gravity_multiplier: float = 1.0
@export_range(1.0, 100.0, 1.0) var terminal_velocity: float = 42.0
@export_range(1.0, 30.0, 0.5) var facing_speed: float = 14.0

@export_category("Camera")
@export_range(0.0005, 0.02, 0.0001) var mouse_sensitivity: float = 0.0025
@export var invert_mouse_y: bool = false
@export_range(1.0, 12.0, 0.1) var minimum_camera_distance: float = 2.4
@export_range(2.0, 18.0, 0.1) var maximum_camera_distance: float = 8.0
## Ceiling applied to the chase boom while the body is confined to a craft's
## cabin. The station is an exterior the 5.2 m default boom was authored for; a
## pressurised cabin is not. The forward flight deck is 3.25 m long and the
## through-lane 2.8 m wide, so the authored boom cannot fit behind the pilot at
## all and every frame of the walk resolves by retraction or by clipping. The
## SpringArm sweep handles the surfaces that carry collision; this keeps the boom
## short enough that the retraction is small and continuous rather than a snap
## from 5.2 m to nothing at every bulkhead, and keeps the camera out of the
## interior dressing that is drawn but not collided.
@export_range(1.0, 8.0, 0.1) var interior_camera_distance: float = 2.3
@export_range(0.1, 3.0, 0.05) var camera_zoom_step: float = 0.65
@export_range(1.0, 30.0, 0.5) var camera_zoom_speed: float = 12.0
@export_range(-85.0, 0.0, 1.0) var minimum_pitch_degrees: float = -52.0
@export_range(0.0, 85.0, 1.0) var maximum_pitch_degrees: float = 64.0

@onready var _visual_root: Node3D = %VisualRoot
@onready var _body_pivot: Node3D = %BodyPivot
@onready var _left_arm: Node3D = %LeftArm
@onready var _right_arm: Node3D = %RightArm
@onready var _left_leg: Node3D = %LeftLeg
@onready var _right_leg: Node3D = %RightLeg
@onready var _legacy_motion_animation_player: AnimationPlayer = %MotionAnimationPlayer
@onready var _pilot_presentation: PilotSkinnedPresentation = %PilotSkinnedPresentation
@onready var _player_collision: CollisionShape3D = $PlayerCollision
@onready var _camera_rig: Node3D = %CameraRig
@onready var _camera_yaw: Node3D = %CameraYaw
@onready var _camera_pitch: Node3D = %CameraPitch
@onready var _spring_arm: SpringArm3D = %SpringArm3D
@onready var _camera: Camera3D = %PlayerCamera
@onready var _interaction_origin: Marker3D = %InteractionOrigin
@onready var _interaction_area: Area3D = %InteractionArea

var _gamepad_look := GamepadLookInput.new()
var _control_enabled: bool = true
# The shared profile owns sprint semantics; this controller owns only its local
# latch. Remote run intent never passes through this transform.
var _sprint_input_transform := InputActionTransform.new(
	&"sprint_boost", InputBindingProfile.default_action_options(),
)
var _sprint_input_bindings: Array[Dictionary] = []
var _camera_active: bool = true
## Authored vertical FOV last requested through [method set_camera_fov], before
## the ultrawide policy, so a display resize can re-derive the effective angle.
var _authored_camera_fov := DEFAULT_AUTHORED_CAMERA_FOV
var _limit_ultrawide_fov := UltrawideFovPolicy.DEFAULT_LIMIT_ULTRAWIDE_FOV
var _camera_fov_assigned := false
## The distance the boom eases toward. This is the *requested* distance already
## reduced by whatever ceiling the current space imposes; the request itself is
## kept separately so a player who zoomed out before stepping into a cabin gets
## their own framing back when they step out of it.
var _target_camera_distance: float = 5.2
var _requested_camera_distance: float = 5.2
var _camera_distance_ceiling: float = 8.0
## The player's chosen view. Held here beside `_requested_camera_distance` on
## purpose: both are preferences the player expressed, both are overridden by
## the situation rather than erased by it, and both come back unchanged when the
## situation ends.
var _view_mode: CameraViewMode = CameraViewMode.THIRD_PERSON
## Authored third-person orbit pivot, read from the scene at `_ready()` so the
## camera rig can be moved to the eye and put back without a duplicated number.
var _third_person_pivot := Vector3(0.0, 1.42, 0.0)
## Player-local eye, measured off the live rig. See `EYE_SKULL_RISE_FRACTION`.
var _eye_pivot := Vector3(0.0, 1.42, 0.0)
var _eye_pivot_measured := false
var _camera_authored_cull_mask := 0xFFFFF
var _avatar_self_culled := false
var _self_cull_distance := 0.28
var _pitch: float = deg_to_rad(-10.0)
## Travel-facing yaw in Player-local space, before the active presentation's
## visual-axis correction is applied.
var _target_body_yaw: float = 0.0
var _motion_state: StringName = &""

var _embodiment_state := EmbodimentState.ON_FOOT
# A press inherited when UI hands control back is not a gameplay interaction.
# Keep its physics edge fenced until it expires or a release/new press arrives.
var _interact_handoff_blocked := false
var _interact_handoff_released := false
## Ordinary fixed furniture keeps this controller's own camera and interaction
## input while locomotion remains suspended. Pilot and vehicle seats never set
## this flag and retain their existing external-camera/control ownership.
var _station_seated_context := false
var _sleeping_context := false
var _station_disembark_pending := false
var _seat_anchor: Node3D
var _transition_start := Transform3D.IDENTITY
var _transition_entry := Transform3D.IDENTITY
var _transition_target := Transform3D.IDENTITY
## Optional live frame the current seat transition is expressed in. World-space
## endpoints are correct only while the craft holds still; a transition begun or
## ended under way must be replayed against the craft that owns it, or the body
## interpolates towards a place the craft has already left.
var _transition_frame: Node3D
var _transition_start_local := Transform3D.IDENTITY
var _transition_entry_local := Transform3D.IDENTITY
var _transition_target_local := Transform3D.IDENTITY
var _transition_waypoints: Array[Transform3D] = []
var _transition_waypoints_local: Array[Transform3D] = []
var _transition_elapsed := 0.0
var _transition_duration := 0.0
## A transition can reach its physical endpoint in the same turn its owning
## scene is detached. Keep that completion until this retained Player is live
## again so a waiting coordinator never resumes against a detached hierarchy.
var _boarding_completion_pending := false
var _disembarking_completion_pending := false
var _boarding_completion_parent: WeakRef
var _disembarking_completion_parent: WeakRef
## Live cabin containment. While set, this body may not leave `_cabin_bounds`
## expressed in `_cabin_frame` local space, which is what makes leaving the
## pilot seat in open space a recoverable act rather than a soft-lock.
var _cabin_frame: Node3D
var _cabin_bounds := AABB()
var _cabin_recall_local := Transform3D.IDENTITY
var _cabin_clamp_count := 0
var _cabin_recall_count := 0
var _standing_collision_layer := 0
var _standing_collision_mask := 0
var _standing_interaction_mask := 0
var _standing_physics_priority := 0
## World-space recovery also invalidates CharacterBody3D's previous platform
## contact, which survives assigning a new transform and zero velocity.
var _discard_recovery_platform_motion := false
var _pilot_materials: Dictionary = {}
var _pilot_fallback_presentation_builder := PilotFallbackPresentationBuilder.new()
var _motion_animation_player: AnimationPlayer
var _using_imported_pilot_presentation := false
var _motion_playback_rate := 1.0
var _was_airborne := false
var _airborne_elapsed := 0.0
var _last_airborne_descent_speed := 0.0
var _landing_recovery_remaining := 0.0
var _legacy_motion_library_backup: AnimationLibrary
var _legacy_motion_pristine_library: AnimationLibrary
var _legacy_motion_library_id := 0
var _legacy_motion_animation_ids: Dictionary = {}
var _legacy_motion_animation_contract: Dictionary = {}
var _legacy_motion_node_contract: Dictionary = {}
var _legacy_motion_player_contract: Dictionary = {}
var _imported_presentation_rejected := false
var _ensuring_motion_authority := false
# Motion-authority fence fast path. `_authority_fence_clean` means the complete
# authority contract was verified and no watched resource, hierarchy or
# visibility signal has fired since; every state that changes without a signal
# is still compared on each call by `_authority_fence_holds()`.
var _authority_fence_clean := false
var _authority_watch_stale := true
var _authority_watch_library_id := 0
var _authority_watch_connections: Array = []
var _fence_imported_player: AnimationPlayer
var _fence_imported_root: Node3D
var _fence_imported_parts: Array[MeshInstance3D] = []
var _fence_legacy_root_node := NodePath()
var _fence_legacy_root_motion_track := NodePath()
var _fence_legacy_root_motion_local := false
var _fence_legacy_deterministic := false
var _fence_legacy_callback_method := -1
var _fence_legacy_callback_discrete := -1
var _fence_legacy_process_mode := -1
var _fence_legacy_script_id := -1
var _motion_authority_contaminated := false
var _pilot_integrity_probe_elapsed := 0.0
## Horizontal reach of the step-up probe: far enough to place the capsule axis
## over the surface it is stepping onto. Derived from the live capsule so a
## future collision-shape change cannot silently stale it.
var _step_probe_reach := 0.40
## Read-only proof of the last completed actor tick. An event exists only when
## the real step solver returned true; a later non-step or seated tick expires it.
var _step_up_event: Dictionary = {}
var _completed_motion_frame := -1
var _completed_motion_start := Vector3.ZERO
var _completed_motion_end := Vector3.ZERO
var _imported_skeleton_pose_contract: Array[Dictionary] = []

## Server-owned remote body seam.
##
## A body the authority simulates for a remote peer is this same controller —
## the same capsule, floor snap, step-up assist, cabin containment and seat
## transitions the local player has — with one difference: its input comes
## from an accepted `NetworkMovementIntent` rather than from `Input`. While
## remote drive is on, `_control_enabled` stays false (so nothing here reads
## the host's keyboard or moves the host's mouse), the camera is never made
## current and unhandled input is ignored. The intent is *held*: an owner
## streams at a fixed cadence below the physics rate, so the last accepted
## axes keep driving the body until the next intent replaces them or the
## simulation freezes it on a delivery gap.
var _remote_drive_enabled := false
var _remote_move_axis := Vector2.ZERO
var _remote_run := false
var _remote_jump_pending := false
## A rejected explicit snap can leave Godot's floor flag set. Only the next
## actual collision movement can replace that cached result safely.
var _remote_floor_support_rejected := false

## The shared Rime pad owner constrains only unsupported lateral steps. The
## normal solver continues to own floor contact, jumping and vertical gravity.
var _rime_pad_guard_token: StringName = &""
var _rime_pad_guard_owner: Callable
var _rime_pad_guard_step: Callable
var _rime_pad_blocked_steps := 0


func set_rime_pad_step_guard(token: StringName, owner: Callable, step: Callable) -> void:
	if token.is_empty() or not owner.is_valid() or not step.is_valid():
		return
	_rime_pad_guard_token = token
	_rime_pad_guard_owner = owner
	_rime_pad_guard_step = step
	_rime_pad_blocked_steps = 0


func clear_rime_pad_step_guard(token: StringName) -> void:
	if token != _rime_pad_guard_token:
		return
	_rime_pad_guard_token = &""
	_rime_pad_guard_owner = Callable()
	_rime_pad_guard_step = Callable()


func _constrain_rime_pad_step(previous_position: Vector3, token: StringName) -> void:
	if token.is_empty() or token != _rime_pad_guard_token:
		return
	if not _rime_pad_guard_owner.is_valid() or not _rime_pad_guard_step.is_valid() or _rime_pad_guard_owner.call() != true:
		clear_rime_pad_step_guard(token)
		return
	var result: Dictionary = _rime_pad_guard_step.call(previous_position, global_position)
	# An admitted step needs no correction. Only a blocked step can write the
	# body, so resolve the expensive current-owner fence again at that boundary.
	if not result.get("blocked", false):
		return
	if token != _rime_pad_guard_token or _rime_pad_guard_owner.call() != true:
		return
	global_position = result.position
	for normal: Vector3 in result.outward_normals:
		velocity -= normal * maxf(0.0, velocity.dot(normal))
	_rime_pad_blocked_steps += 1


func _ready() -> void:
	# Captured before anything can touch it. Selecting a presentation authority
	# can already restate the avatar's render layers, and the mask it restates
	# them against has to be the one the scene authored.
	_camera_authored_cull_mask = _camera.cull_mask
	_third_person_pivot = _camera_rig.position
	_initialize_legacy_motion_authority()
	_activate_skinned_pilot_presentation()
	_step_probe_reach = _resolve_step_probe_reach()
	_standing_collision_layer = collision_layer
	_standing_collision_mask = collision_mask
	_standing_interaction_mask = _interaction_area.collision_mask
	_standing_physics_priority = process_physics_priority
	_set_motion_state(MOTION_IDLE, 0.0, 1.0, true, true)
	_camera_distance_ceiling = maximum_camera_distance
	_requested_camera_distance = clampf(
		_spring_arm.spring_length,
		minimum_camera_distance,
		maximum_camera_distance
	)
	_measure_eye_pivot()
	_apply_camera_distance_ceiling()
	_camera_rig.position = _get_camera_pivot()
	var pitch_limits := _get_pitch_limits()
	_pitch = clampf(_camera_pitch.rotation.x, pitch_limits.x, pitch_limits.y)
	_camera_pitch.rotation.x = _pitch
	_camera.current = _camera_active
	# `_ready()` deliberately does not capture the cursor.
	#
	# It used to, off the authored defaults of `_control_enabled` and
	# `_camera_active`, which made the very first thing a launched build did be
	# confining the mouse to a window that was still several seconds away from
	# drawing anything, let alone accepting input. Capture belongs to the moment
	# the player can actually steer, and there are already three places that own
	# it: `set_control_enabled()`, `set_camera_active()` - both of which
	# `GameFlow.start_shift()` calls when the shift begins - and the HUD's own
	# "BEGIN SHIFT" handler. Nothing on the boot path calls any of them.


func _enter_tree() -> void:
	_gamepad_look.attach(get_viewport())
	_sprint_input_transform.attach(_sprint_input_transform.get_generation())
	_prime_local_sprint_input()
	_bind_viewport_field_of_view_policy()
	# A deferred completion queued while this retained Player was detached must
	# not be lost, but it is only current once the whole hierarchy is live again.
	call_deferred("_flush_pending_transition_completions")


func _exit_tree() -> void:
	_gamepad_look.detach()
	# Leaving the tree relinquishes local intent, even for a retained Player.
	_reset_local_sprint_input()
	_sprint_input_transform.detach(_sprint_input_transform.get_generation())
	# Peer release can remove this body before GameFlow's context sweep. The
	# body lifetime owns this cleanup, including the tree_exiting observation.
	clear_rime_pad_step_guard(_rime_pad_guard_token)
	_unbind_viewport_field_of_view_policy()


func _notification(what: int) -> void:
	if _gamepad_look != null:
		_gamepad_look.handle_notification(what)


func _physics_process(delta: float) -> void:
	_step_up_event.clear()
	var tick_start := global_position
	_update_gamepad_look(delta)
	_ensure_motion_authority(_advance_pilot_integrity_probe(delta))
	if _embodiment_state != EmbodimentState.ON_FOOT:
		if (
			_station_seated_context
			and _control_enabled
			and _embodiment_state == EmbodimentState.SEATED
			and _gameplay_interact_just_pressed()
		):
			interact_requested.emit()
		_update_embodiment(delta)
		_advance_motion_animation(delta)
		_update_grounded_foot_placement()
		_finish_motion_observation(tick_start)
		return

	var desired_direction := Vector3.ZERO
	var is_sprinting := false

	if _control_enabled or _remote_drive_enabled:
		var input_vector := _sample_move_vector()
		desired_direction = _camera_relative_direction(input_vector)
		is_sprinting = _sample_sprint_held(delta) and not desired_direction.is_zero_approx()
		_update_horizontal_velocity(desired_direction, is_sprinting, delta)

		if _sample_jump_edge() and is_on_floor():
			var movement_up := _get_movement_up_direction()
			var existing_up_speed := velocity.dot(movement_up)
			if existing_up_speed < 0.0:
				velocity -= movement_up * existing_up_speed
			velocity += movement_up * jump_velocity
		if _control_enabled and _gameplay_interact_just_pressed():
			interact_requested.emit()
	else:
		_decelerate_horizontal_velocity(delta)

	_apply_gravity(delta)
	_move_in_interior_collision_frame(delta)
	_resolve_cabin_containment()
	_finish_motion_observation(tick_start)
	_update_facing(desired_direction, delta)
	_update_authored_locomotion(is_sprinting, delta, true)
	_update_grounded_foot_placement()


func _finish_motion_observation(tick_start: Vector3) -> void:
	if not _step_up_event.is_empty():
		_step_up_event["tick_start"] = tick_start
		_step_up_event["tick_end"] = global_position
	_completed_motion_frame = Engine.get_physics_frames()
	_completed_motion_start = tick_start
	_completed_motion_end = global_position


## The three input samplers. Exactly one source is live at a time: the host's
## own `Input` while control is enabled, the held remote intent while remote
## drive is on. Neither reads the other's source.
func _sample_move_vector() -> Vector2:
	if _remote_drive_enabled:
		return _remote_move_axis
	return Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")


func _sample_sprint_held(delta: float = 0.0) -> bool:
	if _remote_drive_enabled:
		return _remote_run
	if not _control_enabled or not is_inside_tree():
		return false
	var sample := _sample_local_sprint_input(delta)
	return bool(sample.accepted) and bool(sample.pressed)


## Preflight is side-effect free so GameFlow can validate every consumer before
## changing InputMap or committing any ship bank.
func can_apply_sprint_input_profile(profile: InputBindingProfile) -> bool:
	return profile != null and not InputBindingProfile.normalize_action_options(
		profile.get_action_options(&"sprint_boost"),
	).is_empty()


func apply_sprint_input_profile(profile: InputBindingProfile) -> bool:
	if not can_apply_sprint_input_profile(profile):
		return false
	var options := profile.get_action_options(&"sprint_boost")
	var bindings := profile.get_bindings(&"sprint_boost")
	if options == _sprint_input_transform.get_action_options() and bindings == _sprint_input_bindings:
		return true
	_sprint_input_bindings = bindings
	_sprint_input_transform = InputActionTransform.new(&"sprint_boost", options)
	if is_inside_tree():
		_sprint_input_transform.attach(_sprint_input_transform.get_generation())
		_prime_local_sprint_input()
	return true


func _sample_local_sprint_input(delta: float, prime: bool = false) -> Dictionary:
	# InputMap already resolved the action deadzone. Lift its logical strength
	# back into the existing transform's domain, as LocalShipInputSource does,
	# so the saved deadzone is not applied a second time.
	var strength := Input.get_action_strength(&"sprint_boost")
	if strength > 0.0:
		var deadzone := float(_sprint_input_transform.get_action_options().deadzone)
		strength = deadzone + strength * (1.0 - deadzone)
	return _sprint_input_transform.process_sample(
		strength, Input.is_action_pressed(&"sprint_boost"), delta,
		_sprint_input_transform.get_generation(), false, prime,
	)


func _prime_local_sprint_input() -> void:
	if not _remote_drive_enabled and _sprint_input_transform.is_attached():
		_sample_local_sprint_input(0.0, true)


func _reset_local_sprint_input() -> void:
	_sprint_input_transform.reset(_sprint_input_transform.get_generation())
	_prime_local_sprint_input()


func _sample_jump_edge() -> bool:
	if _remote_drive_enabled:
		var pending := _remote_jump_pending
		_remote_jump_pending = false
		return pending
	return Input.is_action_just_pressed(&"jump")


## Turns this controller into a server-owned remote body, or back. Enabling it
## relinquishes the camera and the host's input for good: a remote body never
## becomes current and never captures the mouse, whatever else is called on it.
func set_remote_drive_enabled(enabled: bool) -> void:
	if enabled != _remote_drive_enabled:
		_reset_local_sprint_input()
	_remote_drive_enabled = enabled
	if enabled:
		_gamepad_look.clear()
		_control_enabled = false
		set_camera_active(false)
		set_process_unhandled_input(false)
		# Only deck-tangent motion is dropped, exactly as `set_control_enabled()`
		# does; the vertical component stays correct aboard a pitched interior.
		var movement_up := _get_movement_up_direction()
		velocity = movement_up * velocity.dot(movement_up)
	else:
		clear_remote_intent()
		set_process_unhandled_input(true)


func is_remote_driven() -> bool:
	return _remote_drive_enabled


## Holds one accepted intent until the next one. `look_yaw` is the yaw the axes
## are relative to, applied to the same camera-yaw pivot the local player's
## mouse turns, so a remote "forward" means the same thing a local one does.
## `jump` is an edge: consumed once by the next on-foot physics tick.
func apply_remote_intent(move_axis: Vector2, look_yaw: float, run: bool, jump: bool) -> void:
	if not _remote_drive_enabled:
		return
	_remote_move_axis = move_axis.limit_length(1.0) if move_axis.is_finite() else Vector2.ZERO
	if is_finite(look_yaw):
		_camera_yaw.rotation.y = wrapf(look_yaw, -PI, PI)
	_remote_run = run
	if jump:
		_remote_jump_pending = true


## The gap-freeze half of the remote seam: the body decelerates to a stop and
## stays put until an ordered intent arrives again.
func clear_remote_intent() -> void:
	_remote_move_axis = Vector2.ZERO
	_remote_run = false
	_remote_jump_pending = false


## Yaw of the look pivot the movement axes are relative to. The client-side
## intent source stamps this into every packet so the server body's "forward"
## is the direction the owning player is actually facing.
func get_look_yaw() -> float:
	return _camera_yaw.rotation.y


func get_remote_drive_audit() -> Dictionary:
	return {
		"remote_driven": _remote_drive_enabled,
		"move_axis": _remote_move_axis,
		"run": _remote_run,
		"jump_pending": _remote_jump_pending,
		"control_enabled": _control_enabled,
		"camera_active": _camera_active,
	}


## A moving deck can briefly lose the last slide's floor flag while the
## capsule re-seats. Resolve support against the same published hull pose as
## normal walking before the server consumes a physical crew-seat edge.
## The caller still owns admission and the seat's identity/reach checks.
func refresh_remote_cabin_floor_support(frame: MovingInteriorFrame) -> bool:
	if not _remote_drive_enabled or _control_enabled \
			or _embodiment_state != EmbodimentState.ON_FOOT \
			or not is_inside_tree() or is_queued_for_deletion() \
			or not is_instance_valid(frame) or not frame.is_inside_tree() \
			or frame.is_queued_for_deletion() \
			or not is_instance_valid(_cabin_frame) \
			or not _cabin_frame.is_inside_tree() or _cabin_frame.is_queued_for_deletion() \
			or frame.get_moving_frame() != _cabin_frame \
			or not frame.is_occupant_registered(self) \
			or not frame.is_simulation_authority_for(self) \
			or _remote_jump_pending or _remote_floor_support_rejected:
		return false
	var up_speed := velocity.dot(_get_movement_up_direction())
	# A supported capsule's tangent projection can leave a tiny positive float
	# residue. Only its actual floor contact permits treating that as zero;
	# airborne bodies and genuine upward motion still cannot snap into a chair.
	if up_speed > 0.0 and not (is_on_floor() and is_zero_approx(up_speed)):
		return false
	if is_on_floor():
		return true
	var collision_transform := _get_interior_collision_transform()
	var shifted := not collision_transform.is_equal_approx(Transform3D.IDENTITY)
	if shifted:
		global_transform = collision_transform * global_transform
		velocity = collision_transform.basis * velocity
		up_direction = collision_transform.basis * up_direction
	# Keep the authored snap length and floor angle. This is one real collision
	# query, never a remembered support flag or a pending claim that can retry.
	var before_snap := global_transform
	apply_floor_snap()
	var supported := is_on_floor() and get_floor_normal().dot(up_direction) >= cos(floor_max_angle)
	if supported:
		supported = _recover_descending_floor_penetration(before_snap, velocity)
	if not supported:
		global_transform = before_snap
		_remote_floor_support_rejected = true
	if shifted:
		var carried_transform := collision_transform.affine_inverse()
		global_transform = carried_transform * global_transform
		velocity = carried_transform.basis * velocity
		up_direction = carried_transform.basis * up_direction
	return supported


func _get_interior_collision_transform() -> Transform3D:
	var collision_transform := Transform3D.IDENTITY
	var owner_ref: Variant = (
		get_meta(&"_moving_interior_frame_owner")
		if has_meta(&"_moving_interior_frame_owner") else null
	)
	if owner_ref is WeakRef:
		var frame_owner: Variant = (owner_ref as WeakRef).get_ref()
		if is_instance_valid(frame_owner) and frame_owner.has_method("get_occupant_collision_transform"):
			collision_transform = frame_owner.call("get_occupant_collision_transform", self)
	return collision_transform


func _move_in_interior_collision_frame(delta: float) -> void:
	var previous_world_position := global_position
	var pad_token := _rime_pad_guard_token
	var collision_transform := _get_interior_collision_transform()
	var shifted := not collision_transform.is_equal_approx(Transform3D.IDENTITY)
	if shifted:
		global_transform = collision_transform * global_transform
		velocity = collision_transform.basis * velocity
		up_direction = collision_transform.basis * up_direction
	var was_on_floor := is_on_floor()
	if _embodiment_state == EmbodimentState.ON_FOOT and was_on_floor \
			and is_instance_valid(_cabin_frame) and _cabin_frame.is_inside_tree() \
			and not _cabin_frame.is_queued_for_deletion():
		var movement_up := _get_movement_up_direction()
		var up_speed := velocity.dot(movement_up)
		if up_speed > 0.0 and is_zero_approx(up_speed):
			# A carried tangent can retain a positive float residue. Resolve it
			# through the ordinary gravity/contact path, including snap recovery.
			var gravity_step := _get_effective_gravity().length() * gravity_multiplier * delta
			if gravity_step > 0.0:
				velocity -= movement_up * (up_speed + gravity_step)
	var pre_move_transform := global_transform
	var pre_move_velocity := velocity
	if _discard_recovery_platform_motion:
		_discard_recovery_platform_motion = false
		var saved_floor_layers := platform_floor_layers
		var saved_wall_layers := platform_wall_layers
		var saved_on_leave := platform_on_leave
		# Suppress both the old platform's initial carry and its exit velocity.
		# Restore immediately: no temporary policy survives a detach or new seat.
		platform_floor_layers = 0
		platform_wall_layers = 0
		platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
		move_and_slide()
		platform_floor_layers = saved_floor_layers
		platform_wall_layers = saved_wall_layers
		platform_on_leave = saved_on_leave
	else:
		move_and_slide()
	_remote_floor_support_rejected = false
	_recover_floor_snap_penetration(pre_move_transform, pre_move_velocity, was_on_floor)
	if _resolve_step_up(pre_move_transform, pre_move_velocity, delta):
		var shape := _player_collision.shape
		var movement_up := _get_movement_up_direction()
		_step_up_event = {"frame": Engine.get_physics_frames(),
			"player_id": get_instance_id(), "capsule_id": _player_collision.get_instance_id(),
			"shape_id": shape.get_instance_id(), "start": pre_move_transform.origin,
			"landing": global_position, "intended": pre_move_velocity.slide(movement_up) * delta,
			"up": movement_up, "collision_transform": collision_transform,
			"bounds": _get_step_up_bounds()}
	if shifted:
		var carried_transform := collision_transform.affine_inverse()
		global_transform = carried_transform * global_transform
		velocity = carried_transform.basis * velocity
		up_direction = carried_transform.basis * up_direction

	_constrain_rime_pad_step(previous_world_position, pad_token)


## GodotPhysics can overestimate a capsule's downward snap sweep against a
## broad, thin box: a 0.35 m snap has returned 0.175 m travel through Ember's
## pad while still reporting floor contact. Validate only a descending snap
## with a separate zero-motion penetration query, which uses overlap recovery
## rather than the faulty directional sweep. Keep the authored snap distance.
func _recover_floor_snap_penetration(
		pre_move_transform: Transform3D,
		pre_move_velocity: Vector3,
		was_on_floor: bool
	) -> void:
	if not was_on_floor or not is_on_floor() or get_slide_collision_count() != 0:
		return
	var movement_up := _get_movement_up_direction()
	if (pre_move_transform.origin - global_position).dot(movement_up) <= safe_margin \
			or pre_move_velocity.dot(movement_up) > 0.0:
		return
	_recover_descending_floor_penetration(pre_move_transform, pre_move_velocity)


## Contact validation shared by a normal descending snap and an explicit
## remote support query. A floor flag alone cannot prove a thin-box snap stayed
## outside the deck: the bounded zero-motion query must also settle safely.
func _recover_descending_floor_penetration(
		pre_move_transform: Transform3D, pre_move_velocity: Vector3
	) -> bool:
	var movement_up := _get_movement_up_direction()
	var descent := (pre_move_transform.origin - global_position).dot(movement_up)
	if pre_move_velocity.dot(movement_up) > 0.0:
		return false
	var snapped := global_transform
	var recovered := snapped
	var collision := KinematicCollision3D.new()
	var capsule_query := PhysicsShapeQueryParameters3D.new()
	capsule_query.shape = _player_collision.shape
	capsule_query.collision_mask = collision_mask
	capsule_query.margin = 0.0
	var excluded_bodies: Array[RID] = [get_rid()]
	for body: PhysicsBody3D in get_collision_exceptions():
		excluded_bodies.append(body.get_rid())
	capsule_query.exclude = excluded_bodies
	# Each engine query performs bounded fractional overlap recovery. Probe to
	# actual capsule clearance before committing: a correction below safe_margin
	# can still leave the body inside a descending convex floor. Cap any lift at
	# the pre-snap level plus contact tolerance; never change tangent position or
	# use this as a second step-up/climbing solver.
	for _attempt in 4:
		var overlapping := test_move(
			recovered, Vector3.ZERO, collision, safe_margin, true, 4
		)
		var correction := collision.get_travel() if overlapping else Vector3.ZERO
		if overlapping:
			for contact_index in collision.get_collision_count():
				if collision.get_normal(contact_index).dot(movement_up) < cos(floor_max_angle):
					return false
		if correction.length() <= safe_margin:
			capsule_query.transform = recovered * _player_collision.transform
			if get_world_3d().direct_space_state.intersect_shape(capsule_query, 1).is_empty():
				if recovered.origin != snapped.origin:
					global_transform = recovered
				return true
		if correction.dot(movement_up) <= 0.0 \
				or correction.slide(movement_up).length() > safe_margin:
			return false
		recovered.origin += movement_up * correction.dot(movement_up)
		if (recovered.origin - snapped.origin).length() > descent + safe_margin:
			return false

	return false


func _process(delta: float) -> void:
	# Single writer for everything the view mode owns. The mode itself can change
	# from input, and its *effect* can change without any input at all -- boarding
	# suspends it, stepping back onto the deck resumes it -- so the whole camera
	# state is resolved from the current situation every frame rather than only at
	# the edges where the mode is set.
	_apply_camera_distance_ceiling()
	var weight := 1.0 - exp(-camera_zoom_speed * delta)
	_spring_arm.spring_length = lerpf(
		_spring_arm.spring_length,
		_target_camera_distance,
		weight
	)
	_camera_rig.position = _camera_rig.position.lerp(_get_camera_pivot(), weight)
	_ease_pitch_into_limits(weight)
	_update_avatar_self_culling()


func _input(event: InputEvent) -> void:
	_gamepad_look.observe(event, _owns_gamepad_look())
	# Observe before camera/control/UI guards: a GUI-handled release must still
	# retire the old press, including release/repress between physics ticks.
	if _interact_handoff_blocked:
		if event.is_action_released(&"interact") and not Input.is_action_pressed(&"interact"):
			_interact_handoff_released = true
		elif _interact_handoff_released and event.is_action_pressed(&"interact"):
			_interact_handoff_blocked = false
			_interact_handoff_released = false
	# A retained tutorial action can keep GUI focus during captured gameplay.
	# Its D-pad navigation must not consume the player's mapped camera control.
	# Only explicitly passive gameplay actions opt in; menus and text entry keep
	# the normal GUI-first route, and this controller remains the camera owner.
	if not _camera_active or not _control_enabled or _sleeping_context \
			or get_tree().paused or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed(&"pause"):
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not focused.is_in_group(&"gameplay_input_passthrough"):
		return
	if event.is_action_pressed(&"toggle_first_person"):
		toggle_camera_view_mode()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not _camera_active or not _control_enabled:
		return

	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if _sleeping_context:
		return

	if event.is_action_pressed("toggle_first_person"):
		toggle_camera_view_mode()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed:
			if mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP:
				_set_target_camera_distance(_target_camera_distance - camera_zoom_step)
				get_viewport().set_input_as_handled()
				return
			if mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_set_target_camera_distance(_target_camera_distance + camera_zoom_step)
				get_viewport().set_input_as_handled()
				return
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				get_viewport().set_input_as_handled()
				return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion := event as InputEventMouseMotion
		_camera_yaw.rotate_y(-mouse_motion.relative.x * mouse_sensitivity)
		_camera_yaw.rotation.y = wrapf(_camera_yaw.rotation.y, -PI, PI)
		var pitch_direction := 1.0 if invert_mouse_y else -1.0
		var pitch_limits := _get_pitch_limits()
		_pitch = clampf(
			_pitch + mouse_motion.relative.y * mouse_sensitivity * pitch_direction,
			pitch_limits.x,
			pitch_limits.y
		)
		_camera_pitch.rotation.x = _pitch
		get_viewport().set_input_as_handled()


func _owns_gamepad_look() -> bool:
	return is_inside_tree() and not is_queued_for_deletion() \
		and _camera_active and _control_enabled and not _remote_drive_enabled \
		and not _sleeping_context and not get_tree().paused \
		and is_instance_valid(_camera) and _camera.current


func _update_gamepad_look(delta: float) -> void:
	var step := _gamepad_look.angular_step(delta, _owns_gamepad_look())
	if step.is_zero_approx():
		return
	_camera_yaw.rotate_y(-step.x)
	_camera_yaw.rotation.y = wrapf(_camera_yaw.rotation.y, -PI, PI)
	var pitch_direction := 1.0 if invert_mouse_y else -1.0
	var pitch_limits := _get_pitch_limits()
	_pitch = clampf(_pitch + step.y * pitch_direction, pitch_limits.x, pitch_limits.y)
	_camera_pitch.rotation.x = _pitch


func _gameplay_interact_just_pressed() -> bool:
	if _interact_handoff_blocked:
		# A release alone can leave just_pressed true for this physics tick.
		# Clear only after that edge expires; a fresh event clears it in _input.
		if not Input.is_action_pressed(&"interact") \
				and not Input.is_action_just_pressed(&"interact"):
			_interact_handoff_blocked = false
			_interact_handoff_released = false
		return false
	return Input.is_action_just_pressed(&"interact")


## Enables or suspends on-foot movement and interaction input.
func set_control_enabled(enabled: bool) -> void:
	if enabled and _remote_drive_enabled:
		# A remote body is driven by its owner's accepted intent, never by the
		# host's keyboard. Asking for control on one is a no-op, not a takeover.
		return
	if (
		enabled
		and _embodiment_state != EmbodimentState.ON_FOOT
		and not (_station_seated_context and _embodiment_state == EmbodimentState.SEATED)
	):
		return
	if enabled and not _control_enabled:
		_prime_local_sprint_input()
		_interact_handoff_blocked = Input.is_action_pressed(&"interact") \
			or Input.is_action_just_pressed(&"interact")
		_interact_handoff_released = not Input.is_action_pressed(&"interact")
	_control_enabled = enabled
	if not enabled:
		_gamepad_look.clear()
		_reset_local_sprint_input()
		# Stop only deck-tangent locomotion. Zeroing world X/Z corrupts the local
		# vertical component aboard a pitched or rolled moving interior.
		var movement_up := _get_movement_up_direction()
		velocity = movement_up * velocity.dot(movement_up)
	if enabled and _camera_active and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Makes this controller's camera current, or relinquishes it to another rig.
func set_camera_active(active: bool) -> void:
	if active and _remote_drive_enabled:
		return
	_camera_active = active
	if not active:
		_gamepad_look.clear()
	# Remote bodies are configured before tree entry. Disable the authored
	# current camera then, before its enter-tree callback can select a view.
	var camera := _camera if is_instance_valid(_camera) else get_node_or_null("%PlayerCamera") as Camera3D
	if is_instance_valid(camera):
		camera.current = active
	if active and _control_enabled and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Moves the player to an exact world-space transform and clears residual motion.
func teleport_to(target: Transform3D) -> void:
	global_transform = target
	reset_physics_interpolation()
	velocity = Vector3.ZERO
	_clear_landing_recovery()
	_camera_yaw.rotation.y = 0.0
	_reset_body_facing()
	if _embodiment_state == EmbodimentState.ON_FOOT:
		_set_motion_state(MOTION_IDLE, 0.0, 1.0, true, true)


## Moves the visible character through a ship's entry point and into its pilot
## seat. The seat anchor is a live world-space Player-root frame (local forward
## is -Z), allowing the same character model to remain aboard a moving craft.
##
## `reference_frame` binds the whole transition to a live craft. Supply it
## whenever the craft can move during the transition — the endpoints are then
## rebased every tick, and the traversal arc is lifted along the craft's up
## rather than the world's.
func begin_boarding(
		entry_transform: Transform3D,
		seat_anchor: Node3D,
		duration: float = 1.1,
		reference_frame: Node3D = null,
		approach_waypoints: Array[Transform3D] = []
	) -> bool:
	if _embodiment_state != EmbodimentState.ON_FOOT \
			or not _hierarchy_is_live(self) or not _hierarchy_is_live(seat_anchor) \
			or (reference_frame != null and not _hierarchy_is_live(reference_frame)):
		return false

	# A new physical seat motion supersedes an interrupted handoff. Its eventual
	# completion still wakes older coordinators to reject their own generations.
	_boarding_completion_pending = false
	_boarding_completion_parent = null
	_reset_local_sprint_input()
	_gamepad_look.clear()
	_control_enabled = false
	velocity = Vector3.ZERO
	_clear_landing_recovery()
	# Locomotion turns the presentation pivot independently of the physical
	# CharacterBody. A boarding transition owns the root's world-space facing,
	# so carrying that last strafe yaw into its authored clips would leave the
	# pilot sitting sideways relative to the live seat anchor.
	_reset_body_facing()
	_set_embodied_collision_enabled(false)
	_seat_anchor = seat_anchor
	_process_after_seat_hierarchy(seat_anchor)
	_bind_transition_frame(reference_frame)
	_set_transition_waypoints(approach_waypoints)
	_transition_start = _clean_transform(global_transform)
	_transition_entry = _clean_transform(entry_transform)
	_transition_start_local = _to_transition_local(_transition_start)
	_transition_entry_local = _to_transition_local(_transition_entry)
	_transition_elapsed = 0.0
	_transition_duration = maxf(0.0, duration)
	_embodiment_state = EmbodimentState.BOARDING
	if not is_zero_approx(_transition_duration):
		_set_motion_state(
			MOTION_BOARDING,
			TRANSITION_MOTION_BLEND_TIME,
			BOARDING_CLIP_LENGTH / _transition_duration,
			true,
			true
		)

	if is_zero_approx(_transition_duration):
		_complete_boarding()
	return true


## Moves the visible character from the pilot seat to a safe exit pose.
## Collision is restored before disembarking_completed is emitted; locomotion
## remains disabled so the gameplay coordinator can decide when controls resume.
##
## Pass `reference_frame` when the exit pose belongs to a craft that may be
## moving — the exit is then held on that craft for the whole transition instead
## of being a world point the craft flies away from.
func begin_disembark(
		exit_transform: Transform3D,
		duration: float = 0.9,
		reference_frame: Node3D = null,
		exit_waypoints: Array[Transform3D] = []
	) -> bool:
	if _embodiment_state != EmbodimentState.SEATED:
		return false
	return _begin_disembark_motion(exit_transform, duration, reference_frame, exit_waypoints)


## A confirmed walking passenger uses the same physical exit motion as a pilot,
## without acquiring a seat or changing the craft's helm. Only a live supported
## on-foot body can start this transition; a flight or chair handoff cannot.
func begin_on_foot_exterior_exit(
		exit_transform: Transform3D,
		duration: float,
		reference_frame: Node3D,
		exit_waypoints: Array[Transform3D]
	) -> bool:
	if _embodiment_state != EmbodimentState.ON_FOOT or not is_on_floor() \
			or not _hierarchy_is_live(self) or not _hierarchy_is_live(reference_frame) \
			or exit_waypoints.is_empty() or _remote_drive_enabled:
		return false
	return _begin_disembark_motion(exit_transform, duration, reference_frame, exit_waypoints)


func _begin_disembark_motion(
		exit_transform: Transform3D,
		duration: float,
		reference_frame: Node3D,
		exit_waypoints: Array[Transform3D]
	) -> bool:
	_reset_local_sprint_input()
	_gamepad_look.clear()
	_control_enabled = false
	velocity = Vector3.ZERO
	_clear_landing_recovery()
	_reset_body_facing()
	_set_embodied_collision_enabled(false)
	_bind_transition_frame(reference_frame)
	_set_transition_waypoints(exit_waypoints)
	_transition_start = _clean_transform(global_transform)
	_transition_target = _clean_transform(exit_transform)
	_transition_start_local = _to_transition_local(_transition_start)
	_transition_target_local = _to_transition_local(_transition_target)
	_transition_elapsed = 0.0
	_transition_duration = maxf(0.0, duration)
	_embodiment_state = EmbodimentState.DISEMBARKING
	if not is_zero_approx(_transition_duration):
		_set_motion_state(
			MOTION_DISEMBARK_RECOVERY,
			TRANSITION_MOTION_BLEND_TIME,
			DISEMBARK_CLIP_LENGTH / _transition_duration,
			true,
			true
		)

	if is_zero_approx(_transition_duration):
		_complete_disembark()
	return true


## Lowers an exit pose onto the walkable support directly beneath it.
##
## A craft's exit marker is authored against the craft, not against whatever it
## happens to be parked on, so it can float above the deck (the Zenith's sits
## 0.53 m over Fleet Dock slab 01). A disembark that ends there drops the pilot
## and plays the airborne and landing-recovery clips beside the hull. Only ever
## lowers, never raises, and only onto walkable support within
## `EXIT_SUPPORT_MAX_DROP`; with nothing below, the authored pose is returned.
func settle_exit_onto_support(exit_transform: Transform3D) -> Transform3D:
	var clean := _clean_transform(exit_transform)
	var world := get_world_3d() if is_inside_tree() else null
	if world == null or not clean.origin.is_finite():
		return clean
	var up := clean.basis.y.normalized()
	if not up.is_finite() or up.is_zero_approx():
		up = Vector3.UP
	var query := PhysicsRayQueryParameters3D.create(
		clean.origin + up * EXIT_SUPPORT_PROBE_RISE,
		clean.origin - up * EXIT_SUPPORT_MAX_DROP,
		_standing_collision_mask
	)
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	query.hit_from_inside = false
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return clean
	var normal := hit.get("normal", Vector3.ZERO) as Vector3
	if normal.normalized().dot(up) < cos(floor_max_angle):
		return clean
	var drop := (clean.origin - (hit.get("position") as Vector3)).dot(up)
	if drop <= EXIT_SUPPORT_TOLERANCE:
		return clean
	clean.origin -= up * drop
	return clean


## Cancels any in-progress seat transition and restores one coherent physical
## on-foot body at `target`. This is reserved for destructive lifecycle recovery
## (for example a craft lost while its canopy or boarding animation is active).
## The completion signal for the interrupted transition is emitted deferred so
## an awaiting gameplay coroutine can observe its own invalidation token and
## return without continuing to mutate the recovered player.
func force_recovery_to_on_foot(target: Transform3D) -> void:
	var interrupted_state := _embodiment_state
	_reset_local_sprint_input()
	_gamepad_look.clear()
	_control_enabled = false
	_station_seated_context = false
	_sleeping_context = false
	# Destructive recovery is world-space by definition: the craft that owned the
	# frame and the cabin envelope is the thing that was just lost.
	_clear_cabin_containment()
	_transition_frame = null
	_set_transition_waypoints([])
	_transition_start = _clean_transform(target)
	_transition_entry = _transition_start
	_transition_target = _transition_start
	_transition_elapsed = 0.0
	_transition_duration = 0.0
	global_transform = _transition_start
	velocity = Vector3.ZERO
	_discard_recovery_platform_motion = true
	_clear_landing_recovery()
	_seat_anchor = null
	process_physics_priority = _standing_physics_priority
	_camera_yaw.rotation.y = 0.0
	_reset_body_facing()
	_embodiment_state = EmbodimentState.ON_FOOT
	_set_motion_state(MOTION_IDLE, 0.0, 1.0, true, true)
	_set_embodied_collision_enabled(true)
	reset_physics_interpolation()
	if interrupted_state == EmbodimentState.BOARDING:
		_queue_boarding_completion()
	elif interrupted_state == EmbodimentState.DISEMBARKING:
		_queue_disembarking_completion()


## True only after the boarding movement has reached the live pilot anchor.
func is_seated() -> bool:
	return _embodiment_state == EmbodimentState.SEATED


## Read-only identity check for restoring ownership of an already occupied seat.
func is_seated_at(anchor: Node3D) -> bool:
	return is_seated() and is_instance_valid(anchor) and _seat_anchor == anchor


## Read-only witness for retaining this exact unfinished physical seat handoff.
func is_boarding_at(anchor: Node3D) -> bool:
	return _embodiment_state == EmbodimentState.BOARDING \
		and is_instance_valid(anchor) and _seat_anchor == anchor


## Enables look/zoom and the interact edge while an ordinary station chair owns
## the seated handoff. Locomotion remains bypassed by the embodiment state.
func set_station_seated_context(enabled: bool) -> void:
	if not enabled and _embodiment_state == EmbodimentState.SEATED:
		_station_disembark_pending = true
	_station_seated_context = enabled and _embodiment_state == EmbodimentState.SEATED
	if not _station_seated_context:
		_reset_local_sprint_input()
		_gamepad_look.clear()
		_control_enabled = false


func is_station_seated() -> bool:
	return _station_seated_context and _embodiment_state == EmbodimentState.SEATED


## A bunk uses the live anchor/transition machinery without granting pilot
## controls. Its horizontal anchor lays the idle body on the mattress; E remains
## available to wake, while look and locomotion stay suspended during rest.
func set_sleeping_context(enabled: bool) -> void:
	_sleeping_context = enabled and is_seated()
	if _sleeping_context:
		_gamepad_look.clear()
	set_station_seated_context(enabled)
	if is_seated():
		_set_motion_state(
			MOTION_IDLE if _sleeping_context else MOTION_SEATED_CONTROL,
			0.0, 1.0, true, true
		)


func is_sleeping() -> bool:
	return _sleeping_context and is_seated()


func get_camera() -> Camera3D:
	return _camera


## The on-foot rig is the same `KEEP_HEIGHT` policy as the hero rigs, so it takes
## the same authored angle and the same ultrawide opt-out. `field_of_view` is the
## authored `camera_fov`; `limit_ultrawide` is the player's `limit_ultrawide_fov`.
func set_camera_fov(field_of_view: float, limit_ultrawide: bool = true) -> void:
	_authored_camera_fov = clampf(field_of_view, 55.0, 110.0)
	_limit_ultrawide_fov = limit_ultrawide
	_camera_fov_assigned = true
	_apply_camera_field_of_view()


## The authored angle the player chose, independent of their display.
func get_authored_camera_fov() -> float:
	return _authored_camera_fov


func is_ultrawide_fov_limited() -> bool:
	return _limit_ultrawide_fov


## The angle the on-foot rig is actually running at, after the ultrawide policy.
func get_camera_fov() -> float:
	return _camera.fov if _camera != null else DEFAULT_AUTHORED_CAMERA_FOV


func _apply_camera_field_of_view() -> void:
	if _camera == null:
		return
	_camera.fov = UltrawideFovPolicy.effective_vertical_fov_for_viewport(
		_authored_camera_fov, get_viewport(), _limit_ultrawide_fov
	)


func _bind_viewport_field_of_view_policy() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	if not viewport.size_changed.is_connected(_on_viewport_size_changed):
		viewport.size_changed.connect(_on_viewport_size_changed)


func _unbind_viewport_field_of_view_policy() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	if viewport.size_changed.is_connected(_on_viewport_size_changed):
		viewport.size_changed.disconnect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	if not _camera_fov_assigned:
		return
	_apply_camera_field_of_view()


## World-space point used by doors, seats, and other proximity interactions.
func get_interaction_origin() -> Vector3:
	return _interaction_origin.global_position


## Nearby layer-4 bodies and areas, ordered by distance from the player.
func get_nearby_interactables() -> Array[Node3D]:
	var nearby: Array[Node3D] = []
	if _embodiment_state != EmbodimentState.ON_FOOT:
		return nearby
	for body in _interaction_area.get_overlapping_bodies():
		if body is Node3D and body != self and body.is_inside_tree() \
				and not body.is_queued_for_deletion():
			nearby.append(body as Node3D)
	for area in _interaction_area.get_overlapping_areas():
		if area is Node3D and area != _interaction_area and area.is_inside_tree() \
				and not area.is_queued_for_deletion():
			nearby.append(area as Node3D)
	nearby.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return get_interaction_origin().distance_squared_to(a.global_position) \
			< get_interaction_origin().distance_squared_to(b.global_position)
	)
	return nearby


func get_interaction_direction() -> Vector3:
	return -_camera.global_basis.z.normalized()


func is_control_enabled() -> bool:
	return _control_enabled


## The scene-authored player that owns every visible locomotion and embodiment
## pose. It runs in manual/physics mode so pausing this controller also freezes
## the suit deterministically instead of letting a child tick independently.
func get_motion_animation_player() -> AnimationPlayer:
	return (
		_motion_animation_player
		if _motion_animation_player != null and is_instance_valid(_motion_animation_player)
		else null
	)


func get_authored_motion_state() -> StringName:
	return _motion_state


## Evidence-oriented motion metadata for the persistent Blender-authored,
## imported skeleton clips. CharacterBody traversal remains native authority.
func get_pilot_motion_audit() -> Dictionary:
	var live_presentation: PilotSkinnedPresentation = (
		_pilot_presentation
		if _pilot_presentation != null and is_instance_valid(_pilot_presentation)
		else null
	)
	var asset_audit := (
		live_presentation.get_asset_audit_report()
		if live_presentation != null else {}
	)
	# Reading an evidence audit is itself an explicit integrity boundary. Do not
	# leave a presentation selected after its full immutable contract has just
	# failed, even if its cheap per-tick structure still looks plausible.
	if not bool(asset_audit.get("valid", false)) and _using_imported_pilot_presentation:
		_imported_presentation_rejected = true
		_select_fallback_motion_authority()
	var expected_player := (
		live_presentation.get_animation_player()
		if live_presentation != null else null
	)
	var live_player: AnimationPlayer = (
		_motion_animation_player
		if _motion_animation_player != null and is_instance_valid(_motion_animation_player)
		else null
	)
	var driver_is_imported := live_player != null and live_player == expected_player
	var driver_active := driver_is_imported and live_player.active
	var driver_speed_matches := (
		driver_is_imported
		and is_finite(live_player.speed_scale)
		and live_player.speed_scale > 0.0
		and is_equal_approx(live_player.speed_scale, _motion_playback_rate)
	)
	var assigned_state_matches := driver_is_imported and (
		_motion_state.is_empty() or live_player.assigned_animation == _motion_state
	)
	var driver_completed_state := false
	if assigned_state_matches and not _motion_state.is_empty() and not live_player.is_playing():
		var assigned_clip := live_player.get_animation(_motion_state)
		driver_completed_state = (
			assigned_clip != null
			and assigned_clip.loop_mode == Animation.LOOP_NONE
			and live_player.current_animation_position >= assigned_clip.length - 0.002
		)
	var driver_matches_cached_state := (
		driver_active
		and driver_speed_matches
		and assigned_state_matches
		and (
			_motion_state.is_empty()
			or live_player.is_playing()
			or driver_completed_state
		)
	)
	var library := live_player.get_animation_library(&"") if driver_is_imported else null
	var animation_roster_exact := _motion_animation_player_roster_is_exact()
	var legacy_library_trusted := _legacy_motion_library_is_trusted()
	var legacy_inert := (
		_legacy_motion_animation_player != null
		and is_instance_valid(_legacy_motion_animation_player)
		and not _legacy_motion_animation_player.active
		and not _legacy_motion_animation_player.is_playing()
	)
	return {
		"version": PILOT_MOTION_VERSION,
		"authorship": &"original_script_assisted_blender",
		"motion_capture": false,
		"runtime_clip_generation": false,
		"manual_physics_sampling": driver_is_imported and live_player.callback_mode_process
			== AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL,
		"driver_is_imported": driver_is_imported,
		"driver_active": driver_active,
		"driver_speed_matches": driver_speed_matches,
		"expected_playback_rate": _motion_playback_rate,
		"driver_matches_cached_state": driver_matches_cached_state,
		"animation_player_roster_exact": animation_roster_exact,
		"legacy_library_trusted": legacy_library_trusted,
		"legacy_library_signature": _legacy_motion_library_signature(
			_legacy_motion_library_backup
		),
		"legacy_driver_inert": legacy_inert,
		"fallback_active": not _using_imported_pilot_presentation,
		"imported_presentation_rejected": _imported_presentation_rejected,
		"motion_authority_contaminated": _motion_authority_contaminated,
		"current_state": _motion_state,
		"clip_count": library.get_animation_list().size() if library != null else 0,
		"has_reset": library != null and library.has_animation(MOTION_RESET),
		"has_idle": library != null and library.has_animation(MOTION_IDLE),
		"has_walk": library != null and library.has_animation(MOTION_WALK),
		"has_run": library != null and library.has_animation(MOTION_RUN),
		"has_jump": library != null and library.has_animation(MOTION_JUMP),
		"has_airborne": library != null and library.has_animation(MOTION_AIRBORNE),
		"has_landing_recovery": library != null and library.has_animation(MOTION_LANDING_RECOVERY),
		"has_boarding": library != null and library.has_animation(MOTION_BOARDING),
		"has_seated_control": library != null
			and library.has_animation(MOTION_SEATED_CONTROL),
		"has_disembark_recovery": library != null
			and library.has_animation(MOTION_DISEMBARK_RECOVERY),
		"imported_track_count": int(asset_audit.get("imported_track_count", 0)),
		"bone_count": int(asset_audit.get("bone_count", 0)),
		"asset_valid": bool(asset_audit.get("valid", false)),
		"valid": (
			bool(asset_audit.get("valid", false))
			and _using_imported_pilot_presentation
			and driver_matches_cached_state
			and animation_roster_exact
			and legacy_library_trusted
			and legacy_inert
		),
	}


## Stable access to the imported Blender pressure-suit presentation.
func get_pilot_visual_root() -> Node3D:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return null
	var result := _pilot_presentation.get_visual_root()
	return result if result != null and is_instance_valid(result) else null


## Semantic world-space direction in which the visible pilot is looking. The
## imported suit publishes its authored +Z face; the legacy fallback is -Z.
func get_pilot_visual_forward_direction() -> Vector3:
	if (
		_using_imported_pilot_presentation
		and _pilot_presentation != null
		and is_instance_valid(_pilot_presentation)
	):
		return _pilot_presentation.get_visual_forward_direction()
	if _body_pivot != null and is_instance_valid(_body_pivot):
		return -_body_pivot.global_basis.z.normalized()
	return Vector3.ZERO


## Current player-local bounds of the visible suit. Because these are sampled
## from the live rig they can be used to audit both the standing and seated
## silhouettes without assuming a particular ship or seat transform.
func get_pilot_visual_bounds() -> AABB:
	var pilot_root := get_pilot_visual_root()
	if pilot_root == null or not is_inside_tree():
		return AABB()
	var inverse_player := global_transform.affine_inverse()
	var bounds := AABB()
	var has_bounds := false
	for part in get_pilot_visual_parts():
		if not part.visible or part.mesh == null:
			continue
		var part_bounds := _transformed_aabb(
			part.get_aabb(),
			inverse_player * part.global_transform
		)
		bounds = bounds.merge(part_bounds) if has_bounds else part_bounds
		has_bounds = true
	return bounds


func get_pilot_visual_parts() -> Array[MeshInstance3D]:
	var parts: Array[MeshInstance3D] = []
	var pilot_root := get_pilot_visual_root()
	if pilot_root == null:
		return parts
	for candidate in pilot_root.find_children("*", "MeshInstance3D", true, false):
		var part := candidate as MeshInstance3D
		if part != null:
			parts.append(part)
	return parts


## Read-only proof of the latest visual foot-placement pass. The presentation
## returns a detached copy so tests and capture tooling cannot acquire pose
## authority through this diagnostic seam.
func get_grounded_foot_placement_snapshot() -> Dictionary:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return {}
	return _pilot_presentation.get_foot_placement_snapshot()


## Runtime presentation contract used by visual regression tests and capture
## tooling. Measurements come from the generated meshes rather than duplicated
## nominal constants, so future proportion changes cannot silently stale it.
func get_pilot_presentation_audit() -> Dictionary:
	var pilot_root := get_pilot_visual_root()
	var live_presentation: PilotSkinnedPresentation = (
		_pilot_presentation
		if _pilot_presentation != null and is_instance_valid(_pilot_presentation)
		else null
	)
	var asset_audit := (
		live_presentation.get_asset_audit_report()
		if live_presentation != null else {}
	)
	if not bool(asset_audit.get("valid", false)) and _using_imported_pilot_presentation:
		_imported_presentation_rejected = true
		_select_fallback_motion_authority()
	var errors := PackedStringArray(asset_audit.get("errors", PackedStringArray()))
	var live_visual_root: Node3D = (
		_visual_root if _visual_root != null and is_instance_valid(_visual_root) else null
	)
	var live_body_pivot: Node3D = (
		_body_pivot if _body_pivot != null and is_instance_valid(_body_pivot) else null
	)
	if (
		live_visual_root == null
		or live_visual_root.get_parent() != self
		or live_visual_root.top_level
		or not live_visual_root.transform.is_equal_approx(Transform3D.IDENTITY)
	):
		errors.append("Player VisualRoot mounting authority drifted")
	if live_body_pivot == null or live_visual_root == null:
		errors.append("Player BodyPivot mounting authority is missing")
	else:
		var body_rotation := live_body_pivot.rotation
		if (
			live_body_pivot.get_parent() != live_visual_root
			or live_body_pivot.top_level
			or not live_body_pivot.position.is_zero_approx()
			or not live_body_pivot.scale.is_equal_approx(Vector3.ONE)
			or not body_rotation.is_finite()
			or not is_zero_approx(body_rotation.x)
			or not is_zero_approx(body_rotation.z)
		):
			errors.append("Player BodyPivot mounting authority drifted")
	if (
		live_presentation == null
		or live_body_pivot == null
		or live_presentation.get_parent() != live_body_pivot
		or live_presentation.top_level
		or not live_presentation.transform.is_equal_approx(Transform3D.IDENTITY)
		or not live_presentation.visible
	):
		errors.append("PilotSkinnedPresentation mounting authority drifted")
	var expected_player := (
		live_presentation.get_animation_player()
		if live_presentation != null else null
	)
	if (
		expected_player == null
		or not is_instance_valid(expected_player)
		or _motion_animation_player == null
		or not is_instance_valid(_motion_animation_player)
		or _motion_animation_player != expected_player
		or not _using_imported_pilot_presentation
	):
		errors.append("Player motion authority is not the imported pilot AnimationPlayer")
	if not _motion_animation_player_roster_is_exact():
		errors.append("Player AnimationPlayer authority roster drifted")
	if not _legacy_motion_library_is_trusted():
		errors.append("Player legacy recovery motion library drifted")
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
		or (
			is_instance_valid(_legacy_motion_animation_player)
			and (
				_legacy_motion_animation_player.active
				or _legacy_motion_animation_player.is_playing()
			)
		)
	):
		errors.append("Player legacy recovery motion driver is not inert")
	var visual_bounds: AABB = asset_audit.get("bind_bounds", AABB())
	var report := asset_audit.duplicate(true)
	report["errors"] = errors
	report["valid"] = bool(asset_audit.get("valid", false)) and pilot_root != null and errors.is_empty()
	report["version"] = &"blender_skinned_v2"
	report["style"] = &"realistic_stylised"
	report["visible_bounds"] = visual_bounds
	report["visible_height_m"] = visual_bounds.size.y
	report["ground_contact_y"] = visual_bounds.position.y
	report["visible_part_count"] = get_pilot_visual_parts().size()
	report["embodiment_state"] = _embodiment_state
	report["motion_version"] = PILOT_MOTION_VERSION
	report["motion_authorship"] = &"original_script_assisted_blender"
	report["motion_capture"] = false
	report["motion_state"] = _motion_state
	report["visual_facing_yaw_offset_rad"] = _get_visual_facing_yaw_offset()
	report["visual_forward_direction"] = get_pilot_visual_forward_direction()
	report["animation_player_roster_exact"] = _motion_animation_player_roster_is_exact()
	report["legacy_library_trusted"] = _legacy_motion_library_is_trusted()
	report["fallback_active"] = not _using_imported_pilot_presentation
	report["imported_presentation_rejected"] = _imported_presentation_rejected
	return report


func get_pilot_material(material_role: StringName) -> StandardMaterial3D:
	return _pilot_materials.get(String(material_role)) as StandardMaterial3D


func _update_embodiment(delta: float) -> void:
	velocity = Vector3.ZERO
	match _embodiment_state:
		EmbodimentState.BOARDING:
			_update_boarding(delta)
		EmbodimentState.SEATED:
			_follow_seat_anchor()
		EmbodimentState.DISEMBARKING:
			_update_disembarking(delta)


func _update_boarding(delta: float) -> void:
	if not is_instance_valid(_seat_anchor):
		_transition_frame = null
		_set_transition_waypoints([])
		# Retain a stable, collision-free pose if the ship disappears. The
		# gameplay owner can recover the player with begin_disembark once it has
		# selected a safe exit transform.
		_embodiment_state = EmbodimentState.SEATED
		_set_motion_state(MOTION_SEATED_CONTROL, 0.0, 1.0, true, true)
		_queue_boarding_completion()
		return

	_transition_elapsed = minf(_transition_elapsed + delta, _transition_duration)
	var progress := clampf(_transition_elapsed / _transition_duration, 0.0, 1.0)

	var traversal_up := _get_transition_up_direction()
	if progress <= BOARDING_ENTRY_FRACTION:
		var entry_progress := _smoothstep(progress / BOARDING_ENTRY_FRACTION)
		if _transition_waypoints.is_empty():
			global_transform = _interpolate_transform(
				_resolve_transition_transform(_transition_start, _transition_start_local),
				_resolve_transition_transform(_transition_entry, _transition_entry_local),
				entry_progress
			)
			global_position += traversal_up * _transition_step_height(entry_progress, BOARDING_STEP_HEIGHT)
		else:
			global_transform = _interpolate_waypoint_transition(
				_resolve_transition_transform(_transition_entry, _transition_entry_local),
				entry_progress
			)
	else:
		var seat_progress := _smoothstep(
			(progress - BOARDING_ENTRY_FRACTION) / (1.0 - BOARDING_ENTRY_FRACTION)
		)
		global_transform = _interpolate_transform(
			_resolve_transition_transform(_transition_entry, _transition_entry_local),
			_get_live_seat_transform(),
			seat_progress
		)
		global_position += traversal_up * _transition_step_height(
			seat_progress,
			BOARDING_STEP_HEIGHT
		)

	if progress >= 1.0:
		_complete_boarding()


func _complete_boarding() -> void:
	if is_instance_valid(_seat_anchor):
		global_transform = _get_live_seat_transform()
	_transition_frame = null
	_set_transition_waypoints([])
	velocity = Vector3.ZERO
	_reset_body_facing()
	_embodiment_state = EmbodimentState.SEATED
	_set_motion_state(MOTION_SEATED_CONTROL, 0.0, 1.0, true, true)
	reset_physics_interpolation()
	# Deferred completion keeps the zero-duration path await-safe and gives the
	# final transform the same observable ordering as an animated transition.
	_queue_boarding_completion()


func _follow_seat_anchor() -> void:
	if is_instance_valid(_seat_anchor):
		global_transform = _get_live_seat_transform()
	velocity = Vector3.ZERO


func _update_disembarking(delta: float) -> void:
	_transition_elapsed = minf(_transition_elapsed + delta, _transition_duration)
	var progress := clampf(_transition_elapsed / _transition_duration, 0.0, 1.0)
	var eased_progress := _smoothstep(progress)
	if _transition_waypoints.is_empty():
		global_transform = _interpolate_transform(
			_resolve_transition_transform(_transition_start, _transition_start_local),
			_resolve_transition_transform(_transition_target, _transition_target_local),
			eased_progress
		)
		global_position += _get_transition_up_direction() * _transition_step_height(eased_progress, DISEMBARK_STEP_HEIGHT)
	else:
		global_transform = _interpolate_waypoint_transition(
			_resolve_transition_transform(_transition_target, _transition_target_local), eased_progress
		)

	if progress >= 1.0:
		_complete_disembark()


func _set_transition_waypoints(poses: Array[Transform3D]) -> void:
	_transition_waypoints.clear()
	_transition_waypoints_local.clear()
	for pose in poses:
		var clean := _clean_transform(pose)
		_transition_waypoints.append(clean)
		_transition_waypoints_local.append(_to_transition_local(clean))


## Distance-weighted segments keep a stair/threshold route continuous. Resolve
## all points through the same live ship frame as the original endpoints.
func _interpolate_waypoint_transition(target: Transform3D, progress: float) -> Transform3D:
	var points: Array[Transform3D] = [
		_resolve_transition_transform(_transition_start, _transition_start_local)]
	for index in _transition_waypoints.size():
		points.append(_resolve_transition_transform(
			_transition_waypoints[index], _transition_waypoints_local[index]))
	points.append(target)
	var total := 0.0
	for index in points.size() - 1:
		total += points[index].origin.distance_to(points[index + 1].origin)
	var remaining := clampf(progress, 0.0, 1.0) * total
	for index in points.size() - 1:
		var length := points[index].origin.distance_to(points[index + 1].origin)
		if remaining <= length and length > 0.00001:
			return _interpolate_transform(points[index], points[index + 1], remaining / length)
		remaining -= length
	return target


func _complete_disembark() -> void:
	global_transform = _resolve_transition_transform(
		_transition_target,
		_transition_target_local
	)
	_transition_frame = null
	_set_transition_waypoints([])
	velocity = Vector3.ZERO
	_clear_landing_recovery()
	_seat_anchor = null
	_station_seated_context = false
	_sleeping_context = false
	_station_disembark_pending = false
	process_physics_priority = _standing_physics_priority
	_reset_body_facing()
	_embodiment_state = EmbodimentState.ON_FOOT
	if _station_disembark_pending:
		_station_disembark_pending = false
		_control_enabled = true
	_set_motion_state(MOTION_IDLE, 0.0, 1.0, true, true)
	_set_embodied_collision_enabled(true)
	reset_physics_interpolation()
	# CollisionShape3D's deferred enable is queued first, so observers resume
	# locomotion only after the player is collision-ready at the exit point.
	_queue_disembarking_completion()


func _queue_boarding_completion() -> void:
	_boarding_completion_pending = true
	_boarding_completion_parent = weakref(get_parent()) if get_parent() != null else null
	call_deferred("_flush_pending_transition_completions")


func _queue_disembarking_completion() -> void:
	_disembarking_completion_pending = true
	_disembarking_completion_parent = weakref(get_parent()) if get_parent() != null else null
	call_deferred("_flush_pending_transition_completions")


func _hierarchy_is_live(node: Node) -> bool:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return false
	var ancestor := node
	while ancestor != null:
		if ancestor.is_queued_for_deletion():
			return false
		ancestor = ancestor.get_parent()
	return true


func _completion_parent_is_current(owner: WeakRef) -> bool:
	return owner != null and is_instance_valid(owner.get_ref()) \
		and owner.get_ref() == get_parent()


func _flush_pending_transition_completions() -> void:
	if not _hierarchy_is_live(self):
		return
	if _boarding_completion_pending:
		_boarding_completion_pending = false
		var current_parent := _completion_parent_is_current(_boarding_completion_parent)
		_boarding_completion_parent = null
		if current_parent:
			boarding_completed.emit()
	if _disembarking_completion_pending:
		_disembarking_completion_pending = false
		var current_parent := _completion_parent_is_current(_disembarking_completion_parent)
		_disembarking_completion_parent = null
		if current_parent:
			disembarking_completed.emit()


func _set_embodied_collision_enabled(enabled: bool) -> void:
	if enabled:
		collision_layer = _standing_collision_layer
		collision_mask = _standing_collision_mask
		_interaction_area.collision_mask = _standing_interaction_mask
	else:
		collision_layer = 0
		collision_mask = 0
		_interaction_area.collision_mask = 0
	_player_collision.set_deferred(&"disabled", not enabled)


func _get_live_seat_transform() -> Transform3D:
	return _clean_transform(_seat_anchor.global_transform)


func _process_after_seat_hierarchy(seat_anchor: Node3D) -> void:
	var latest_priority := _standing_physics_priority
	var ancestor: Node = seat_anchor
	while ancestor != null:
		latest_priority = maxi(latest_priority, ancestor.process_physics_priority + 1)
		ancestor = ancestor.get_parent()
	process_physics_priority = latest_priority


func _reset_body_facing() -> void:
	_target_body_yaw = 0.0
	_apply_body_facing_rotation()


func _get_visual_facing_yaw_offset() -> float:
	return (
		IMPORTED_PILOT_FACING_YAW_OFFSET
		if _using_imported_pilot_presentation else 0.0
	)


func _get_body_pivot_target_yaw() -> float:
	return wrapf(_target_body_yaw + _get_visual_facing_yaw_offset(), -PI, PI)


func _apply_body_facing_rotation() -> void:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return
	if not is_finite(_target_body_yaw):
		_target_body_yaw = 0.0
	_body_pivot.rotation = Vector3(0.0, _get_body_pivot_target_yaw(), 0.0)


func _bind_transition_frame(reference_frame: Node3D) -> void:
	_transition_frame = reference_frame if is_instance_valid(reference_frame) else null


func _to_transition_local(world_transform: Transform3D) -> Transform3D:
	if not is_instance_valid(_transition_frame):
		return world_transform
	return _clean_transform(_transition_frame.global_transform).affine_inverse() * world_transform


## Replays a captured endpoint against the live craft it was captured on. With
## no bound frame this is the historical world-space behaviour, unchanged.
func _resolve_transition_transform(
		world_transform: Transform3D,
		local_transform: Transform3D
	) -> Transform3D:
	if not is_instance_valid(_transition_frame):
		return world_transform
	return _clean_transform(
		_clean_transform(_transition_frame.global_transform) * local_transform
	)


func _get_transition_up_direction() -> Vector3:
	if not is_instance_valid(_transition_frame):
		return Vector3.UP
	var frame_up := _transition_frame.global_basis.y.normalized()
	return frame_up if frame_up.is_finite() and not frame_up.is_zero_approx() else Vector3.UP


## Confines this body to `local_bounds` expressed in `frame`'s local space.
##
## This is the whole anti-stranding mechanism for leaving a pilot seat away from
## a berth, and it is deliberately a hard physical constraint rather than a
## warning: an occupant who reaches the envelope is stopped at it, and one who
## somehow ends up well outside it — a fall through the deck, a teleport, an
## impulse — is returned bodily to `recall_transform`. The recall pose is stored
## in frame-local space so it stays valid however far the craft has travelled.
func set_cabin_containment(
		frame: Node3D,
		local_bounds: AABB,
		recall_transform: Transform3D
	) -> bool:
	if not _can_mutate_live_cabin_containment():
		return false
	if not is_instance_valid(frame) or not frame.is_inside_tree() or frame.is_queued_for_deletion():
		return false
	var canonical := local_bounds.abs()
	if canonical.size.x <= 0.0 or canonical.size.y <= 0.0 or canonical.size.z <= 0.0:
		return false
	_cabin_frame = frame
	_cabin_bounds = canonical
	_cabin_recall_local = _clean_transform(frame.global_transform).affine_inverse() \
		* _clean_transform(recall_transform)
	_cabin_clamp_count = 0
	_cabin_recall_count = 0
	# The envelope that confines the body also bounds what the camera can see out
	# of, so it is the right place to shorten the boom. Doing it here rather than
	# at the call site means every future craft that publishes a cabin inherits
	# the interior framing without its author having to know about the camera.
	_set_camera_distance_ceiling(interior_camera_distance)
	return true


func clear_cabin_containment() -> void:
	if not _can_mutate_live_cabin_containment():
		return
	_clear_cabin_containment()


func _clear_cabin_containment() -> void:
	_cabin_frame = null
	_cabin_bounds = AABB()
	_cabin_recall_local = Transform3D.IDENTITY
	_set_camera_distance_ceiling(maximum_camera_distance)


func _can_mutate_live_cabin_containment() -> bool:
	return is_inside_tree() and not is_queued_for_deletion()


func is_cabin_containment_active() -> bool:
	return is_instance_valid(_cabin_frame)


## Inspectable containment state. `contained` is the invariant a stranding test
## asserts: while containment is active the body is inside the envelope.
func get_cabin_containment_report() -> Dictionary:
	var active := _can_mutate_live_cabin_containment() and is_instance_valid(_cabin_frame)
	var local_position := Vector3.INF
	if active:
		local_position = _clean_transform(
			_cabin_frame.global_transform
		).affine_inverse() * global_position
	return {
		"active": active,
		"frame": _cabin_frame,
		"local_bounds": _cabin_bounds,
		"local_position": local_position,
		"contained": active and _cabin_contains_position(local_position),
		"clamp_count": _cabin_clamp_count,
		"recall_count": _cabin_recall_count,
	}


## A hull may opt into its current coordinator's physical boundary predicate.
## Every retained identity and bound must still agree; detached/replaced
## coordinators or changed cabin contracts fall back to the cached strict box.
func _cabin_contains_position(local_position: Vector3) -> bool:
	if is_instance_valid(_cabin_frame) and _cabin_frame.is_inside_tree() \
			and not _cabin_frame.is_queued_for_deletion() \
			and _cabin_frame.has_method(&"get_cabin_containment_coordinator") \
			and _cabin_frame.has_method(&"get_in_flight_cabin_report"):
		var coordinator := _cabin_frame.call(&"get_cabin_containment_coordinator") as MovingInteriorFrame
		var cabin := _cabin_frame.call(&"get_in_flight_cabin_report") as Dictionary
		if is_instance_valid(coordinator) and coordinator.is_inside_tree() \
				and not coordinator.is_queued_for_deletion() and cabin.get("frame") == coordinator \
				and bool(cabin.get("supported", false)) \
				and _cabin_frame.is_ancestor_of(coordinator) \
				and coordinator.get_moving_frame() == _cabin_frame \
				and cabin.get("local_bounds", AABB()) == _cabin_bounds \
				and coordinator.get_interior_bounds() == _cabin_bounds \
				and coordinator.is_occupant_registered(self):
			return coordinator.contains_world_position(global_position)
	return _cabin_bounds.has_point(local_position)


## Runs immediately after the slide, so the slide remains the only mover and
## this only ever corrects a result that already left the cabin.
func _resolve_cabin_containment() -> void:
	if not is_instance_valid(_cabin_frame):
		if _cabin_frame != null:
			_clear_cabin_containment()
		return
	if _embodiment_state != EmbodimentState.ON_FOOT:
		return
	var frame_transform := _clean_transform(_cabin_frame.global_transform)
	var local_position := frame_transform.affine_inverse() * global_position
	if not local_position.is_finite():
		_recall_into_cabin(frame_transform)
		return
	if _cabin_contains_position(local_position):
		return

	var minimum := _cabin_bounds.position + Vector3.ONE * CABIN_CONTAINMENT_INSET
	var maximum := _cabin_bounds.position + _cabin_bounds.size - Vector3.ONE * CABIN_CONTAINMENT_INSET
	var outer_maximum := _cabin_bounds.position + _cabin_bounds.size
	var clamped := local_position
	# Only the escaped axes need the inset. A doorway nudge must preserve a
	# valid deck height, even when that floor lies inside the inset margin.
	for axis in 3:
		if local_position[axis] < _cabin_bounds.position[axis] \
				or local_position[axis] > outer_maximum[axis]:
			clamped[axis] = clampf(
				local_position[axis], minf(minimum[axis], maximum[axis]),
				maxf(minimum[axis], maximum[axis])
			)
	var correction := clamped - local_position
	# Below the deck plane is a failure of the floor, not a nudge at a doorway:
	# clamping there would place the capsule inside the deck collider.
	var fell_through := local_position.y < _cabin_bounds.position.y
	if fell_through or correction.length() > CABIN_HARD_RECALL_DISTANCE:
		_recall_into_cabin(frame_transform)
		return

	global_position = frame_transform * clamped
	var world_correction := (frame_transform.basis * correction)
	if not world_correction.is_zero_approx():
		var inward := world_correction.normalized()
		var outward_speed := -velocity.dot(inward)
		if outward_speed > 0.0:
			velocity += inward * outward_speed
	_cabin_clamp_count += 1


func _recall_into_cabin(frame_transform: Transform3D) -> void:
	global_position = (frame_transform * _cabin_recall_local).origin
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	_cabin_recall_count += 1


func _clean_transform(value: Transform3D) -> Transform3D:
	return Transform3D(value.basis.orthonormalized(), value.origin)


func _interpolate_transform(from: Transform3D, to: Transform3D, weight: float) -> Transform3D:
	var amount := clampf(weight, 0.0, 1.0)
	var from_rotation := from.basis.orthonormalized().get_rotation_quaternion()
	var to_rotation := to.basis.orthonormalized().get_rotation_quaternion()
	return Transform3D(
		Basis(from_rotation.slerp(to_rotation, amount)).orthonormalized(),
		from.origin.lerp(to.origin, amount)
	)


func _smoothstep(value: float) -> float:
	var amount := clampf(value, 0.0, 1.0)
	return amount * amount * (3.0 - 2.0 * amount)


func _transition_step_height(progress: float, height: float) -> float:
	var amount := clampf(progress, 0.0, 1.0)
	# Preserve the established collision-free world traversal arc. This moves the
	# CharacterBody root only; all visible rig articulation comes from authored
	# AnimationPlayer tracks.
	return sin(amount * PI) * height


## The scene-authored pivot animation is retained as a recovery authority when
## the imported skinned presentation fails its immutable contract at runtime.
## Keep a private, detached copy of that trusted library: mutating the inactive
## scene resource must never poison the recovery driver or silently animate the
## imported skeleton through a second AnimationPlayer.
func _initialize_legacy_motion_authority() -> void:
	_legacy_motion_library_backup = null
	_legacy_motion_pristine_library = null
	_legacy_motion_library_id = 0
	_legacy_motion_animation_ids.clear()
	_legacy_motion_animation_contract.clear()
	_legacy_motion_node_contract.clear()
	_legacy_motion_player_contract.clear()
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
	):
		return
	var source_library := _legacy_motion_animation_player.get_animation_library(&"")
	if source_library == null:
		return
	if not _legacy_source_library_has_safe_track_roster(source_library):
		_motion_authority_contaminated = true
		_legacy_motion_animation_player.stop()
		_legacy_motion_animation_player.active = false
		for library_name in _legacy_motion_animation_player.get_animation_library_list():
			_legacy_motion_animation_player.remove_animation_library(library_name)
		return
	_legacy_motion_library_backup = source_library.duplicate(true) as AnimationLibrary
	if _legacy_motion_library_backup == null:
		return
	_legacy_motion_pristine_library = _legacy_motion_library_backup.duplicate(true) as AnimationLibrary
	_legacy_motion_animation_player.remove_animation_library(&"")
	_legacy_motion_animation_player.add_animation_library(&"", _legacy_motion_library_backup)
	_legacy_motion_library_id = _legacy_motion_library_backup.get_instance_id()
	for clip_name in PILOT_MOTION_CLIPS:
		var animation := _legacy_motion_library_backup.get_animation(clip_name)
		if animation == null:
			continue
		_legacy_motion_animation_ids[clip_name] = animation.get_instance_id()
		_legacy_motion_animation_contract[clip_name] = _legacy_animation_contract(animation)
	for required_path in [
		NodePath("VisualRoot"),
		NodePath("VisualRoot/BodyPivot"),
		NodePath("VisualRoot/BodyPivot/LeftArm"),
		NodePath("VisualRoot/BodyPivot/RightArm"),
		NodePath("VisualRoot/BodyPivot/LeftLeg"),
		NodePath("VisualRoot/BodyPivot/RightLeg"),
	]:
		var node := get_node_or_null(required_path) as Node3D
		if node != null:
			_legacy_motion_node_contract[required_path] = node.get_instance_id()
	_legacy_motion_animation_player.stop()
	_legacy_motion_animation_player.active = false
	_legacy_motion_animation_player.callback_mode_process = (
		AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	)
	_legacy_motion_player_contract = {
		"root_node": _legacy_motion_animation_player.root_node,
		"root_motion_track": _legacy_motion_animation_player.root_motion_track,
		"root_motion_local": _legacy_motion_animation_player.root_motion_local,
		"deterministic": _legacy_motion_animation_player.deterministic,
		"callback_process": _legacy_motion_animation_player.callback_mode_process,
		"callback_method": _legacy_motion_animation_player.callback_mode_method,
		"callback_discrete": _legacy_motion_animation_player.callback_mode_discrete,
		"process_mode": _legacy_motion_animation_player.process_mode,
		"script_id": (
			_legacy_motion_animation_player.get_script().get_instance_id()
			if _legacy_motion_animation_player.get_script() != null else 0
		),
	}


func _legacy_source_library_has_safe_track_roster(library: AnimationLibrary) -> bool:
	if library == null or library.get_animation_list().size() != PILOT_MOTION_CLIPS.size():
		return false
	for clip_name in PILOT_MOTION_CLIPS:
		var animation := library.get_animation(clip_name)
		if animation == null or animation.get_track_count() != LEGACY_MOTION_TRACK_PATHS.size():
			return false
		var observed_paths: Array[NodePath] = []
		for track_index in animation.get_track_count():
			var track_type := animation.track_get_type(track_index)
			var track_path := animation.track_get_path(track_index)
			if (
				track_type != Animation.TYPE_VALUE
				or not LEGACY_MOTION_TRACK_PATHS.has(track_path)
				or observed_paths.has(track_path)
				or not animation.track_is_enabled(track_index)
			):
				return false
			observed_paths.append(track_path)
			for key_index in animation.track_get_key_count(track_index):
				var value: Variant = animation.track_get_key_value(track_index, key_index)
				if value is float and not is_finite(value):
					return false
				if value is Vector3 and not (value as Vector3).is_finite():
					return false
	return (
		LEGACY_MOTION_LIBRARY_SHA256.is_empty()
		or _legacy_motion_library_signature(library) == LEGACY_MOTION_LIBRARY_SHA256
	)


func _legacy_motion_library_signature(library: AnimationLibrary) -> String:
	if library == null:
		return ""
	var contract := []
	for clip_name in PILOT_MOTION_CLIPS:
		contract.append(clip_name)
		contract.append(_legacy_animation_contract(library.get_animation(clip_name)))
	var hashing := HashingContext.new()
	if hashing.start(HashingContext.HASH_SHA256) != OK:
		return ""
	hashing.update(var_to_bytes([&"legacy_pilot_motion_v1", contract]))
	return hashing.finish().hex_encode()


func _legacy_animation_contract(animation: Animation) -> Array:
	var contract := []
	if animation == null:
		return contract
	contract.append(animation.length)
	contract.append(animation.loop_mode)
	contract.append(animation.step)
	contract.append(animation.get_track_count())
	for track_index in animation.get_track_count():
		var track_type := animation.track_get_type(track_index)
		contract.append(track_type)
		contract.append(animation.track_get_path(track_index))
		contract.append(animation.track_is_imported(track_index))
		contract.append(animation.track_is_enabled(track_index))
		contract.append(animation.track_get_interpolation_type(track_index))
		contract.append(animation.track_get_interpolation_loop_wrap(track_index))
		contract.append(
			animation.value_track_get_update_mode(track_index)
			if track_type == Animation.TYPE_VALUE else -1
		)
		contract.append(animation.track_get_key_count(track_index))
		for key_index in animation.track_get_key_count(track_index):
			contract.append(animation.track_get_key_time(track_index, key_index))
			contract.append(animation.track_get_key_transition(track_index, key_index))
			contract.append(animation.track_get_key_value(track_index, key_index))
	return contract


## Compare every live field against the captured contract without rebuilding
## a temporary array on each motion-authority fence. Animation mutators do not
## all emit changed, so neither resource identity nor a dirty flag is sufficient.
func _legacy_animation_matches_contract(animation: Animation, contract: Array) -> bool:
	if animation == null or contract.size() < 4:
		return false
	var track_count := animation.get_track_count()
	if (
		animation.length != contract[0]
		or animation.loop_mode != contract[1]
		or animation.step != contract[2]
		or track_count != contract[3]
	):
		return false
	var cursor := 4
	for track_index in track_count:
		if cursor + 8 > contract.size():
			return false
		var track_type := animation.track_get_type(track_index)
		var key_count := animation.track_get_key_count(track_index)
		if (
			track_type != contract[cursor]
			or animation.track_get_path(track_index) != contract[cursor + 1]
			or animation.track_is_imported(track_index) != contract[cursor + 2]
			or animation.track_is_enabled(track_index) != contract[cursor + 3]
			or animation.track_get_interpolation_type(track_index) != contract[cursor + 4]
			or animation.track_get_interpolation_loop_wrap(track_index) != contract[cursor + 5]
			or (
				animation.value_track_get_update_mode(track_index)
				if track_type == Animation.TYPE_VALUE else -1
			) != contract[cursor + 6]
			or key_count != contract[cursor + 7]
		):
			return false
		cursor += 8
		if cursor + key_count * 3 > contract.size():
			return false
		for key_index in key_count:
			if (
				animation.track_get_key_time(track_index, key_index) != contract[cursor]
				or animation.track_get_key_transition(track_index, key_index) != contract[cursor + 1]
				or animation.track_get_key_value(track_index, key_index) != contract[cursor + 2]
			):
				return false
			cursor += 3
	return cursor == contract.size()


func _legacy_motion_library_is_trusted() -> bool:
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
		or _legacy_motion_animation_player.get_parent() != self
		or _legacy_motion_library_backup == null
		or not is_instance_valid(_legacy_motion_library_backup)
		or _legacy_motion_animation_player.root_node
			!= _legacy_motion_player_contract.get("root_node", NodePath("__missing__"))
		or _legacy_motion_animation_player.root_motion_track
			!= _legacy_motion_player_contract.get(
				"root_motion_track", NodePath("__missing__")
			)
		or _legacy_motion_animation_player.root_motion_local
			!= bool(_legacy_motion_player_contract.get("root_motion_local", false))
		or _legacy_motion_animation_player.deterministic
			!= bool(_legacy_motion_player_contract.get("deterministic", false))
		or _legacy_motion_animation_player.callback_mode_method
			!= int(_legacy_motion_player_contract.get("callback_method", -1))
		or _legacy_motion_animation_player.callback_mode_discrete
			!= int(_legacy_motion_player_contract.get("callback_discrete", -1))
		or _legacy_motion_animation_player.callback_mode_process
			!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		or _legacy_motion_animation_player.process_mode
			!= int(_legacy_motion_player_contract.get("process_mode", -1))
		or (
			_legacy_motion_animation_player.get_script().get_instance_id()
			if _legacy_motion_animation_player.get_script() != null else 0
		) != int(_legacy_motion_player_contract.get("script_id", -1))
	):
		return false
	var library := _legacy_motion_animation_player.get_animation_library(&"")
	if (
		library == null
		or library != _legacy_motion_library_backup
		or library.get_instance_id() != _legacy_motion_library_id
		or library.get_animation_list().size() != PILOT_MOTION_CLIPS.size()
	):
		return false
	for clip_name in PILOT_MOTION_CLIPS:
		var animation := library.get_animation(clip_name)
		if (
			animation == null
			or animation.get_instance_id()
				!= int(_legacy_motion_animation_ids.get(clip_name, 0))
			or not _legacy_animation_matches_contract(
				animation, _legacy_motion_animation_contract.get(clip_name, [])
			)
		):
			return false
	for required_path in _legacy_motion_node_contract:
		var node := get_node_or_null(required_path) as Node3D
		if (
			node == null
			or node.get_instance_id()
				!= int(_legacy_motion_node_contract.get(required_path, 0))
		):
			return false
	return true


func _restore_legacy_motion_library() -> bool:
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
		or _legacy_motion_animation_contract.size() != PILOT_MOTION_CLIPS.size()
	):
		return false
	var restored_library := AnimationLibrary.new()
	for clip_name in PILOT_MOTION_CLIPS:
		var source_animation := (
			_legacy_motion_pristine_library.get_animation(clip_name)
			if _legacy_motion_pristine_library != null
			and is_instance_valid(_legacy_motion_pristine_library)
			else null
		)
		if (
			source_animation == null
			or _legacy_animation_contract(source_animation)
				!= _legacy_motion_animation_contract.get(clip_name, [])
		):
			return false
		restored_library.add_animation(clip_name, source_animation.duplicate(true))
	_legacy_motion_animation_player.stop()
	_legacy_motion_animation_player.active = false
	if int(_legacy_motion_player_contract.get("script_id", 0)) == 0:
		_legacy_motion_animation_player.set_script(null)
	for library_name in _legacy_motion_animation_player.get_animation_library_list():
		_legacy_motion_animation_player.remove_animation_library(library_name)
	_legacy_motion_animation_player.add_animation_library(&"", restored_library)
	_legacy_motion_library_backup = restored_library
	_legacy_motion_library_id = restored_library.get_instance_id()
	_legacy_motion_animation_ids.clear()
	for clip_name in PILOT_MOTION_CLIPS:
		var restored_animation := restored_library.get_animation(clip_name)
		_legacy_motion_animation_ids[clip_name] = restored_animation.get_instance_id()
	return _legacy_motion_library_is_trusted()


func _live_imported_animation_player() -> AnimationPlayer:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return null
	var candidate: Variant = _pilot_presentation.get_animation_player()
	return (
		candidate as AnimationPlayer
		if candidate is AnimationPlayer and is_instance_valid(candidate)
		else null
	)


func _set_imported_presentation_visible(visible_value: bool) -> void:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return
	_pilot_presentation.visible = visible_value
	var imported_root: Variant = _pilot_presentation.get_visual_root()
	if imported_root is Node3D and is_instance_valid(imported_root):
		(imported_root as Node3D).visible = visible_value
		for candidate in (imported_root as Node3D).find_children(
			"*", "MeshInstance3D", true, false
		):
			(candidate as MeshInstance3D).visible = visible_value


func _quarantine_rejected_presentation_authority() -> void:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return
	_pilot_presentation.process_mode = Node.PROCESS_MODE_DISABLED
	for candidate in _pilot_presentation.find_children("*", "", true, false):
		candidate.process_mode = Node.PROCESS_MODE_DISABLED
		if candidate is Camera3D:
			var camera := candidate as Camera3D
			camera.current = false
			camera.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is Area3D:
			var area := candidate as Area3D
			area.monitoring = false
			area.monitorable = false
			area.collision_layer = 0
			area.collision_mask = 0
			area.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is CollisionObject3D:
			var collision_object := candidate as CollisionObject3D
			collision_object.collision_layer = 0
			collision_object.collision_mask = 0
			collision_object.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is CollisionShape3D:
			(candidate as CollisionShape3D).disabled = true
		elif candidate is AudioStreamPlayer3D:
			var audio := candidate as AudioStreamPlayer3D
			audio.stop()
			audio.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is NavigationRegion3D:
			(candidate as NavigationRegion3D).enabled = false
			candidate.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is NavigationAgent3D:
			candidate.process_mode = Node.PROCESS_MODE_DISABLED
		elif candidate is AudioListener3D:
			(candidate as AudioListener3D).clear_current()
		elif candidate is RayCast3D:
			(candidate as RayCast3D).enabled = false
		elif candidate is ShapeCast3D:
			(candidate as ShapeCast3D).enabled = false
		elif candidate is AudioStreamPlayer:
			(candidate as AudioStreamPlayer).stop()
	# Hiding a visual root is not an authority boundary: future engine node types
	# could still listen, cast, play, or process. A rejected imported subtree is
	# therefore retired as a queued-free detached graph. Re-entry is not attempted
	# after immutable-contract rejection; the trusted fallback owns all subsequent
	# presentation until this Player instance is replaced.
	var parent := _pilot_presentation.get_parent()
	if parent != null:
		parent.remove_child(_pilot_presentation)
	_pilot_presentation.queue_free()
	_pilot_presentation = null


func _set_fallback_presentation_visible(visible_value: bool) -> void:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return
	var refined_core := _body_pivot.get_node_or_null("RefinedPilotCore") as Node3D
	if refined_core != null:
		refined_core.visible = visible_value
	# The scene-authored blockout meshes remain stable rig parents. Every generated
	# recovery mesh (including arms and legs parented to those pivots) is visible in
	# fallback mode, and every non-generated blockout mesh remains hidden.
	for candidate in _body_pivot.find_children("*", "MeshInstance3D", true, false):
		var mesh := candidate as MeshInstance3D
		if (
			_pilot_presentation != null
			and is_instance_valid(_pilot_presentation)
			and _pilot_presentation.is_ancestor_of(mesh)
		):
			continue
		mesh.visible = visible_value and bool(mesh.get_meta(&"pilot_generated", false))


func _fallback_render_hierarchy_is_inert() -> bool:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return false
	for candidate in _body_pivot.find_children("*", "MeshInstance3D", true, false):
		var mesh := candidate as MeshInstance3D
		if (
			_pilot_presentation != null
			and is_instance_valid(_pilot_presentation)
			and _pilot_presentation.is_ancestor_of(mesh)
		):
			continue
		if mesh.visible:
			return false
	var refined_core := _body_pivot.get_node_or_null("RefinedPilotCore") as Node3D
	return refined_core == null or not refined_core.visible


func _fallback_render_hierarchy_is_exclusive() -> bool:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return false
	var refined_core := _body_pivot.get_node_or_null("RefinedPilotCore") as Node3D
	if refined_core == null or not refined_core.visible:
		return false
	var generated_count := 0
	for candidate in _body_pivot.find_children("*", "MeshInstance3D", true, false):
		var mesh := candidate as MeshInstance3D
		if (
			_pilot_presentation != null
			and is_instance_valid(_pilot_presentation)
			and _pilot_presentation.is_ancestor_of(mesh)
		):
			if mesh.visible:
				return false
			continue
		var generated := bool(mesh.get_meta(&"pilot_generated", false))
		if generated:
			generated_count += 1
		if mesh.visible != generated:
			return false
	return generated_count > 0


func _motion_animation_player_roster_is_exact() -> bool:
	var expected_imported := _live_imported_animation_player()
	var expected_legacy: AnimationPlayer = (
		_legacy_motion_animation_player
		if _legacy_motion_animation_player != null
		and is_instance_valid(_legacy_motion_animation_player)
		else null
	)
	var live_mixers: Array[AnimationMixer] = []
	for candidate in find_children("*", "AnimationMixer", true, false):
		var mixer := candidate as AnimationMixer
		if mixer != null:
			live_mixers.append(mixer)
	if expected_imported == null:
		return (
			expected_legacy != null
			and live_mixers.size() == 1
			and live_mixers[0] == expected_legacy
		)
	return (
		expected_legacy != null
		and live_mixers.size() == 2
		and live_mixers.has(expected_legacy)
		and live_mixers.has(expected_imported)
	)


func _quarantine_unexpected_animation_players() -> void:
	var expected_imported := _live_imported_animation_player()
	for candidate in find_children("*", "AnimationMixer", true, false):
		var mixer := candidate as AnimationMixer
		if mixer == _legacy_motion_animation_player or mixer == expected_imported:
			continue
		_motion_authority_contaminated = true
		mixer.active = false
		if mixer is AnimationPlayer:
			(mixer as AnimationPlayer).stop()
		var parent := mixer.get_parent()
		if parent != null:
			parent.remove_child(mixer)
		mixer.queue_free()


func _restore_contaminated_legacy_driver() -> bool:
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
	):
		return false
	if _legacy_motion_library_is_trusted():
		return true
	_motion_authority_contaminated = true
	_legacy_motion_animation_player.stop()
	_legacy_motion_animation_player.active = false
	_legacy_motion_animation_player.root_node = _legacy_motion_player_contract.get(
		"root_node", NodePath("..")
	)
	_legacy_motion_animation_player.root_motion_track = _legacy_motion_player_contract.get(
		"root_motion_track", NodePath()
	)
	_legacy_motion_animation_player.root_motion_local = bool(
		_legacy_motion_player_contract.get("root_motion_local", false)
	)
	_legacy_motion_animation_player.deterministic = bool(
		_legacy_motion_player_contract.get("deterministic", true)
	)
	_legacy_motion_animation_player.callback_mode_method = int(
		_legacy_motion_player_contract.get("callback_method", 0)
	)
	_legacy_motion_animation_player.callback_mode_discrete = int(
		_legacy_motion_player_contract.get("callback_discrete", 2)
	)
	_legacy_motion_animation_player.callback_mode_process = (
		AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	)
	_legacy_motion_animation_player.process_mode = int(
		_legacy_motion_player_contract.get("process_mode", Node.PROCESS_MODE_INHERIT)
	)
	return _restore_legacy_motion_library()


func _repair_pilot_mount_contract() -> bool:
	if (
		_visual_root == null
		or not is_instance_valid(_visual_root)
		or _body_pivot == null
		or not is_instance_valid(_body_pivot)
	):
		return false
	if _visual_root.get_parent() != self:
		_visual_root.reparent(self, false)
	_visual_root.top_level = false
	_visual_root.transform = Transform3D.IDENTITY
	if _body_pivot.get_parent() != _visual_root:
		_body_pivot.reparent(_visual_root, false)
	_body_pivot.top_level = false
	_body_pivot.position = Vector3.ZERO
	_body_pivot.scale = Vector3.ONE
	if not is_finite(_target_body_yaw):
		_target_body_yaw = 0.0
	_apply_body_facing_rotation()
	if _pilot_presentation != null and is_instance_valid(_pilot_presentation):
		if (
			_pilot_presentation.get_parent() != null
			and _pilot_presentation.get_parent() != _body_pivot
		):
			_pilot_presentation.reparent(_body_pivot, false)
		elif _pilot_presentation.get_parent() == null:
			return false
		_pilot_presentation.top_level = false
		_pilot_presentation.transform = Transform3D.IDENTITY
	return _imported_mount_contract_is_live()


func _imported_mount_contract_is_live() -> bool:
	if (
		_visual_root == null
		or not is_instance_valid(_visual_root)
		or _visual_root.get_parent() != self
		or _visual_root.top_level
		or not _visual_root.transform.is_equal_approx(Transform3D.IDENTITY)
		or _body_pivot == null
		or not is_instance_valid(_body_pivot)
		or _body_pivot.get_parent() != _visual_root
		or _body_pivot.top_level
		or not _body_pivot.position.is_zero_approx()
		or not _body_pivot.scale.is_equal_approx(Vector3.ONE)
		or not _body_pivot.rotation.is_finite()
		or not is_zero_approx(_body_pivot.rotation.x)
		or not is_zero_approx(_body_pivot.rotation.z)
		or _pilot_presentation == null
		or not is_instance_valid(_pilot_presentation)
		or _pilot_presentation.get_parent() != _body_pivot
		or _pilot_presentation.top_level
		or not _pilot_presentation.transform.is_equal_approx(Transform3D.IDENTITY)
	):
		return false
	return true


func _imported_motion_authority_is_healthy() -> bool:
	if _imported_presentation_rejected or not _imported_mount_contract_is_live():
		return false
	var expected_player := _live_imported_animation_player()
	var imported_root: Variant = _pilot_presentation.get_visual_root()
	var imported_parts := get_pilot_visual_parts()
	if (
		expected_player == null
		or _motion_animation_player != expected_player
		or expected_player.get_parent() == null
		or not _pilot_presentation.is_ancestor_of(expected_player)
		or not _pilot_presentation.visible
		or not (imported_root is Node3D)
		or not is_instance_valid(imported_root)
		or not (imported_root as Node3D).visible
		or (imported_root as Node3D).top_level
		or not (imported_root as Node3D).transform.is_equal_approx(Transform3D.IDENTITY)
		or imported_parts.size() != 2
		or not imported_parts.all(
			func(part: MeshInstance3D) -> bool: return is_instance_valid(part) and part.visible
		)
		or not _fallback_render_hierarchy_is_inert()
		or not expected_player.active
		or expected_player.callback_mode_process
			!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		or not _motion_animation_player_roster_is_exact()
		or not _legacy_motion_library_is_trusted()
		or _legacy_motion_animation_player.active
		or _legacy_motion_animation_player.is_playing()
	):
		return false
	return true


func _select_imported_motion_authority(run_full_audit: bool = false) -> bool:
	if _imported_presentation_rejected or not _imported_mount_contract_is_live():
		return false
	_set_imported_presentation_visible(true)
	var expected_player := _live_imported_animation_player()
	if expected_player == null:
		return false
	if run_full_audit:
		# The presentation captured its contract from a fresh load earlier in this
		# same ready pass, and that capture already hashed the source GLB and signed
		# every resource. Audit the whole contract against it through the guarded
		# live path instead of hashing all of it a second time during startup.
		var audit := _pilot_presentation.get_asset_audit_report(false)
		if not bool(audit.get("valid", false)):
			_imported_presentation_rejected = true
			return false
	_set_fallback_presentation_visible(false)
	_set_imported_presentation_visible(true)
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
	):
		return false
	_legacy_motion_animation_player.stop()
	_legacy_motion_animation_player.active = false
	expected_player.callback_mode_process = (
		AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	)
	expected_player.active = true
	_motion_animation_player = expected_player
	_using_imported_pilot_presentation = true
	_apply_body_facing_rotation()
	_capture_imported_skeleton_pose_contract()
	return _repair_cached_motion_state(true)


func _select_fallback_motion_authority() -> bool:
	_using_imported_pilot_presentation = false
	_apply_body_facing_rotation()
	_imported_presentation_rejected = true
	var imported_player := _live_imported_animation_player()
	if imported_player != null:
		imported_player.stop()
		imported_player.active = false
	_set_imported_presentation_visible(false)
	_quarantine_rejected_presentation_authority()
	_refine_pilot_presentation()
	_set_fallback_presentation_visible(true)
	_quarantine_unexpected_animation_players()
	# The visible body just changed rig. The first-person eye is measured off
	# whichever rig is live, so it is re-measured here rather than left holding
	# the retired suit's proportions.
	_measure_eye_pivot()
	if (
		_legacy_motion_animation_player == null
		or not is_instance_valid(_legacy_motion_animation_player)
	):
		_motion_animation_player = null
		_motion_authority_contaminated = true
		return false
	if not _restore_contaminated_legacy_driver():
		_motion_animation_player = null
		_motion_authority_contaminated = true
		return false
	_legacy_motion_animation_player.callback_mode_process = (
		AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	)
	_legacy_motion_animation_player.callback_mode_discrete = (
		AnimationMixer.ANIMATION_CALLBACK_MODE_DISCRETE_FORCE_CONTINUOUS
	)
	_legacy_motion_animation_player.active = true
	_motion_animation_player = _legacy_motion_animation_player
	return _repair_cached_motion_state(true)


func _imported_motion_authority_needs_no_repair() -> bool:
	# The complete read-only health check already checks the live mount. Keep
	# exact setter comparisons in the same synchronous fence without traversing
	# that mount twice; no repair, sample or callback can intervene here.
	return (
		_using_imported_pilot_presentation
		and _imported_motion_authority_is_healthy()
		and is_finite(_target_body_yaw)
		and _visual_root.transform == Transform3D.IDENTITY
		and _body_pivot.position == Vector3.ZERO
		and _body_pivot.scale == Vector3.ONE
		and _body_pivot.rotation == Vector3(0.0, _get_body_pivot_target_yaw(), 0.0)
		and _pilot_presentation.transform == Transform3D.IDENTITY
	)


func _ensure_motion_authority(run_integrity_probe: bool = false) -> bool:
	if _ensuring_motion_authority:
		return _motion_animation_player != null and is_instance_valid(_motion_animation_player)
	# The verified contract is still standing: nothing watched has signalled a
	# change and every unsignalled state compares exact. The bounded integrity
	# probe always takes the complete path below.
	if not run_integrity_probe and _authority_fence_holds():
		return true
	_ensuring_motion_authority = true
	# A healthy imported driver needs no writes. Recheck its complete authority
	# contract, but avoid stop()/mount setters and a second legacy audit when all
	# state those setters would restore is already exact.
	if _imported_motion_authority_needs_no_repair():
		var imported_healthy := true
		if run_integrity_probe:
			imported_healthy = _pilot_presentation.probe_live_integrity()
			if not imported_healthy:
				_imported_presentation_rejected = true
				imported_healthy = _select_fallback_motion_authority()
		if imported_healthy and _using_imported_pilot_presentation:
			_arm_authority_fence()
		_ensuring_motion_authority = false
		return imported_healthy
	_authority_fence_clean = false
	_repair_pilot_mount_contract()
	_quarantine_unexpected_animation_players()
	var healthy := false
	if _using_imported_pilot_presentation:
		var expected_imported := _live_imported_animation_player()
		_set_fallback_presentation_visible(false)
		_restore_contaminated_legacy_driver()
		if (
			_legacy_motion_animation_player != null
			and is_instance_valid(_legacy_motion_animation_player)
		):
			_legacy_motion_animation_player.stop()
			_legacy_motion_animation_player.active = false
		# AnimationPlayer.stop() can synchronously sample the stopped clip at zero.
		# Reassert Player-owned mount/facing state after the legacy driver is inert.
		_repair_pilot_mount_contract()
		if expected_imported != null:
			_motion_animation_player = expected_imported
		if (
			expected_imported != null
			and _motion_animation_player != expected_imported
			and not _imported_presentation_rejected
		):
			if (
				_legacy_motion_animation_player != null
				and is_instance_valid(_legacy_motion_animation_player)
			):
				_legacy_motion_animation_player.stop()
				_legacy_motion_animation_player.active = false
			_motion_animation_player = expected_imported
		if (
			expected_imported != null
			and (
				not expected_imported.active
				or expected_imported.callback_mode_process
					!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			)
		):
			expected_imported.stop()
			expected_imported.callback_mode_process = (
				AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			)
			expected_imported.active = true
		healthy = _imported_motion_authority_is_healthy()
		if healthy and run_integrity_probe:
			var asset_audit := _pilot_presentation.get_asset_audit_report(false)
			healthy = bool(asset_audit.get("valid", false))
			if not healthy:
				_imported_presentation_rejected = true
		if not healthy:
			healthy = _select_fallback_motion_authority()
	else:
		var imported_player := _live_imported_animation_player()
		_set_imported_presentation_visible(false)
		_quarantine_rejected_presentation_authority()
		_set_fallback_presentation_visible(true)
		var fallback_is_exclusive := (
			_motion_animation_player == _legacy_motion_animation_player
			and _legacy_motion_library_is_trusted()
			and _motion_animation_player_roster_is_exact()
			and _fallback_render_hierarchy_is_exclusive()
			and (
				imported_player == null
				or (not imported_player.active and not imported_player.is_playing())
			)
		)
		if not fallback_is_exclusive:
			healthy = _select_fallback_motion_authority()
		else:
			healthy = true
	_ensuring_motion_authority = false
	return healthy


## True while the last complete authority verification still stands. Resource
## content, hierarchy and fallback visibility are covered by the change signals
## bound in `_rebind_authority_watches()`; driver, mount and sampling state have
## no signal and are compared exactly here on every call. Anything else returns
## false and sends the caller through the complete verify-and-repair path.
func _authority_fence_holds() -> bool:
	if (
		not _authority_fence_clean
		or not _using_imported_pilot_presentation
		or _imported_presentation_rejected
	):
		return false
	var presentation := _pilot_presentation
	var imported := _fence_imported_player
	var imported_root := _fence_imported_root
	var legacy := _legacy_motion_animation_player
	if (
		not is_instance_valid(presentation)
		or not is_instance_valid(imported)
		or not is_instance_valid(imported_root)
		or not is_instance_valid(legacy)
		or not is_instance_valid(_visual_root)
		or not is_instance_valid(_body_pivot)
		or _fence_imported_parts.size() != 2
		or not is_instance_valid(_fence_imported_parts[0])
		or not is_instance_valid(_fence_imported_parts[1])
		or not is_finite(_target_body_yaw)
	):
		return false
	var legacy_script: Variant = legacy.get_script()
	return (
		# Player-owned mount and facing, exact.
		_visual_root.get_parent() == self
		and not _visual_root.top_level
		and _visual_root.transform == Transform3D.IDENTITY
		and _body_pivot.get_parent() == _visual_root
		and not _body_pivot.top_level
		and _body_pivot.position == Vector3.ZERO
		and _body_pivot.scale == Vector3.ONE
		and _body_pivot.rotation == Vector3(0.0, _get_body_pivot_target_yaw(), 0.0)
		and presentation.get_parent() == _body_pivot
		and not presentation.top_level
		and presentation.transform == Transform3D.IDENTITY
		and presentation.visible
		# The single imported driver and its visible suit.
		and presentation.get_animation_player() == imported
		and presentation.get_visual_root() == imported_root
		and _motion_animation_player == imported
		and imported.active
		and imported.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		and imported_root.visible
		and not imported_root.top_level
		and imported_root.transform.is_equal_approx(Transform3D.IDENTITY)
		and _fence_imported_parts[0].visible
		and _fence_imported_parts[1].visible
		# The inert legacy recovery driver and its sampling contract.
		and legacy.get_parent() == self
		and not legacy.active
		and not legacy.is_playing()
		and legacy.root_node == _fence_legacy_root_node
		and legacy.root_motion_track == _fence_legacy_root_motion_track
		and legacy.root_motion_local == _fence_legacy_root_motion_local
		and legacy.deterministic == _fence_legacy_deterministic
		and legacy.callback_mode_method == _fence_legacy_callback_method
		and legacy.callback_mode_discrete == _fence_legacy_callback_discrete
		and legacy.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		and legacy.process_mode == _fence_legacy_process_mode
		and (
			(legacy_script as Object).get_instance_id() if legacy_script != null else 0
		) == _fence_legacy_script_id
		and _legacy_motion_library_id == _authority_watch_library_id
	)


## Called only directly after `_imported_motion_authority_needs_no_repair()` has
## verified the complete contract.
func _arm_authority_fence() -> void:
	if _authority_watch_stale or _legacy_motion_library_id != _authority_watch_library_id:
		_rebind_authority_watches()
	_authority_fence_clean = not _authority_watch_stale


func _invalidate_authority_fence() -> void:
	_authority_fence_clean = false


func _invalidate_authority_watches() -> void:
	_authority_fence_clean = false
	_authority_watch_stale = true


func _watch_authority_signal(source: Object, signal_name: StringName, handler: Callable) -> void:
	if source == null or not source.has_signal(signal_name):
		return
	if not source.is_connected(signal_name, handler):
		source.connect(signal_name, handler)
	_authority_watch_connections.append([source.get_instance_id(), signal_name, handler])


func _release_authority_watches() -> void:
	for watch: Array in _authority_watch_connections:
		var source := instance_from_id(int(watch[0]))
		if source != null and source.is_connected(watch[1], watch[2]):
			source.disconnect(watch[1], watch[2])
	_authority_watch_connections.clear()
	_authority_watch_stale = true
	_authority_fence_clean = false


## Binds every change signal the fence fast path relies on, for exactly the
## hierarchy and resources that were just verified. Any later hierarchy or
## library-roster signal marks the watch set stale, so it is rebuilt against the
## next verified state before the fast path is trusted again.
func _rebind_authority_watches() -> void:
	_release_authority_watches()
	var legacy := _legacy_motion_animation_player
	var library := _legacy_motion_library_backup
	var imported := _live_imported_animation_player()
	var imported_root: Variant = (
		_pilot_presentation.get_visual_root()
		if _pilot_presentation != null and is_instance_valid(_pilot_presentation) else null
	)
	if (
		legacy == null
		or not is_instance_valid(legacy)
		or library == null
		or not is_instance_valid(library)
		or imported == null
		or not (imported_root is Node3D)
		or not is_instance_valid(imported_root)
		or not is_instance_valid(_body_pivot)
	):
		return
	var changed := _invalidate_authority_fence
	var restructured := _invalidate_authority_watches
	# Hierarchy: a node entering or leaving anywhere under this Player.
	var restructured_child := restructured.unbind(1)
	_watch_authority_signal(self, &"child_entered_tree", restructured_child)
	_watch_authority_signal(self, &"child_exiting_tree", restructured_child)
	for node in find_children("*", "", true, false):
		_watch_authority_signal(node, &"child_entered_tree", restructured_child)
		_watch_authority_signal(node, &"child_exiting_tree", restructured_child)
	# Fallback render hierarchy: every mesh the imported suit must keep hidden.
	for candidate in _body_pivot.find_children("*", "MeshInstance3D", true, false):
		if not _pilot_presentation.is_ancestor_of(candidate):
			_watch_authority_signal(candidate, &"visibility_changed", changed)
	var refined_core := _body_pivot.get_node_or_null("RefinedPilotCore")
	if refined_core != null:
		_watch_authority_signal(refined_core, &"visibility_changed", changed)
	# Legacy recovery library, its clip roster and each clip's content.
	_watch_authority_signal(legacy, &"animation_list_changed", restructured)
	_watch_authority_signal(legacy, &"animation_libraries_updated", restructured)
	_watch_authority_signal(legacy, &"script_changed", changed)
	_watch_authority_signal(library, &"animation_added", restructured_child)
	_watch_authority_signal(library, &"animation_removed", restructured_child)
	_watch_authority_signal(library, &"animation_renamed", restructured.unbind(2))
	_watch_authority_signal(library, &"changed", changed)
	for clip_name in PILOT_MOTION_CLIPS:
		_watch_authority_signal(library.get_animation(clip_name), &"changed", changed)
	_fence_imported_player = imported
	_fence_imported_root = imported_root as Node3D
	_fence_imported_parts = get_pilot_visual_parts()
	_fence_legacy_root_node = _legacy_motion_player_contract.get(
		"root_node", NodePath("__missing__")
	)
	_fence_legacy_root_motion_track = _legacy_motion_player_contract.get(
		"root_motion_track", NodePath("__missing__")
	)
	_fence_legacy_root_motion_local = bool(
		_legacy_motion_player_contract.get("root_motion_local", false)
	)
	_fence_legacy_deterministic = bool(_legacy_motion_player_contract.get("deterministic", false))
	_fence_legacy_callback_method = int(_legacy_motion_player_contract.get("callback_method", -1))
	_fence_legacy_callback_discrete = int(
		_legacy_motion_player_contract.get("callback_discrete", -1)
	)
	_fence_legacy_process_mode = int(_legacy_motion_player_contract.get("process_mode", -1))
	_fence_legacy_script_id = int(_legacy_motion_player_contract.get("script_id", -1))
	_authority_watch_library_id = _legacy_motion_library_id
	_authority_watch_stale = false


func _advance_pilot_integrity_probe(delta: float) -> bool:
	if not is_finite(delta) or delta <= 0.0:
		return false
	_pilot_integrity_probe_elapsed += delta
	if _pilot_integrity_probe_elapsed < PILOT_INTEGRITY_PROBE_INTERVAL:
		return false
	_pilot_integrity_probe_elapsed = fmod(
		_pilot_integrity_probe_elapsed,
		PILOT_INTEGRITY_PROBE_INTERVAL
	)
	return true


func _motion_driver_matches_cached_state() -> bool:
	var player := _motion_animation_player
	if player == null or not is_instance_valid(player) or not player.active:
		return false
	if (
		player.callback_mode_process
		!= AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		or not is_finite(_motion_playback_rate)
		or _motion_playback_rate <= 0.0
		or not is_finite(player.speed_scale)
		or not is_equal_approx(player.speed_scale, _motion_playback_rate)
	):
		return false
	if _motion_state.is_empty():
		return true
	if not player.has_animation(_motion_state) or player.assigned_animation != _motion_state:
		return false
	if player.is_playing():
		return true
	var clip := player.get_animation(_motion_state)
	return (
		clip != null
		and clip.loop_mode == Animation.LOOP_NONE
		and player.current_animation_position >= clip.length - 0.002
	)


func _repair_cached_motion_state(sample_immediately: bool) -> bool:
	var player := _motion_animation_player
	if player == null or not is_instance_valid(player):
		return false
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.active = true
	if not is_finite(_motion_playback_rate) or _motion_playback_rate <= 0.0:
		return false
	player.speed_scale = _motion_playback_rate
	if _motion_state.is_empty():
		return true
	if not player.has_animation(_motion_state):
		return false
	var clip := player.get_animation(_motion_state)
	var completed_one_shot := (
		player.assigned_animation == _motion_state
		and not player.is_playing()
		and clip != null
		and clip.loop_mode == Animation.LOOP_NONE
		and player.current_animation_position >= clip.length - 0.002
	)
	if player.assigned_animation != _motion_state or (
		not player.is_playing() and not completed_one_shot
	):
		player.play(_motion_state, 0.0)
	if sample_immediately:
		if _using_imported_pilot_presentation:
			_restore_imported_skeleton_pose_contract()
		# Godot can optimize away a sample at the already-cached position. Sample a
		# distinct bounded point first, then the exact cached point, so the accepted
		# driver overwrites every last visible write from quarantined authorities.
		var cached_position := player.current_animation_position
		var alternate_position := (
			minf(clip.length, cached_position + 0.001)
			if cached_position < clip.length else maxf(0.0, cached_position - 0.001)
		)
		player.seek(alternate_position, true, true)
		player.seek(cached_position, true, true)
	return _motion_driver_matches_cached_state()


func _capture_imported_skeleton_pose_contract() -> void:
	if not _imported_skeleton_pose_contract.is_empty():
		return
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return
	var skeleton: Variant = _pilot_presentation.get_skeleton()
	if not (skeleton is Skeleton3D) or not is_instance_valid(skeleton):
		return
	for bone_index in (skeleton as Skeleton3D).get_bone_count():
		_imported_skeleton_pose_contract.append({
			"position": (skeleton as Skeleton3D).get_bone_pose_position(bone_index),
			"rotation": (skeleton as Skeleton3D).get_bone_pose_rotation(bone_index),
			"scale": (skeleton as Skeleton3D).get_bone_pose_scale(bone_index),
		})


func _restore_imported_skeleton_pose_contract() -> bool:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return false
	var skeleton: Variant = _pilot_presentation.get_skeleton()
	if (
		not (skeleton is Skeleton3D)
		or not is_instance_valid(skeleton)
		or (skeleton as Skeleton3D).get_bone_count()
			!= _imported_skeleton_pose_contract.size()
	):
		return false
	for bone_index in _imported_skeleton_pose_contract.size():
		var pose := _imported_skeleton_pose_contract[bone_index]
		(skeleton as Skeleton3D).set_bone_pose_position(bone_index, pose.position)
		(skeleton as Skeleton3D).set_bone_pose_rotation(bone_index, pose.rotation)
		(skeleton as Skeleton3D).set_bone_pose_scale(bone_index, pose.scale)
	return true


func _fallback_motion_authority_is_healthy() -> bool:
	return (
		_imported_presentation_rejected
		and not _using_imported_pilot_presentation
		and _pilot_presentation == null
		and _legacy_motion_animation_player != null
		and is_instance_valid(_legacy_motion_animation_player)
		and _motion_animation_player == _legacy_motion_animation_player
		and _legacy_motion_library_is_trusted()
		and _motion_animation_player_roster_is_exact()
		and _fallback_render_hierarchy_is_exclusive()
		and _motion_driver_matches_cached_state()
	)


## Explicit integrity fence for lifecycle code, test tooling, and unusual hosts
## that manually sample this controller instead of letting physics advance the
## bounded 0.2-second automatic integrity probe.
func validate_pilot_motion_authority() -> bool:
	_pilot_integrity_probe_elapsed = 0.0
	# The public fence never trusts a standing verification: re-verify the whole
	# Player contract and have the presentation re-run its complete live audit.
	_authority_fence_clean = false
	if _pilot_presentation != null and is_instance_valid(_pilot_presentation):
		_pilot_presentation.request_complete_live_probe()
	if not _ensure_motion_authority(true):
		return false
	if not _repair_cached_motion_state(true):
		return false
	if not _using_imported_pilot_presentation:
		return _fallback_motion_authority_is_healthy()
	if not _imported_motion_authority_is_healthy():
		return false
	var asset_audit := _pilot_presentation.get_asset_audit_report()
	return bool(asset_audit.get("valid", false)) and _motion_driver_matches_cached_state()


## Replaces the deliberately simple scene blockout with a smoother articulated
## shipyard pressure-suit silhouette. The original animation pivots remain the
## rig, so locomotion and the live cockpit pose continue to share one body.
func _refine_pilot_presentation() -> void:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return
	if _body_pivot.has_node("RefinedPilotCore"):
		return
	for child in _body_pivot.find_children("*", "MeshInstance3D", true, false):
		(child as MeshInstance3D).visible = false

	_pilot_materials = _pilot_fallback_presentation_builder.create_materials()
	_pilot_fallback_presentation_builder.build(
		_body_pivot,
		_left_arm,
		_right_arm,
		_left_leg,
		_right_leg
	)


func _activate_skinned_pilot_presentation() -> void:
	_motion_animation_player = null
	_using_imported_pilot_presentation = false
	# Rejection is terminal for this Player instance. A replacement subtree cannot
	# regain presentation or animation authority after an immutable-contract fault.
	if _imported_presentation_rejected:
		_select_fallback_motion_authority()
		return
	if _select_imported_motion_authority(true):
		return
	push_warning("Player rejected the Blender-skinned pilot presentation; using safe fallback")
	_select_fallback_motion_authority()


func _transformed_aabb(source: AABB, transform_value: Transform3D) -> AABB:
	var first_corner := transform_value * source.position
	var result := AABB(first_corner, Vector3.ZERO)
	for corner_index in range(1, 8):
		var corner := source.position + Vector3(
			source.size.x if (corner_index & 1) != 0 else 0.0,
			source.size.y if (corner_index & 2) != 0 else 0.0,
			source.size.z if (corner_index & 4) != 0 else 0.0
		)
		result = result.expand(transform_value * corner)
	return result


func _camera_relative_direction(input_vector: Vector2) -> Vector3:
	if input_vector.is_zero_approx():
		return Vector3.ZERO
	var movement_up := _get_movement_up_direction()
	var camera_forward := (-_camera_yaw.global_basis.z).slide(movement_up).normalized()
	if camera_forward.is_zero_approx():
		camera_forward = (-global_basis.z).slide(movement_up).normalized()
	var camera_right := camera_forward.cross(movement_up).normalized()
	# Preserve stick/action strength after the camera-relative rotation.
	return (camera_right * input_vector.x + camera_forward * -input_vector.y).limit_length(1.0)


func _update_horizontal_velocity(direction: Vector3, sprinting: bool, delta: float) -> void:
	var speed := sprint_speed if sprinting else walk_speed
	var movement_up := _get_movement_up_direction()
	var tangent_direction := direction.slide(movement_up).limit_length(1.0)
	var target_velocity := tangent_direction * speed
	var up_speed := velocity.dot(movement_up)
	var horizontal_velocity := velocity - movement_up * up_speed
	var accelerating := not direction.is_zero_approx()
	var acceleration := air_acceleration
	if is_on_floor():
		acceleration = ground_acceleration if accelerating else ground_deceleration
	horizontal_velocity = horizontal_velocity.move_toward(target_velocity, acceleration * delta)
	velocity = horizontal_velocity + movement_up * up_speed


## Mounts a low lip that `move_and_slide()` has just refused, and does nothing
## else. Called immediately after the slide with the pre-slide state, so the
## slide itself remains the only mover; this either accepts the slide's result or
## replaces it with a position the capsule could have reached by stepping.
##
## Every bound here exists to keep the assist from becoming a climbing tool:
## it only runs while walking on a floor with control enabled and no upward
## speed, only when the slide was actually stopped by a wall, only when the
## destination is a floor by this body's own `floor_max_angle` measured against
## its current up direction (ship-local while aboard a `MovingInteriorFrame`),
## only when the whole capsule fits there, and only for a net rise inside
## [constant STEP_UP_MAX_HEIGHT] that also buys real forward progress. A lip with
## nothing walkable on top of it — a rail, a hull, the edge of a void — fails
## every one of those and is left exactly as solid as it was.
func _resolve_step_up(
		pre_move_transform: Transform3D,
		pre_move_velocity: Vector3,
		delta: float
	) -> bool:
	if not _control_enabled or _embodiment_state != EmbodimentState.ON_FOOT:
		return false
	if not is_on_wall() or not is_on_floor():
		return false
	var movement_up := _get_movement_up_direction()
	if pre_move_velocity.dot(movement_up) > 0.01:
		return false
	var intended := pre_move_velocity.slide(movement_up) * delta
	var intended_distance := intended.length()
	# Wall contact consumes tangent velocity, so the next tick's acceleration
	# can request less than the minimum accepted landing advance. Use the
	# body's contact tolerance here; keep STEP_UP_MIN_ADVANCE for the landing.
	if intended_distance <= safe_margin:
		return false
	var achieved := (global_position - pre_move_transform.origin).slide(movement_up)
	if achieved.length() >= intended_distance - safe_margin:
		return false

	var landing := _probe_step_up_landing(pre_move_transform, intended, movement_up)
	if landing.is_empty():
		return false

	global_position = (landing["transform"] as Transform3D).origin
	# Keep the tangent speed the wall just consumed; the body is grounded again,
	# so the vertical component is re-established by gravity on the next tick.
	velocity = pre_move_velocity.slide(movement_up)
	return true


## Up-forward-down capsule probe. Returns the accepted landing transform, or an
## empty dictionary when any bound fails. Uses `test_move` throughout so nothing
## is committed until every bound has passed.
func _probe_step_up_landing(
		pre_move_transform: Transform3D,
		intended: Vector3,
		movement_up: Vector3
	) -> Dictionary:
	var collision := KinematicCollision3D.new()

	# Lift one clearance past the limit so a lip of exactly STEP_UP_MAX_HEIGHT is
	# probed with the capsule above it rather than tangent to it. The accepted
	# rise is still clamped to STEP_UP_MAX_HEIGHT below, so this widens nothing.
	var lifted := pre_move_transform
	var lift := movement_up * (STEP_UP_MAX_HEIGHT + STEP_UP_MIN_CLEARANCE)
	if test_move(pre_move_transform, lift, collision):
		var lift_travel := collision.get_travel()
		if lift_travel.length() <= STEP_UP_MIN_CLEARANCE:
			return {}
		lifted = pre_move_transform.translated(lift_travel)
	else:
		lifted = pre_move_transform.translated(lift)

	# One physics tick of walking is a fraction of the capsule radius, so probing
	# only that far would still leave the body hanging off the lip and the drop
	# would find the floor it started on. Reach at least far enough to put the
	# capsule axis over the new surface.
	var forward := intended.normalized() * maxf(intended.length(), _step_probe_reach)
	var advanced := lifted
	if test_move(lifted, forward, collision):
		var forward_travel := collision.get_travel()
		if forward_travel.length() <= STEP_UP_MIN_ADVANCE:
			return {}
		advanced = lifted.translated(forward_travel)
	else:
		advanced = lifted.translated(forward)

	# Never step out over a void: the probe has to find something to stand on.
	var drop := -movement_up * (STEP_UP_MAX_HEIGHT + STEP_UP_MIN_CLEARANCE * 2.0)
	if not test_move(advanced, drop, collision):
		return {}
	if collision.get_normal().dot(movement_up) < cos(floor_max_angle):
		return {}

	var landed := advanced.translated(collision.get_travel())
	var offset := landed.origin - pre_move_transform.origin
	var rise := offset.dot(movement_up)
	if rise <= 0.001 or rise > STEP_UP_MAX_HEIGHT + 0.001:
		return {}
	var advance := offset.slide(movement_up)
	if advance.length() < STEP_UP_MIN_ADVANCE or advance.dot(intended) <= 0.0:
		return {}
	if advance.length() > _step_probe_reach + STEP_UP_MIN_ADVANCE:
		return {}
	return {"transform": landed, "rise": rise, "advance": advance.length()}


func _resolve_step_probe_reach() -> float:
	if _player_collision == null or not is_instance_valid(_player_collision):
		return 0.40
	var capsule := _player_collision.shape as CapsuleShape3D
	if capsule == null:
		return 0.40
	return capsule.radius + STEP_UP_MIN_CLEARANCE


## Frozen, inspectable contract for the locomotion step-up assist. Reported from
## the live body rather than from duplicated nominal constants so a future
## capsule or floor-angle change cannot silently stale it.
func get_step_up_assist_audit() -> Dictionary:
	var audit := _get_step_up_bounds()
	audit["completed_motion"] = {} if _completed_motion_frame < 0 else {
		"frame": _completed_motion_frame, "start": _completed_motion_start,
		"end": _completed_motion_end, "step_up": _step_up_event.duplicate(true)}
	return audit


func _get_step_up_bounds() -> Dictionary:
	var capsule_radius := 0.0
	var capsule_height := 0.0
	if _player_collision != null and is_instance_valid(_player_collision):
		var capsule := _player_collision.shape as CapsuleShape3D
		if capsule != null:
			capsule_radius = capsule.radius
			capsule_height = capsule.height
	return {
		"max_step_height": STEP_UP_MAX_HEIGHT,
		"min_clearance": STEP_UP_MIN_CLEARANCE,
		"min_advance": STEP_UP_MIN_ADVANCE,
		"probe_reach": _step_probe_reach,
		"capsule_radius": capsule_radius,
		"capsule_height": capsule_height,
		"floor_max_angle_rad": floor_max_angle,
		"safe_margin": safe_margin,
		"movement_up": _get_movement_up_direction(),
		"requires_floor_contact": true,
		"requires_wall_contact": true,
		"requires_walkable_landing": true,
		"steps_into_void": false,
		# The capsule can only be placed where its lower sphere could have rolled.
		"within_capsule_radius": STEP_UP_MAX_HEIGHT <= capsule_radius,
	}


func _decelerate_horizontal_velocity(delta: float) -> void:
	var movement_up := _get_movement_up_direction()
	var up_speed := velocity.dot(movement_up)
	var horizontal_velocity := velocity - movement_up * up_speed
	var deceleration := ground_deceleration if is_on_floor() else air_acceleration
	horizontal_velocity = horizontal_velocity.move_toward(Vector3.ZERO, deceleration * delta)
	velocity = horizontal_velocity + movement_up * up_speed


func _apply_gravity(delta: float) -> void:
	var movement_up := _get_movement_up_direction()
	var up_speed := velocity.dot(movement_up)
	if is_on_floor():
		if up_speed < 0.0:
			velocity -= movement_up * up_speed
		return
	velocity += _get_effective_gravity() * gravity_multiplier * delta
	var downward_speed := -velocity.dot(movement_up)
	if downward_speed > terminal_velocity:
		velocity += movement_up * (downward_speed - terminal_velocity)


func _update_grounded_foot_placement() -> void:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return
	var generation := _pilot_presentation.get_foot_placement_attachment_generation()
	if (
		not _using_imported_pilot_presentation
		or _embodiment_state != EmbodimentState.ON_FOOT
		or not is_on_floor()
		or _motion_state not in [MOTION_IDLE, MOTION_WALK, MOTION_RUN, MOTION_LANDING_RECOVERY]
	):
		_pilot_presentation.release_foot_placement(generation, &"grounded_state_inactive")
		return
	if _pilot_presentation.is_foot_support_sampling_gated():
		# Gated foot IK (far from the camera, remote body on a headless peer,
		# shaking deck) only blends out, so cast no ankle rays for it.
		_pilot_presentation.step_foot_placement({
			"physics_frame": Engine.get_physics_frames(),
			"motion_state": _motion_state,
			"movement_up": _get_movement_up_direction(),
			"feet": {},
		}, generation)
		return
	var anchors := _pilot_presentation.get_animated_foot_anchors()
	if anchors.size() != 2 or get_world_3d() == null:
		_pilot_presentation.release_foot_placement(generation, &"foot_anchors_unavailable")
		return
	var movement_up := _get_movement_up_direction()
	var collision_transform := _get_interior_collision_transform()
	var carried_transform := collision_transform.affine_inverse()
	var collision_up := collision_transform.basis * movement_up
	var walkable_normal_dot := cos(floor_max_angle)
	var feet := {}
	for side: StringName in [&"l", &"r"]:
		var ankle: Variant = anchors.get(side, Vector3.INF)
		if not ankle is Vector3 or not (ankle as Vector3).is_finite():
			continue
		var query := PhysicsRayQueryParameters3D.create(
			collision_transform * ((ankle as Vector3) + movement_up * FOOT_SUPPORT_RAY_RISE_M),
			collision_transform * ((ankle as Vector3) - movement_up * FOOT_SUPPORT_RAY_DROP_M),
			# FootSupport: drawn treads the capsule rides past on a ramp.
			collision_mask | PhysicsLayers.FOOT_SUPPORT
		)
		query.exclude = [get_rid()]
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.hit_from_inside = false
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		var support_position: Variant = hit.get("position", Vector3.INF)
		var support_normal: Variant = hit.get("normal", Vector3.ZERO)
		if (
			support_position is Vector3
			and (support_position as Vector3).is_finite()
			and support_normal is Vector3
			and (support_normal as Vector3).is_finite()
			and not (support_normal as Vector3).is_zero_approx()
			and (support_normal as Vector3).normalized().dot(collision_up)
				>= walkable_normal_dot
		):
			feet[side] = {
				"position": carried_transform * (support_position as Vector3),
				"normal": (carried_transform.basis * (support_normal as Vector3)).normalized(),
			}
	_pilot_presentation.step_foot_placement({
		"physics_frame": Engine.get_physics_frames(),
		"motion_state": _motion_state,
		"movement_up": movement_up,
		"feet": feet,
	}, generation)


## MovingInteriorFrame sets CharacterBody3D.up_direction before this controller
## runs. All locomotion is resolved in that tangent plane, so a real occupant can
## walk and jump on a translating or rotated ship deck without a separate level.
func _get_movement_up_direction() -> Vector3:
	var result := up_direction.normalized()
	return result if result.is_finite() and not result.is_zero_approx() else Vector3.UP


func _get_effective_gravity() -> Vector3:
	if not has_meta(&"_moving_interior_frame_owner"):
		return get_gravity()
	var owner_ref: Variant = get_meta(&"_moving_interior_frame_owner")
	if owner_ref is WeakRef:
		var frame_owner: Variant = (owner_ref as WeakRef).get_ref()
		if is_instance_valid(frame_owner) and frame_owner.has_method("get_frame_gravity"):
			var frame_gravity: Variant = frame_owner.call("get_frame_gravity", self)
			if frame_gravity is Vector3 and (frame_gravity as Vector3).is_finite():
				return frame_gravity as Vector3
	return get_gravity()


func _update_facing(desired_direction: Vector3, delta: float) -> void:
	if not desired_direction.is_zero_approx():
		var local_direction := _visual_root.global_basis.inverse() * desired_direction
		_target_body_yaw = atan2(-local_direction.x, -local_direction.z)
	_body_pivot.rotation.y = lerp_angle(
		_body_pivot.rotation.y,
		_get_body_pivot_target_yaw(),
		1.0 - exp(-facing_speed * delta)
	)


func _clear_landing_recovery() -> void:
	_was_airborne = false
	_airborne_elapsed = 0.0
	_last_airborne_descent_speed = 0.0
	_landing_recovery_remaining = 0.0


func _update_authored_locomotion(
		sprinting: bool,
		delta: float,
		advance_animation: bool = false
		) -> void:
	var movement_up := _get_movement_up_direction()
	var horizontal_speed := (velocity - movement_up * velocity.dot(movement_up)).length()
	if not is_on_floor():
		_was_airborne = true
		_airborne_elapsed += delta
		_landing_recovery_remaining = 0.0
		var upward_speed := velocity.dot(movement_up)
		_last_airborne_descent_speed = maxf(0.0, -upward_speed)
		_apply_authored_locomotion_state(
			MOTION_JUMP if upward_speed > 0.25 else MOTION_AIRBORNE,
			MOTION_BLEND_TIME, 1.0, false, delta, advance_animation
		)
		return
	if _was_airborne:
		_was_airborne = false
		var real_impact := (
			_airborne_elapsed >= LANDING_MIN_FLIGHT_SECONDS
			and _last_airborne_descent_speed >= LANDING_MIN_DESCENT_SPEED
		)
		_airborne_elapsed = 0.0
		_last_airborne_descent_speed = 0.0
		if real_impact and _using_imported_pilot_presentation:
			_landing_recovery_remaining = LANDING_RECOVERY_LENGTH
			_apply_authored_locomotion_state(
				MOTION_LANDING_RECOVERY, LANDING_RECOVERY_BLEND_TIME,
				1.0, true, delta, advance_animation
			)
			return
	if _landing_recovery_remaining > 0.0 and _using_imported_pilot_presentation:
		_landing_recovery_remaining = maxf(0.0, _landing_recovery_remaining - delta)
		if _landing_recovery_remaining > 0.0:
			_apply_authored_locomotion_state(
				MOTION_LANDING_RECOVERY, LANDING_RECOVERY_BLEND_TIME,
				1.0, false, delta, advance_animation
			)
			return

	if horizontal_speed <= 0.15:
		_apply_authored_locomotion_state(
			MOTION_IDLE, MOTION_BLEND_TIME, 1.0, false, delta, advance_animation
		)
		return

	if sprinting or horizontal_speed > walk_speed * 1.08:
		_apply_authored_locomotion_state(
			MOTION_RUN,
			MOTION_BLEND_TIME,
			clampf(horizontal_speed / maxf(sprint_speed, 0.1), 0.72, 1.3),
			false, delta, advance_animation
		)
		return

	_apply_authored_locomotion_state(
		MOTION_WALK,
		MOTION_BLEND_TIME,
		clampf(horizontal_speed / maxf(walk_speed, 0.1), 0.62, 1.28),
		false, delta, advance_animation
	)


func _apply_authored_locomotion_state(
		state: StringName,
		blend_time: float,
		playback_rate: float,
		restart: bool,
		delta: float,
		advance_animation: bool
		) -> void:
	if advance_animation:
		_set_and_advance_motion_state(state, blend_time, playback_rate, restart, delta)
	else:
		_set_motion_state(state, blend_time, playback_rate, restart)


func _set_and_advance_motion_state(
		state: StringName,
		blend_time: float,
		playback_rate: float,
		restart: bool,
		delta: float
		) -> void:
	# Reuse one complete, read-only authority fence only within this stable
	# synchronous operation. No foot-placement call, repair, play or seek may
	# intervene: those can invoke callbacks that edit Animation resources silently.
	if (
		not restart
		and state in [MOTION_IDLE, MOTION_WALK, MOTION_RUN, MOTION_LANDING_RECOVERY]
		and _motion_state == state
		and is_finite(playback_rate)
		and playback_rate > 0.0
		and not _ensuring_motion_authority
		and _motion_animation_player != null
		and is_instance_valid(_motion_animation_player)
		and _motion_animation_player.assigned_animation == state
		and _motion_animation_player.is_playing()
		and (_authority_fence_holds() or _imported_motion_authority_needs_no_repair())
	):
		_motion_playback_rate = playback_rate
		_motion_animation_player.speed_scale = playback_rate
		_motion_animation_player.advance(delta)
		return
	_set_motion_state(state, blend_time, playback_rate, restart)
	_advance_motion_animation(delta)


func _set_motion_state(
		state: StringName,
		blend_time: float,
		playback_rate: float = 1.0,
		restart: bool = false,
		sample_immediately: bool = false
		) -> void:
	if not is_finite(playback_rate) or playback_rate <= 0.0:
		push_error("Player motion playback rate must be finite and positive")
		return
	if (
		state not in [MOTION_IDLE, MOTION_WALK, MOTION_RUN, MOTION_LANDING_RECOVERY]
		and _pilot_presentation != null
		and is_instance_valid(_pilot_presentation)
	):
		_pilot_presentation.release_foot_placement(
			_pilot_presentation.get_foot_placement_attachment_generation(),
			&"motion_state_inactive"
		)
	var prior_player := _motion_animation_player
	if not _ensure_motion_authority():
		return
	if prior_player != _motion_animation_player:
		restart = true
	if _motion_animation_player == null or not is_instance_valid(_motion_animation_player):
		return
	var assigned_state_matches := _motion_animation_player.assigned_animation == state
	var stopped_early := false
	if assigned_state_matches and not _motion_animation_player.is_playing():
		var assigned_clip := _motion_animation_player.get_animation(state)
		stopped_early = (
			assigned_clip != null
			and (
				assigned_clip.loop_mode != Animation.LOOP_NONE
				or _motion_animation_player.current_animation_position
					< assigned_clip.length - 0.002
			)
		)
	if (
		not restart
		and _motion_state == state
		and assigned_state_matches
		and not stopped_early
	):
		_motion_playback_rate = playback_rate
		_motion_animation_player.speed_scale = playback_rate
		return
	if not _motion_animation_player.has_animation(state):
		push_error("Player motion library is missing authored clip: %s" % state)
		return
	_motion_state = state
	_motion_playback_rate = playback_rate
	_motion_animation_player.speed_scale = playback_rate
	_motion_animation_player.play(state, maxf(0.0, blend_time))
	if restart:
		_motion_animation_player.seek(0.0, sample_immediately, true)
	elif sample_immediately:
		_motion_animation_player.advance(0.0)
	if (
		state not in [MOTION_IDLE, MOTION_WALK, MOTION_RUN, MOTION_LANDING_RECOVERY]
		and _pilot_presentation != null
		and is_instance_valid(_pilot_presentation)
	):
		# The immediate clip sample can re-key the pelvis after the clear above.
		# Reapply its residual correction before this state change can render;
		# duplicate clears in one physics frame do not advance the release twice.
		_pilot_presentation.release_foot_placement(
			_pilot_presentation.get_foot_placement_attachment_generation(),
			&"motion_state_sampled"
		)


func _get_accepted_imported_motion_player() -> AnimationPlayer:
	if (
		not _using_imported_pilot_presentation
		or _imported_presentation_rejected
		or _pilot_presentation == null
		or not is_instance_valid(_pilot_presentation)
	):
		return null
	return _live_imported_animation_player()


func _advance_motion_animation(delta: float) -> void:
	if not _ensure_motion_authority():
		return
	var expected_player := _motion_animation_player
	if expected_player == null or not is_instance_valid(expected_player):
		return
	if (
		not is_finite(expected_player.speed_scale)
		or expected_player.speed_scale <= 0.0
		or not is_equal_approx(expected_player.speed_scale, _motion_playback_rate)
	):
		expected_player.speed_scale = _motion_playback_rate
	if not _motion_state.is_empty() and expected_player.has_animation(_motion_state):
		var assigned_state_matches := expected_player.assigned_animation == _motion_state
		var stopped_early := false
		if assigned_state_matches and not expected_player.is_playing():
			var clip := expected_player.get_animation(_motion_state)
			stopped_early = (
				clip != null
				and (
					clip.loop_mode != Animation.LOOP_NONE
					or expected_player.current_animation_position < clip.length - 0.002
				)
			)
		if not assigned_state_matches or stopped_early:
			expected_player.play(_motion_state, 0.0)
	expected_player.advance(delta)


func _set_target_camera_distance(distance: float) -> void:
	_requested_camera_distance = clampf(
		distance,
		minimum_camera_distance,
		maximum_camera_distance
	)
	_apply_camera_distance_ceiling()


## Applies the current space's ceiling to the player's requested distance. Never
## raises the request, so zooming out inside a cabin does nothing surprising and
## the request is still there on the way out.
##
## First person is resolved here rather than by writing over the request or the
## ceiling, so it never fights the cabin logic: it is simply the shortest of the
## three, and switching back to third person inside a cabin still lands on the
## cabin's 2.3 m ceiling rather than on whatever the player last asked for
## outside. Zooming while in first person keeps updating the request silently,
## so the framing you left third person with is the framing you return to.
func _apply_camera_distance_ceiling() -> void:
	if is_first_person_active():
		_target_camera_distance = 0.0
		return
	_target_camera_distance = minf(_requested_camera_distance, _camera_distance_ceiling)


## The boom distance the player asked for, before any interior ceiling.
func get_requested_camera_distance() -> float:
	return _requested_camera_distance


## The boom distance actually being eased toward right now.
func get_target_camera_distance() -> float:
	return _target_camera_distance


func _set_camera_distance_ceiling(ceiling: float) -> void:
	var validated := ceiling
	if is_nan(validated) or is_inf(validated):
		validated = maximum_camera_distance
	_camera_distance_ceiling = clampf(validated, 0.5, maximum_camera_distance)
	_apply_camera_distance_ceiling()
	# Shorten immediately rather than easing outward-to-inward across a doorway:
	# the transition into a cabin already teleports the body, so the boom being
	# long for a fifth of a second is exactly the frame that ends up inside a
	# bulkhead. Growing back on the way out stays eased.
	if _spring_arm != null and _spring_arm.spring_length > _target_camera_distance:
		_spring_arm.spring_length = _target_camera_distance


# --- On-foot first/third person view -----------------------------------------


## Flips the player's chosen on-foot view and returns the mode now chosen.
##
## The choice is recorded even when it cannot take effect this instant -- pressed
## while seated it still lands, and the player stands up into the view they
## asked for.
func toggle_camera_view_mode() -> CameraViewMode:
	set_camera_view_mode(
		CameraViewMode.THIRD_PERSON
		if _view_mode == CameraViewMode.FIRST_PERSON
		else CameraViewMode.FIRST_PERSON
	)
	return _view_mode


func set_camera_view_mode(mode: CameraViewMode) -> void:
	if _view_mode == mode:
		return
	_view_mode = mode
	_apply_camera_distance_ceiling()
	# Restore the body for this camera on the same frame the player asked to see
	# it again, rather than waiting for the boom to grow: the alternative is a
	# fifth of a second of looking out through the inside of your own back.
	# Leaving first person can also leave the head pitched further than a 5.2 m
	# boom may go; `_process` eases that back rather than snapping it.
	_update_avatar_self_culling()
	camera_view_mode_changed.emit(_view_mode)


## The view the player chose, regardless of whether the situation currently
## allows it.
func get_camera_view_mode() -> CameraViewMode:
	return _view_mode


## Whether the first-person view is actually driving the camera right now.
func is_first_person_active() -> bool:
	return _view_mode == CameraViewMode.FIRST_PERSON and not is_first_person_suspended()


## First person is suspended, not cancelled, for every state in which this body
## is not the thing walking around: the boarding and disembarking arcs move the
## whole avatar bodily through a hatch, and a seated pilot's view belongs to the
## craft. Suspension restores the authored chase framing and puts the avatar back
## on its normal render layer; the player's choice is untouched and resumes by
## itself the moment they are back on their feet.
func is_first_person_suspended() -> bool:
	return _embodiment_state != EmbodimentState.ON_FOOT


## Inspectable view state. Everything here is measured or resolved rather than
## restated, so a regression can assert the eye against the rig it came from.
func get_camera_view_report() -> Dictionary:
	return {
		"mode": &"first_person" if _view_mode == CameraViewMode.FIRST_PERSON else &"third_person",
		"first_person_chosen": _view_mode == CameraViewMode.FIRST_PERSON,
		"first_person_active": is_first_person_active(),
		"suspended": is_first_person_suspended(),
		"eye_pivot": _eye_pivot,
		"eye_pivot_measured": _eye_pivot_measured,
		"third_person_pivot": _third_person_pivot,
		"camera_pivot": _camera_rig.position if is_instance_valid(_camera_rig) else Vector3.ZERO,
		"avatar_self_culled": _avatar_self_culled,
		"self_cull_distance": _self_cull_distance,
		"camera_cull_mask": _camera.cull_mask if is_instance_valid(_camera) else 0,
		"authored_camera_cull_mask": _camera_authored_cull_mask,
		"avatar_cull_layer_mask": PilotSkinnedPresentation.LOCAL_OBSERVER_CULL_MASK,
		"spring_length": _spring_arm.spring_length if is_instance_valid(_spring_arm) else 0.0,
		"target_camera_distance": _target_camera_distance,
		"requested_camera_distance": _requested_camera_distance,
		"camera_distance_ceiling": _camera_distance_ceiling,
		"pitch_minimum_degrees": rad_to_deg(_get_pitch_limits().x),
		"pitch_maximum_degrees": rad_to_deg(_get_pitch_limits().y),
	}


## Player-local orbit centre for the view in force right now.
func _get_camera_pivot() -> Vector3:
	return _eye_pivot if is_first_person_active() else _third_person_pivot


func _get_pitch_limits() -> Vector2:
	if is_first_person_active():
		return Vector2(
			deg_to_rad(FIRST_PERSON_MINIMUM_PITCH_DEGREES),
			deg_to_rad(FIRST_PERSON_MAXIMUM_PITCH_DEGREES)
		)
	return Vector2(deg_to_rad(minimum_pitch_degrees), deg_to_rad(maximum_pitch_degrees))


func _ease_pitch_into_limits(weight: float) -> void:
	if not is_instance_valid(_camera_pitch):
		return
	var limits := _get_pitch_limits()
	var allowed := clampf(_pitch, limits.x, limits.y)
	if is_equal_approx(allowed, _pitch):
		return
	_pitch = lerpf(_pitch, allowed, clampf(weight, 0.0, 1.0))
	if absf(allowed - _pitch) < 0.0005:
		_pitch = allowed
	_camera_pitch.rotation.x = _pitch


## Measures the player-local eye off whichever presentation is actually driving
## the visible body. Called once the presentation authority is settled, and again
## if it ever changes, so the fallback rig gets its own eye rather than the
## imported rig's.
func _measure_eye_pivot() -> void:
	_eye_pivot_measured = false
	var eye_height := _measure_eye_height()
	if eye_height <= EYE_MEASUREMENT_FLOOR:
		# Nothing measurable. Ride the authored chase pivot: it is the one height
		# in this scene that already claims to be near the head, and a view that
		# is 30 cm low is a far smaller failure than one derived from a guess.
		_eye_pivot = _third_person_pivot
	else:
		_eye_pivot = Vector3(0.0, eye_height, 0.0)
		_eye_pivot_measured = true
	var bounds := get_pilot_visual_bounds()
	if bounds.size.z > 0.0:
		_self_cull_distance = maxf(
			SELF_CULL_MINIMUM_DISTANCE,
			bounds.size.z * SELF_CULL_DEPTH_FRACTION
		)
	# A presentation swap replaces the meshes this camera was culling, so the
	# decision is restated against the new ones rather than left on its last edge.
	_update_avatar_self_culling(true)


func _measure_eye_height() -> float:
	if _using_imported_pilot_presentation:
		return _measure_imported_eye_height()
	return _measure_fallback_eye_height()


## Imported Blender suit: `head` joint at rest, raised half-way to the crown.
func _measure_imported_eye_height() -> float:
	if _pilot_presentation == null or not is_instance_valid(_pilot_presentation):
		return 0.0
	var skeleton: Skeleton3D = _pilot_presentation.get_skeleton()
	if skeleton == null or not is_instance_valid(skeleton):
		return 0.0
	var head_index := skeleton.find_bone(&"head")
	if head_index < 0:
		return 0.0
	# The rest pose is taken in the rig's own space and only its height is used.
	# The mount between here and the skeleton is a yaw about this body's vertical
	# axis plus the animated `VisualRoot` bob, and the eye must be immune to both:
	# the head joint sits on that axis, so a yaw cannot move it, and reading the
	# rest pose rather than the live global pose is what keeps the bob out.
	var joint_height := skeleton.get_bone_global_rest(head_index).origin.y
	var crown := get_pilot_visual_bounds().end.y
	if crown <= joint_height:
		return 0.0
	return joint_height + EYE_SKULL_RISE_FRACTION * (crown - joint_height)


## Legacy blockout rig: it authors the visor explicitly, which *is* the eye, so
## there is nothing to infer. Read from the authored node offsets rather than the
## live transforms so a turned body or a mid-stride bob cannot move it.
func _measure_fallback_eye_height() -> float:
	if _body_pivot == null or not is_instance_valid(_body_pivot):
		return 0.0
	var helmet := _body_pivot.get_node_or_null("Helmet") as Node3D
	if helmet == null:
		return 0.0
	var visor := helmet.get_node_or_null("Visor") as Node3D
	if visor == null:
		return helmet.position.y
	return helmet.position.y + visor.position.y


## Hides this body from this camera only.
##
## The suit is moved onto a render layer this one camera has stopped looking at,
## rather than hidden. Every other camera in the scene keeps the default
## all-layers cull mask, so a second occupant, the craft's own chase camera and
## every capture harness still see the pilot's authored walk, run and idle -- and
## the suit keeps casting its shadow, so a first-person player still sees himself
## on the deck.
func _update_avatar_self_culling(force: bool = false) -> void:
	var should_cull := (
		is_first_person_active()
		and is_instance_valid(_spring_arm)
		and _spring_arm.spring_length <= _self_cull_distance
		and _camera_rig.position.distance_to(_eye_pivot) <= _self_cull_distance
	)
	if should_cull == _avatar_self_culled and not force:
		return
	_avatar_self_culled = should_cull
	if is_instance_valid(_camera):
		_camera.cull_mask = (
			_camera_authored_cull_mask & ~PilotSkinnedPresentation.LOCAL_OBSERVER_CULL_MASK
			if should_cull
			else _camera_authored_cull_mask
		)
	if _pilot_presentation != null and is_instance_valid(_pilot_presentation):
		_pilot_presentation.set_local_observer_culled(should_cull)
	for mesh in _player_owned_avatar_meshes():
		if not mesh.has_meta(&"authored_render_layers"):
			mesh.set_meta(&"authored_render_layers", mesh.layers)
		mesh.layers = (
			PilotSkinnedPresentation.LOCAL_OBSERVER_CULL_MASK
			if should_cull
			else int(mesh.get_meta(&"authored_render_layers", 1))
		)


## The scene-authored blockout and generated fallback meshes. The imported suit
## is excluded: it owns its own render state behind a declared contract and is
## moved through that contract instead.
func _player_owned_avatar_meshes() -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	if _visual_root == null or not is_instance_valid(_visual_root):
		return meshes
	for candidate in _visual_root.find_children("*", "MeshInstance3D", true, false):
		var mesh := candidate as MeshInstance3D
		if mesh == null:
			continue
		if (
			_pilot_presentation != null
			and is_instance_valid(_pilot_presentation)
			and _pilot_presentation.is_ancestor_of(mesh)
		):
			continue
		meshes.append(mesh)
	return meshes
