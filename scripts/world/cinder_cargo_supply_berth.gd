extends ShipBerth

## Cinder's authored hulls share one exclusive berth. Select the exact
## physical dock by the current lease owner; the lease and HeroShip's frozen
## landing snapshot retain their existing authority and tolerances.
const HAULER_ID: StringName = &"cinder_cargo_hauler"
const UTOPIA_ID: StringName = &"utopia_provisional"
var hauler_dock_transform := Transform3D.IDENTITY
var utopia_dock_transform := Transform3D.IDENTITY


func get_dock_transform() -> Transform3D:
	var owner := get_reservation_owner() as HeroShip
	if owner != null and owner.get_ship_id() == HAULER_ID:
		return global_transform * hauler_dock_transform
	if owner is UtopiaDropship and owner.get_ship_id() == UTOPIA_ID:
		return global_transform * utopia_dock_transform
	return super.get_dock_transform()


func get_assist_staging_transform() -> Transform3D:
	var utopia := get_reservation_owner() as UtopiaDropship
	if utopia != null and utopia.get_ship_id() == UTOPIA_ID:
		var dock := get_dock_transform()
		return Transform3D(dock.basis, dock * Vector3(0.0, assist_capture_center.y, 0.0))
	var owner := get_reservation_owner() as CinderCargoHauler
	if owner != null and owner.get_ship_id() == HAULER_ID:
		# Cross the deck lip at capture height, then let normal Hero landing
		# descend vertically onto the Hauler's exact physical contact pose.
		var dock := get_dock_transform()
		return Transform3D(dock.basis, dock * Vector3(0.0, assist_capture_center.y, 0.0))
	return super.get_assist_staging_transform()


func get_departure_lift_for(world_position: Vector3) -> Dictionary:
	var owner := get_reservation_owner() as UtopiaDropship
	if owner != null and owner.get_ship_id() == UTOPIA_ID \
			and is_inside_tree() and get_occupant() == owner:
		var dock := get_dock_transform()
		if dock.origin.distance_to(world_position) <= DEPARTURE_DOCK_TOLERANCE:
			return {"height": 4.0, "up": dock.basis.y.normalized()}
	return super.get_departure_lift_for(world_position)
