class_name GVPTDamageVisualController
extends Node3D
## Applies lightweight transform-based damage visuals to nodes owned by a GVPTVehicle.

@export var bindings: Array[GVPTDamageVisualBinding] = []

var target_vehicle: GVPTVehicle
var _initial_transforms: Dictionary = {}
var _detached_paths: Dictionary = {}

func attach(vehicle: GVPTVehicle) -> void:
	if target_vehicle != null and target_vehicle.component_damaged.is_connected(_on_component_damaged):
		target_vehicle.component_damaged.disconnect(_on_component_damaged)
	target_vehicle = vehicle
	_initial_transforms.clear()
	_detached_paths.clear()
	if target_vehicle == null:
		return
	if not target_vehicle.component_damaged.is_connected(_on_component_damaged):
		target_vehicle.component_damaged.connect(_on_component_damaged)
	for binding: GVPTDamageVisualBinding in bindings:
		if binding != null:
			var health: float = target_vehicle.damage_state.get_component_health(binding.component) if target_vehicle.damage_state != null else 1.0
			_apply_binding_visual(binding, health))

func _on_component_damaged(component: int, remaining_health: float) -> void:
	for binding: GVPTDamageVisualBinding in bindings:
		if binding != null and int(binding.component) == component:
			call_deferred("_apply_binding_visual", binding, remaining_health)

func _apply_binding_visual(binding: GVPTDamageVisualBinding, remaining_health: float) -> void:
	if target_vehicle == null or binding.target_path.is_empty():
		return
	var path_key: String = str(binding.target_path)
	if _detached_paths.has(path_key):
		return
	var target := target_vehicle.get_node_or_null(binding.target_path) as Node3D
	if target == null:
		return
	if not _initial_transforms.has(path_key):
		_initial_transforms[path_key] = {"scale": target.scale, "rotation": target.rotation}
	var initial: Dictionary = _initial_transforms[path_key]
	var damage_ratio: float = 1.0 - clampf(remaining_health, 0.0, 1.0)
	var scale_multiplier: Vector3 = Vector3.ONE - binding.deformation_scale * damage_ratio
	scale_multiplier = Vector3(maxf(scale_multiplier.x, 0.1), maxf(scale_multiplier.y, 0.1), maxf(scale_multiplier.z, 0.1))
	target.scale = initial["scale"] * scale_multiplier
	target.rotation = initial["rotation"] + Vector3(
		deg_to_rad(binding.deformation_rotation_degrees.x),
		deg_to_rad(binding.deformation_rotation_degrees.y),
		deg_to_rad(binding.deformation_rotation_degrees.z)
	) * damage_ratio
	if binding.detach_on_destroy and remaining_health <= binding.detach_health_threshold:
		_detached_paths[path_key] = true
		call_deferred("_detach_target", binding)

func _detach_target(binding: GVPTDamageVisualBinding) -> void:
	if target_vehicle == null or binding == null:
		return
	var target := target_vehicle.get_node_or_null(binding.target_path) as Node3D
	if target == null:
		return
	var new_parent: Node = target_vehicle.get_parent()
	if new_parent == null:
		var scene_tree: SceneTree = target_vehicle.get_tree()
		if scene_tree != null:
			new_parent = scene_tree.current_scene
	if new_parent == null:
		return
	target.reparent(new_parent, true)
	if target is RigidBody3D:
		var detached_body := target as RigidBody3D
		detached_body.freeze = false
		detached_body.apply_central_impulse(binding.detach_impulse)
