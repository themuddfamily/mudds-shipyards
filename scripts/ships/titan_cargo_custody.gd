class_name TitanCargoCustody
extends Node

## Exact four-parcel composition. Quantities belong exclusively to the shared
## cargo authority; this adapter owns only admission and the durable pair slot.
signal custody_committed(context: Variant, generation: int)
const ITEM := &"titan_repair_kit_parcel"
const SLOT := "titan_parcel_custody"
const MARKER := "titan_parcels_initialized"
const SAFE_SLOT := "solo_safe_recovery"
const SAFE_CONTEXT := {"location": "mudds_home_berth", "mode": "on_foot", "craft_id": "titan_provisional", "berth_id": "titan_home_berth"}
var authority: CargoTransferAuthority
var store: UserDataStore
var ship: HeroShip
var locker: Node3D
var locker_handle: Dictionary = {}
var ship_handle: Dictionary = {}
var authorize_actor: Callable
var _available := false
var _initialization_attempted := false
var _endpoint_generation := 0
var _request_serial := 0
var _last_pair: Dictionary = {}
var _committing := false
var _sealed := false
var _sealed_holder: Node
var status := "Cargo custody unavailable"

func initialize(owner: CargoTransferAuthority, persistence: UserDataStore, craft: HeroShip, supply: Node3D, admission: Callable) -> Dictionary:
	if not is_inside_tree() or is_queued_for_deletion():
		return {"accepted": false, "reason": &"custody_unavailable"}
	if _initialization_attempted:
		return {"accepted": false, "reason": &"already_initialized"}
	_initialization_attempted = true
	authority = owner
	store = persistence
	ship = craft
	locker = supply
	authorize_actor = admission
	var loaded := _read_pair(true)
	if not bool(loaded.get("accepted", false)):
		return _refuse(StringName(loaded.get("reason", &"custody_unavailable")))
	# Cold replacement returns existing committed total, never adds authored
	# stock to a live manifest. New authority handles retire with the old Main.
	var committed := _commit_pair(4, 0, true)
	if not bool(committed.get("accepted", false)):
		return committed
	var item := CargoItemDefinition.new()
	item.item_id = ITEM
	item.display_name = "Sealed repair kit"
	item.unit_capacity = 1
	var registered := authority.register_item(item)
	if not bool(registered.get("accepted", false)):
		return _refuse(&"item_registration_failed")
	var first := authority.register_entity(locker, &"titan_supply_locker", &"titan_supply_manifest", 4, {ITEM: 4})
	if not bool(first.get("accepted", false)):
		return _refuse(&"locker_registration_failed")
	locker_handle = first.handle
	var second := authority.register_entity(ship, &"titan_provisional", &"titan_cargo_manifest", 4)
	if not bool(second.get("accepted", false)):
		authority.retire_entity(locker_handle)
		return _refuse(&"ship_registration_failed")
	ship_handle = second.handle
	_endpoint_generation = store.get_generation()
	_available = true
	status = "Parcels ready"
	custody_committed.emit(store.get_snapshot().get(SAFE_SLOT), store.get_generation())
	return {"accepted": true, "reason": &"ready"}

func is_available() -> bool:
	if _sealed or not is_inside_tree() or is_queued_for_deletion() or not _available or not is_instance_valid(authority) or not authority.is_inside_tree() \
			or authority.is_queued_for_deletion() or not is_instance_valid(ship) or ship.is_destroyed():
		return false
	var first := authority.get_manifest_snapshot(locker_handle)
	var second := authority.get_manifest_snapshot(ship_handle)
	return bool(first.get("attached", false)) and bool(second.get("attached", false)) \
		and authority.get_quantity(locker_handle, ITEM) + authority.get_quantity(ship_handle, ITEM) == 4

func restore_live_binding() -> void:
	if not _available:
		return
	if _sealed:
		# Main reentry may restore the station locker, never the lost hull.
		if not bool(authority.get_manifest_snapshot(locker_handle).get("attached", false)) \
				and not bool(authority.reattach_entity(locker, locker_handle).get("accepted", false)):
			_refuse(&"custody_unavailable")
		return
	var restored := authority.reattach_entity_pair(locker, locker_handle, ship, ship_handle)
	if not bool(restored.get("accepted", false)):
		_refuse(&"custody_unavailable")


## Keep the authority's exact manifest, but take it off every live endpoint.
## The holder's ordinary tree exit invokes the existing authority detachment.
func seal_destroyed_ship() -> Dictionary:
	if _sealed:
		return {"accepted": true, "reason": &"already_sealed"}
	if _committing or not is_instance_valid(ship) or not ship.is_destroyed() \
			or not _pair_is_current():
		return _refuse(&"seal_unavailable")
	_sealed_holder = Node.new()
	_sealed_holder.name = "SealedTitanManifest"
	add_child(_sealed_holder)
	var moved := authority.reassign_entity(ship_handle, _sealed_holder, &"titan_provisional", &"titan_cargo_manifest")
	if not bool(moved.get("accepted", false)):
		_sealed_holder.queue_free()
		_sealed_holder = null
		return _refuse(&"seal_unavailable")
	ship_handle = moved.handle
	_sealed = true
	remove_child(_sealed_holder)
	status = "Titan lost — parcels sealed for berth regeneration"
	return {"accepted": true, "reason": &"sealed"}


func preflight_regeneration() -> bool:
	return is_instance_valid(ship) and ship.is_destroyed() and _sealed_binding_is_current()


## GameFlow calls only after its reset and exact pending/home-lease proofs.
## Reassign has no callbacks and retains quantities/receipt fences atomically.
func restore_regenerated_ship() -> bool:
	if not is_instance_valid(ship) or ship.is_destroyed() or not _sealed_binding_is_current():
		return false
	var moved := authority.reassign_entity(ship_handle, ship, &"titan_provisional", &"titan_cargo_manifest")
	if not bool(moved.get("accepted", false)):
		return false
	ship_handle = moved.handle
	_sealed = false
	_sealed_holder.free()
	_sealed_holder = null
	status = "Parcels restored: locker %d / Titan %d" % [_last_pair.locker, _last_pair.titan]
	return is_available()


func _sealed_binding_is_current() -> bool:
	if not _sealed or not is_instance_valid(_sealed_holder) or _sealed_holder.is_inside_tree() \
			or not _pair_is_current():
		return false
	var manifest := authority.get_manifest_snapshot(ship_handle)
	return not manifest.is_empty() and not bool(manifest.get("attached", true))


func _pair_is_current() -> bool:
	if not is_inside_tree() or is_queued_for_deletion() or _committing or not _available \
			or not is_instance_valid(authority) or not authority.is_inside_tree() or authority.is_queued_for_deletion():
		return false
	var read := _read_pair(false)
	var live := {"locker": authority.get_quantity(locker_handle, ITEM), "titan": authority.get_quantity(ship_handle, ITEM)}
	return bool(read.get("accepted", false)) and read.pair == live and live == _last_pair \
		and bool(authority.get_manifest_snapshot(locker_handle).get("attached", false))


func _notification(what: int) -> void:
	# A detached Main may return. Free its off-tree holder only on actual disposal.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_sealed_holder):
		_sealed_holder.free()

## The two quantities `snapshot()` reports, without its availability proof.
func get_locker_quantity() -> int:
	return authority.get_quantity(locker_handle, ITEM) if is_instance_valid(authority) else -1


func get_titan_quantity() -> int:
	return authority.get_quantity(ship_handle, ITEM) if is_instance_valid(authority) else -1


func snapshot() -> Dictionary:
	return {"available": is_available(), "locker": authority.get_quantity(locker_handle, ITEM) if is_instance_valid(authority) else -1,
		"titan": authority.get_quantity(ship_handle, ITEM) if is_instance_valid(authority) else -1, "status": status,
		"locker_handle": _endpoint_handle(locker_handle), "ship_handle": _endpoint_handle(ship_handle)}


## Read only: project the current exact custody pair and the two real consumers.
## Never retries persistence, admits an actor, transfers stock or repairs a binding.
func get_budget_source(candidate: HeroShip, load_panel: TitanCargoPanel, return_panel: TitanCargoPanel) -> Dictionary:
	var unavailable := {"status": "UNAVAILABLE", "reason": "invalid_custody", "source": "actual_titan_parcel_custody_and_transfer"}
	if candidate != ship or not is_available() or _committing or not is_instance_valid(store) \
			or not is_instance_valid(locker) or not locker.is_inside_tree() or locker.is_queued_for_deletion() \
			or not ship.is_inside_tree() or ship.is_queued_for_deletion() or ship.get_ship_id() != &"titan_provisional" \
			or not authorize_actor.is_valid():
		return unavailable
	if not is_instance_valid(load_panel) or not is_instance_valid(return_panel) \
			or not load_panel.is_inside_tree() or not return_panel.is_inside_tree() \
			or load_panel.is_queued_for_deletion() or return_panel.is_queued_for_deletion() \
			or load_panel.custody != self or return_panel.custody != self \
			or not load_panel.loading or return_panel.loading \
			or load_panel.get_parent() != locker or return_panel.get_parent() != ship \
			or load_panel.name != &"TitanLockerPanel" or return_panel.name != &"TitanHoldPanel" \
			or not _budget_panel_is_physical(load_panel) or not _budget_panel_is_physical(return_panel):
		return unavailable
	# Existing authority preflight is a read-only exact owner/handle check.
	var first := authority._preflight_reattach_member(locker, locker_handle, &"locker")
	var second := authority._preflight_reattach_member(ship, ship_handle, &"ship")
	if not bool(first.get("accepted", false)) or not bool(second.get("accepted", false)):
		return unavailable
	var supply := authority.get_manifest_snapshot(locker_handle)
	var hold := authority.get_manifest_snapshot(ship_handle)
	if not bool(supply.get("attached", false)) or not bool(hold.get("attached", false)) \
			or supply.get("manifest_id") != &"titan_supply_manifest" or hold.get("manifest_id") != &"titan_cargo_manifest" \
			or supply.get("owner_entity_id") != &"titan_supply_locker" or hold.get("owner_entity_id") != &"titan_provisional" \
			or int(supply.get("capacity", -1)) != 4 or int(hold.get("capacity", -1)) != 4:
		return unavailable
	var unit_costs := authority._unit_capacities()
	if not unit_costs.get(ITEM) is int or int(unit_costs[ITEM]) != 1:
		return unavailable
	var aboard := authority.get_quantity(ship_handle, ITEM)
	var stored := authority.get_quantity(locker_handle, ITEM)
	var pair := {"locker": stored, "titan": aboard}
	var payload := store.get_snapshot()
	if store.get_loaded_source() != &"primary" or not payload.get(MARKER) is bool or not payload[MARKER] \
			or not payload.get(SLOT) is Dictionary or (payload[SLOT] as Dictionary).size() != 2:
		return unavailable
	var saved_pair: Dictionary = payload[SLOT]
	for key: String in ["locker", "titan"]:
		var quantity: Variant = saved_pair.get(key)
		if quantity is bool or not _whole(quantity) or float(quantity) < 0.0 or float(quantity) > 4.0:
			return unavailable
	# UserDataStore installs parsed JSON numbers. Compare validated whole parcel
	# quantities in the same integer representation as the live authority.
	var committed_pair := {"locker": int(saved_pair.locker), "titan": int(saved_pair.titan)}
	if committed_pair != pair or pair != _last_pair \
			or aboard < 0 or stored < 0 or aboard + stored != 4 \
			or int(hold.get("used_capacity", -1)) != aboard or int(supply.get("used_capacity", -1)) != stored \
			or int(hold.get("remaining_capacity", -1)) != int(hold.capacity) - aboard:
		return unavailable
	# Entries must contain only this actual registered unit-capacity-one kind.
	for manifest: Dictionary in [supply, hold]:
		var quantity := stored if manifest == supply else aboard
		var expected: Array = [] if quantity == 0 else [{"item_id": ITEM, "quantity": quantity}]
		if manifest.entries != expected:
			return unavailable
	return {"status": "SOURCED", "source": "actual_titan_parcel_custody_and_transfer", "ship_id": str(ship.get_ship_id()),
		"craft_instance_id": ship.get_instance_id(), "custody_instance_id": get_instance_id(), "authority_instance_id": authority.get_instance_id(),
		"manifest_id": str(hold.manifest_id), "manifest_generation": int(hold.generation), "owner_generation": int(hold.owner_generation),
		"item_id": str(ITEM), "capacity": int(hold.capacity), "aboard": aboard, "free": int(hold.remaining_capacity), "locker": stored,
		"handoff": {"load_panel_instance_id": load_panel.get_instance_id(), "return_panel_instance_id": return_panel.get_instance_id(),
			"quantity": 1, "load": "supply_locker", "return": "parcel_hold", "conditions": "on_foot_at_own_offline_home"}}.duplicate(true)


func _budget_panel_is_physical(panel: TitanCargoPanel) -> bool:
	if not panel.monitorable or panel.collision_layer != PhysicsLayers.INTERACTABLE_AREA_LAYER or panel.collision_mask != 0:
		return false
	var shapes := 0
	for child in panel.get_children():
		if child is CollisionShape3D:
			var collision := child as CollisionShape3D
			if collision.disabled or not collision.transform.is_equal_approx(Transform3D.IDENTITY) or not collision.shape is SphereShape3D:
				return false
			if not is_equal_approx((collision.shape as SphereShape3D).radius, 0.18):
				return false
			shapes += 1
	return shapes == 1

func request_transfer(actor: Node, panel: Node3D, loading: bool, quantity: Variant = 1, transfer_id: StringName = &"", source: Dictionary = {}, destination: Dictionary = {}) -> Dictionary:
	if not is_inside_tree() or is_queued_for_deletion():
		return _reject(&"custody_unavailable")
	if _sealed:
		return _reject(&"custody_sealed")
	if _committing:
		return {"accepted": false, "reason": &"transfer_busy"}
	if not is_available() and not retry_custody():
		return _refuse(&"custody_unavailable")
	if not quantity is int or int(quantity) < 1 or int(quantity) > 4:
		return _reject(&"invalid_quantity")
	var expected_source := locker_handle if loading else ship_handle
	var expected_destination := ship_handle if loading else locker_handle
	if (not source.is_empty() and source != _endpoint_handle(expected_source)) or (not destination.is_empty() and destination != _endpoint_handle(expected_destination)):
		return _reject(&"stale_or_wrong_endpoint")
	var admission: Dictionary = authorize_actor.call(actor, panel, loading) if authorize_actor.is_valid() else {}
	if not bool(admission.get("accepted", false)):
		return _reject(StringName(admission.get("reason", &"actor_unavailable")))
	_request_serial += 1
	if transfer_id.is_empty():
		transfer_id = StringName("titan_parcel_%d_%d" % [get_instance_id(), _request_serial])
	_committing = true
	var result := authority.transfer(transfer_id, expected_source, expected_destination, ITEM, int(quantity), _persist_proposal.bind(loading))
	_committing = false
	if not bool(result.get("accepted", false)):
		if result.get("reason") == &"precommit_custody_unavailable":
			return _refuse(&"custody_unavailable")
		return _reject(StringName(result.get("reason", &"transfer_refused")))
	custody_committed.emit(store.get_snapshot().get(SAFE_SLOT), store.get_generation())
	status = "Saved: locker %d / Titan %d" % [authority.get_quantity(locker_handle, ITEM), authority.get_quantity(ship_handle, ITEM)]
	return result

func _persist_proposal(proposal: Dictionary, loading: bool) -> Dictionary:
	var loaded := _read_pair(false)
	if not bool(loaded.get("accepted", false)):
		return _refuse(StringName(loaded.get("reason", &"custody_unavailable")))
	var current := {"locker": authority.get_quantity(locker_handle, ITEM), "titan": authority.get_quantity(ship_handle, ITEM)}
	if loaded.pair != current or current != _last_pair:
		return _refuse(&"committed_pair_changed")
	return _commit_pair(int(proposal.source_quantity_after) if loading else int(proposal.destination_quantity_after),
		int(proposal.destination_quantity_after) if loading else int(proposal.source_quantity_after))

func _read_pair(first_use: bool) -> Dictionary:
	if store == null:
		return {"accepted": false, "reason": &"store_unavailable"}
	var loaded := store.load_read_only()
	if not bool(loaded.get("accepted", false)) or store.get_loaded_source() not in [&"primary", &"empty"]:
		return {"accepted": false, "reason": &"store_recovery_required"}
	var payload := store.get_snapshot()
	if not payload.has(MARKER) and not payload.has(SLOT) and first_use:
		return {"accepted": true, "pair": {"locker": 4, "titan": 0}}
	if payload.get(MARKER) != true or not payload.get(SLOT) is Dictionary:
		return {"accepted": false, "reason": &"initialized_custody_missing"}
	var pair := payload[SLOT] as Dictionary
	if pair.size() != 2 or not _whole(pair.get("locker")) or not _whole(pair.get("titan")) \
			or int(pair.locker) < 0 or int(pair.titan) < 0 or int(pair.locker) + int(pair.titan) != 4:
		return {"accepted": false, "reason": &"invalid_committed_custody"}
	return {"accepted": true, "pair": {"locker": int(pair.locker), "titan": int(pair.titan)}}

func _commit_pair(locker_quantity: int, titan_quantity: int, initializing: bool = false) -> Dictionary:
	var payload := store.get_snapshot()
	payload[MARKER] = true
	payload[SLOT] = {"locker": locker_quantity, "titan": titan_quantity}
	# Cold parcel projection owns Titan recovery only. An unrelated saved
	# recovery preference (including malformed data) belongs to its consumer.
	var prior_context: Variant = payload.get(SAFE_SLOT)
	var saved_titan := prior_context is Dictionary and str(prior_context.get("craft_id", "")) == "titan_provisional"
	if not initializing or not payload.has(SAFE_SLOT) or saved_titan:
		payload[SAFE_SLOT] = SAFE_CONTEXT.duplicate(true)
	var generation := store.get_generation()
	var result := store.commit(payload, generation, "titan-parcels-%d" % (generation + 1))
	if bool(result.get("accepted", false)):
		_last_pair = payload[SLOT].duplicate(true)
	else:
		_available = false
		status = "Cargo save refused: %s. Retry after recovery." % str(result.get("reason", "write failed"))
	return result

func _whole(value: Variant) -> bool:
	return value is int or (value is float and is_finite(value) and value == floor(value))

func _reject(reason: StringName) -> Dictionary:
	status = "Parcel transfer refused: " + String(reason).replace("_", " ")
	return {"accepted": false, "reason": reason}

func _refuse(reason: StringName) -> Dictionary:
	_available = false
	status = "Cargo custody unavailable: " + String(reason).replace("_", " ") + ". Launch blocked."
	return {"accepted": false, "reason": reason}


## Retrying a repaired store may unlock only the unchanged last committed pair.
## An interrupted document or different durable pair remains fail-closed.
func retry_custody() -> bool:
	if _sealed or not is_instance_valid(authority) or locker_handle.is_empty() or ship_handle.is_empty():
		return false
	var read := _read_pair(false)
	var live := {"locker": authority.get_quantity(locker_handle, ITEM), "titan": authority.get_quantity(ship_handle, ITEM)}
	if not bool(read.get("accepted", false)) or read.pair != live or live != _last_pair:
		return false
	_available = true
	return is_available()

func can_launch() -> bool:
	if not is_available():
		return false
	var read := _read_pair(false)
	var live := {"locker": authority.get_quantity(locker_handle, ITEM), "titan": authority.get_quantity(ship_handle, ITEM)}
	if not bool(read.get("accepted", false)) or read.pair != live or live != _last_pair:
		_refuse(&"store_recovery_required")
		return false
	return true


## Service endpoints carry composition identity outside the shared authority's
## generation schema. A stale endpoint from a replaced Main cannot alias a new
## authority whose local generation counters independently begin at one.
func _endpoint_handle(handle: Dictionary) -> Dictionary:
	var endpoint := handle.duplicate(true)
	endpoint["titan_custody_instance"] = get_instance_id()
	endpoint["titan_custody_generation"] = _endpoint_generation
	return endpoint
