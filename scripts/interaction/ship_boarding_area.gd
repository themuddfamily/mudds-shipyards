class_name ShipBoardingArea
extends Area3D

## Physical interaction point for boarding any compatible spacecraft.
##
## Place this area at the ship's boarding step and leave [member ship_path] at
## its default when the ship is the direct parent. A compatible ship is any
## Node3D exposing both `get_boarding_entry_transform()` and
## `get_pilot_seat_anchor()`. If it additionally exposes `is_boardable()`, that
## result participates in availability without coupling this component to one
## concrete ship class.

signal availability_changed(available: bool)
signal reservation_changed(reserved: bool, token: Variant)

const BoardingSeatAudioBindingType := preload("res://scripts/audio/boarding_seat_audio_binding.gd")

const INTERACTABLE_LAYER := PhysicsLayers.INTERACTABLE_AREA_LAYER

@export var interaction_id: StringName = &"board_ship"
@export_multiline var prompt_text := "[ E ]  BOARD SPACECRAFT"
@export var ship_path := NodePath("..")
@export var boarding_enabled := true:
	set(value):
		# Scene-authored and pre-tree values define the initial interaction
		# contract. Once this area has entered a live lifecycle, public changes
		# must not alter retained discovery or reservation state off-tree.
		if _initialized and not _can_mutate_runtime():
			return
		if boarding_enabled == value:
			return
		boarding_enabled = value
		if not boarding_enabled:
			clear_reservation()
		_apply_enabled_state()
		_emit_availability_if_changed()

var _has_reservation := false
var _reservation_token: Variant = null
var _last_reported_availability := false
var _detaching := false
var _initialized := false
var _audio_binding: RefCounted
var _detached_reservation_token: Variant = null
var _reservation_detach_generation := 0
var _pilot_restore_generation := 0
var _pilot_restore_token: Variant = null
# The owner whose boarding contract was last verified, identified by instance
# and script so a replaced node or script is verified again. Availability is
# asked of every boarding area on each on-foot tick.
var _contract_ship_id := 0
var _contract_script_id := 0
var _contract_declares_boardable := false


func _enter_tree() -> void:
	_detached_reservation_token = null
	_detaching = false
	if _initialized:
		_bind_audio()
		_apply_enabled_state()
		call_deferred("_publish_availability_after_reentry")


func _ready() -> void:
	_apply_enabled_state()
	_last_reported_availability = is_available()
	_bind_audio()
	_initialized = true


## A boarding reservation names one live physical handoff. A streamed-out ship
## cannot retain a seat claim for a transition that no longer has a world owner.
func _exit_tree() -> void:
	# `reservation_changed` is synchronous. Close availability before releasing
	# so an observer cannot claim this seat again while this node is still inside
	# the exiting parent tree.
	_detaching = true
	_reservation_detach_generation += 1
	_detached_reservation_token = get_reservation_token()
	clear_reservation()
	_emit_availability_if_changed()
	_unbind_audio()

func get_audio_binding() -> RefCounted:
	return _audio_binding

func _bind_audio() -> void:
	_unbind_audio()
	_audio_binding = BoardingSeatAudioBindingType.new()
	_audio_binding.attach(self, interaction_id)

func _unbind_audio() -> void:
	if _audio_binding != null:
		_audio_binding.detach()
	_audio_binding = null


func _publish_availability_after_reentry() -> void:
	if _initialized and not is_queued_for_deletion() and is_inside_tree() and not _detaching:
		_emit_availability_if_changed()


## Resolves the spacecraft that owns this interaction point. The return value is
## deliberately Node3D rather than HeroShip so future craft controllers can use
## the same physical interaction contract.
func get_ship() -> Node3D:
	if ship_path.is_empty():
		return null
	var candidate := get_node_or_null(ship_path) as Node3D
	if candidate == null:
		return null
	var ship_script: Variant = candidate.get_script()
	var script_id := (ship_script as Object).get_instance_id() if ship_script != null else 0
	if candidate.get_instance_id() == _contract_ship_id and script_id == _contract_script_id:
		return candidate
	if not candidate.has_method(&"get_boarding_entry_transform"):
		return null
	if not candidate.has_method(&"get_pilot_seat_anchor"):
		return null
	_contract_ship_id = candidate.get_instance_id()
	_contract_script_id = script_id
	_contract_declares_boardable = candidate.has_method(&"is_boardable")
	return candidate


func get_interaction_id() -> StringName:
	return interaction_id


func get_prompt() -> String:
	return prompt_text


## True only when an operational owner exists, boarding is enabled, the owner
## permits boarding, and no player currently holds the seat reservation.
func is_available() -> bool:
	_clear_stale_reservation()
	return _base_availability() and not _has_reservation


## Allows a reservation owner to continue the boarding handoff while denying
## every other contender. An unreserved area is usable by any non-null token.
func is_available_for(token: Variant) -> bool:
	_clear_stale_reservation()
	if token == null or not _base_availability():
		return false
	return not _has_reservation or _tokens_match(_reservation_token, token)


## Atomically claims the boarding point. Repeating the request with the same
## token is idempotent; a different token cannot steal an occupied seat.
func try_reserve(token: Variant) -> bool:
	if not is_available_for(token):
		return false
	if _has_reservation:
		return true
	_has_reservation = true
	_reservation_token = token
	reservation_changed.emit(true, token)
	_emit_availability_if_changed()
	return true


## Main exits after its children. Let that coordinator consume the exact claim
## released by this detach; a ship-only re-entry invalidates it immediately.
func consume_detached_reservation(token: Variant) -> int:
	if is_inside_tree() or not _detaching:
		return 0
	var matches := token != null and _tokens_match(_detached_reservation_token, token)
	_detached_reservation_token = null
	if not matches:
		return 0
	_pilot_restore_generation = _reservation_detach_generation
	_pilot_restore_token = token
	return _pilot_restore_generation


## Whole-composition lifecycle restoration only: the coordinator must have
## witnessed this exact reservation before detachment. Ordinary boarding still
## goes through try_reserve; this cannot seat a player or start a ship.
func restore_seated_pilot_reservation(
	pilot: PlayerController, expected_ship: Node3D, expected_anchor: Node3D,
	detach_generation: int = 0
) -> bool:
	if detach_generation <= 0 or detach_generation != _pilot_restore_generation \
			or not _tokens_match(_pilot_restore_token, pilot) \
			or not _can_mutate_runtime() or not boarding_enabled \
			or not is_instance_valid(pilot) or not pilot.is_inside_tree() \
			or pilot.is_queued_for_deletion() \
			or not is_instance_valid(expected_ship) or get_ship() != expected_ship \
			or not expected_ship.is_inside_tree() or expected_ship.is_queued_for_deletion() \
			or not is_instance_valid(expected_anchor) or not expected_anchor.is_inside_tree() \
			or expected_anchor.is_queued_for_deletion() \
			or not expected_ship.has_method(&"get_pilot_seat_anchor") \
			or expected_ship.call(&"get_pilot_seat_anchor") != expected_anchor \
			or not pilot.is_seated_at(expected_anchor) \
			or not expected_ship.has_method(&"is_piloted") \
			or not bool(expected_ship.call(&"is_piloted")) \
			or not expected_ship.has_method(&"is_destroyed") \
			or bool(expected_ship.call(&"is_destroyed")):
		return false
	_clear_stale_reservation()
	if _has_reservation and not _tokens_match(_reservation_token, pilot):
		return false
	_pilot_restore_generation = 0
	_pilot_restore_token = null
	if _has_reservation:
		return true
	_has_reservation = true
	_reservation_token = pilot
	reservation_changed.emit(true, pilot)
	_emit_availability_if_changed()
	return true


## Releases the seat only for the token that reserved it.
func release_reservation(token: Variant) -> bool:
	_clear_stale_reservation()
	if not _has_reservation or not _tokens_match(_reservation_token, token):
		return false
	_clear_reservation_internal(true)
	return true


## Administrative release used when a ship is disabled, destroyed, or reset.
func clear_reservation() -> void:
	_pilot_restore_generation = 0
	_pilot_restore_token = null
	_clear_stale_reservation()
	if _has_reservation:
		_clear_reservation_internal(true)


func is_reserved() -> bool:
	_clear_stale_reservation()
	return _has_reservation


func get_reservation_token() -> Variant:
	_clear_stale_reservation()
	return _reservation_token if _has_reservation else null


## Explicit method form for coordinators that should not assign exported fields.
## Disabling also releases any reservation and removes the area from physics
## discovery, preventing a stale prompt during destruction or recycling.
func set_boarding_enabled(enabled: bool) -> void:
	boarding_enabled = enabled


func _can_mutate_runtime() -> bool:
	return is_inside_tree() and not is_queued_for_deletion() and not _detaching


func _base_availability() -> bool:
	if _detaching or is_queued_for_deletion() or not is_inside_tree() or not boarding_enabled:
		return false
	var ship := get_ship()
	if ship == null or not ship.is_inside_tree():
		return false
	if _contract_declares_boardable and not bool(ship.call(&"is_boardable")):
		return false
	return true


func _apply_enabled_state() -> void:
	collision_layer = INTERACTABLE_LAYER if boarding_enabled else 0
	collision_mask = 0
	monitoring = false
	monitorable = boarding_enabled
	for child in get_children():
		if child is CollisionShape3D:
			(child as CollisionShape3D).set_deferred(&"disabled", not boarding_enabled)


func _clear_stale_reservation() -> void:
	if (
		_has_reservation
		and typeof(_reservation_token) == TYPE_OBJECT
		and not is_instance_valid(_reservation_token)
	):
		_clear_reservation_internal(true)


func _clear_reservation_internal(emit_signal: bool) -> void:
	var released_token: Variant = _reservation_token
	_has_reservation = false
	_reservation_token = null
	if emit_signal:
		reservation_changed.emit(false, released_token)
	_emit_availability_if_changed()


func _tokens_match(first: Variant, second: Variant) -> bool:
	if typeof(first) == TYPE_OBJECT or typeof(second) == TYPE_OBJECT:
		return is_instance_valid(first) and is_instance_valid(second) and first == second
	return first == second


func _emit_availability_if_changed() -> void:
	var available := _base_availability() and not _has_reservation
	if available == _last_reported_availability:
		return
	_last_reported_availability = available
	availability_changed.emit(available)
