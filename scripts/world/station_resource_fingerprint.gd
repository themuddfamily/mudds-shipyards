class_name StationResourceFingerprint
extends RefCounted

## Stored-property fingerprints for the station components' integrity snapshots.
##
## `StationOperationsActivity`, `StationStructuralServiceDressing` and
## `StationServiceAgent` each record, when they build, a fingerprint of every
## stored property of the meshes and materials they own, and compare it again
## whenever they are audited; `ShipBerthFeedback` snapshots its nodes the same
## way. Each carried its own copy of the loop, and all paid for the same two
## things on every object:
##
## * `Object.get_property_list()`, which builds a dictionary per property - 125
##   of them for a `StandardMaterial3D` - only to keep the names. A native
##   class's stored properties are fixed, so that roster is resolved once per
##   class from `ClassDB`.
## * reading an `ArrayMesh`'s `_surfaces`, which under a real rendering device is
##   a read-back of every buffer of the mesh. A surface `StationSurfaceKit`
##   generated is identified by the hash of the arrays the kit committed.
##
## The class roster is a superset of what a live instance lists: a
## `StandardMaterial3D` drops stored properties its current feature flags make
## irrelevant, and the class roster keeps them. A fingerprint is therefore never
## less sensitive than it was, and stays comparable only with a fingerprint from
## this same class - which is the only comparison any component makes.

## Stored property names of script-free native resources, by class.
static var _class_storage_names := {}


## `name=hash(value)` for every stored property of `resource`, sorted.
static func hashed(resource: Resource) -> PackedStringArray:
	var result := PackedStringArray()
	if resource == null:
		return result
	for property_name in storage_property_names(resource):
		var token := _generated_surfaces_token(resource, property_name)
		if token.is_empty():
			token = str(hash(resource.get(property_name)))
		result.append("%s=%s" % [property_name, token])
	result.sort()
	return result


## `name=var_to_str(value)` for every stored property of `resource`, sorted.
static func verbatim(resource: Resource) -> PackedStringArray:
	var result := PackedStringArray()
	if resource == null:
		return result
	for property_name in storage_property_names(resource):
		var token := _generated_surfaces_token(resource, property_name)
		if token.is_empty() and property_name == &"_surfaces":
			# Stored surface bytes have no readable form worth the megabytes of
			# text `var_to_str` makes of them; their content hash says as much.
			token = "hashed:%d" % hash(resource.get(property_name))
		elif token.is_empty():
			token = var_to_str(resource.get(property_name))
		result.append("%s=%s" % [property_name, token])
	result.sort()
	return result


## Node classes whose stored properties are their class's, their script's,
## their metadata and - for a renderer - one material override per surface.
const _PLAIN_NODE_CLASSES: Array[StringName] = [
	&"Node3D", &"Marker3D", &"MeshInstance3D", &"Label3D", &"OmniLight3D", &"SpotLight3D",
]

## Stored script-variable names, by script.
static var _script_storage_names := {}


## The stored properties a fingerprint of `object` covers.
##
## A mesh, a built-in material or one of the plain node classes above lists its
## class's stored properties, its script's stored variables, its own metadata
## and, for a `MeshInstance3D`, its per-surface material overrides. Anything
## else - a class whose stored properties are per-instance, such as a
## `ShaderMaterial`'s parameters or a blend-shaped renderer, or a script that
## shapes its own property list - is asked for its own list, as every object
## used to be.
static func storage_property_names(object: Object) -> Array[StringName]:
	var native_class := object.get_class()
	var listed_by_class := object is Mesh or object is BaseMaterial3D \
		or _PLAIN_NODE_CLASSES.has(StringName(native_class))
	var renderer := object as MeshInstance3D
	if renderer != null and renderer.get_blend_shape_count() > 0:
		listed_by_class = false
	var script := object.get_script() as Script
	if script != null and (
			object.has_method(&"_get_property_list") or object.has_method(&"_validate_property")
		):
		listed_by_class = false
	if not listed_by_class:
		return _instance_storage_names(object)
	if not _class_storage_names.has(native_class):
		var declared: Array[StringName] = [&"script"]
		for property in ClassDB.class_get_property_list(native_class):
			if int(property.get("usage", 0)) & PROPERTY_USAGE_STORAGE:
				declared.append(StringName(property.get("name", &"")))
		_class_storage_names[native_class] = declared
	var names: Array[StringName] = _class_storage_names[native_class]
	var metadata := object.get_meta_list()
	var overrides := renderer.get_surface_override_material_count() if renderer != null else 0
	if script == null and metadata.is_empty() and overrides == 0:
		return names
	names = names.duplicate()
	if script != null:
		if not _script_storage_names.has(script):
			var stored: Array[StringName] = []
			for property in script.get_script_property_list():
				if int(property.get("usage", 0)) & PROPERTY_USAGE_STORAGE:
					stored.append(StringName(property.get("name", &"")))
			_script_storage_names[script] = stored
		names.append_array(_script_storage_names[script])
	for surface_index in overrides:
		names.append(StringName("surface_material_override/%d" % surface_index))
	for meta_name in metadata:
		names.append(StringName("metadata/%s" % meta_name))
	return names


static func _instance_storage_names(object: Object) -> Array[StringName]:
	var names: Array[StringName] = []
	for property in object.get_property_list():
		if int(property.get("usage", 0)) & PROPERTY_USAGE_STORAGE:
			names.append(StringName(property.get("name", &"")))
	return names


## What stands in for the stored surface bytes of a mesh the kit generated: the
## kit's hash of the committed arrays, with the per-surface state that is stored
## beside the bytes rather than derived from them. Empty when the kit cannot
## vouch for the surface, and the stored bytes are then read as before.
static func _generated_surfaces_token(resource: Resource, property_name: StringName) -> String:
	if property_name != &"_surfaces":
		return ""
	var mesh := resource as ArrayMesh
	if mesh == null:
		return ""
	var content := StationSurfaceKit.generated_surface_content_hash(mesh)
	if content == 0:
		return ""
	var material := mesh.surface_get_material(0)
	return "generated:%d:%d:%d:%s" % [
		content,
		mesh.surface_get_format(0),
		material.get_instance_id() if material != null else 0,
		mesh.surface_get_name(0),
	]
