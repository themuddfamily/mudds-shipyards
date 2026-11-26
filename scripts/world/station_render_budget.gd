class_name StationRenderBudget
extends Node3D

## Single owner of how much shadow and light workload the finished station
## submits per frame. It runs after every module, sign and dressing pass has
## built its geometry, and it changes no mesh, material, transform or light
## recipe. It only removes work whose result cannot reach the screen.
##
## **Light distance fades** release an omni or spot from the cluster once its
## whole pool is a few pixels wide; see [method apply_light_distance_fades].

## A light starts to fade once its pool, `2 * reach` wide, is about 8 pixels at
## 1080p with the authored 72 degree vertical field of view, and is released
## 30% further out. At 24 pixels the fade was visible in a 600 m capture as a
## few dozen changed pixels; at 8 it removes a pool smaller than the lamp's own
## bloom, and the emissive lamp itself is never touched.
const LIGHT_FADE_BEGIN_PER_METRE := 186.0
const LIGHT_FADE_LENGTH_PER_METRE := 56.0


## Releases station omni and spot lights from the cluster where their whole lit
## pool is a few pixels wide. Authored fades and vehicle-mounted lights are left
## alone, and a shadowed light keeps its shadow for as long as it is lit.
static func apply_light_distance_fades(world: Node3D) -> int:
	var changed := 0
	for candidate in world.find_children("*", "Light3D", true, false):
		var light := candidate as Light3D
		if light is DirectionalLight3D or light.distance_fade_enabled or _rides_a_body(light, world):
			continue
		var reach := 0.0
		if light is OmniLight3D:
			reach = (light as OmniLight3D).omni_range
		elif light is SpotLight3D:
			var spot := light as SpotLight3D
			reach = spot.spot_range * minf(1.0, tan(deg_to_rad(spot.spot_angle)))
		if reach <= 0.0:
			continue
		light.distance_fade_begin = reach * LIGHT_FADE_BEGIN_PER_METRE
		light.distance_fade_length = reach * LIGHT_FADE_LENGTH_PER_METRE
		light.distance_fade_shadow = light.distance_fade_begin + light.distance_fade_length
		light.distance_fade_enabled = true
		changed += 1
	return changed


static func _rides_a_body(node: Node, world: Node) -> bool:
	var ancestor := node.get_parent()
	while ancestor != null and ancestor != world:
		if ancestor is CharacterBody3D or ancestor is RigidBody3D or ancestor is AnimatableBody3D:
			return true
		ancestor = ancestor.get_parent()
	return false
