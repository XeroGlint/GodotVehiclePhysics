class_name GVPTVehicle
extends RigidBody3D
## Main vehicle body with a first-pass raycast suspension implementation.
##
## Forces are added in _integrate_forces so they are evaluated by the physics
## server at a fixed physics timestep. Built-in gravity remains enabled.

signal suspension_telemetry_updated(telemetry: Array[Dictionary])

@export var wheel_configs: Array[GVPTWheelConfig] = []
@export var engine_config: GVPTEngineConfig
@export var transmission_config: GVPTTransmissionConfig

@export_group("Suspension")
@export_flags_3d_physics var suspension_collision_mask: int = 1
@export var suspension_enabled: bool = true

@export_group("Controls")
@export_range(-1.0, 1.0, 0.01) var steering_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var throttle_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var brake_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var handbrake_input: float = 0.0

## Latest per-wheel contact and force measurements. Useful for HUDs and tools.
var wheel_telemetry: Array[Dictionary] = []


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	wheel_telemetry.clear()

	if not suspension_enabled:
		return

	var body_transform: Transform3D = state.transform
	var suspension_up: Vector3 = body_transform.basis.y.normalized()
	var space_state: PhysicsDirectSpaceState3D = state.get_space_state()

	for wheel_config: GVPTWheelConfig in wheel_configs:
		if wheel_config == null:
			continue

		var mount_world: Vector3 = body_transform * wheel_config.mount_position
		var ray_length: float = (
			wheel_config.suspension_rest_length
			+ wheel_config.suspension_travel
			+ wheel_config.radius
		)
		var ray_end: Vector3 = mount_world - suspension_up * ray_length

		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			mount_world,
			ray_end,
			suspension_collision_mask,
			[get_rid()]
		)
		query.collide_with_areas = false
		query.collide_with_bodies = true

		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			wheel_telemetry.append({
				"wheel_name": wheel_config.name,
				"grounded": false,
				"compression": 0.0,
				"spring_force": 0.0,
				"damper_force": 0.0,
				"total_force": 0.0
			})
			continue

		var contact_position: Vector3 = hit["position"]
		var hit_distance: float = mount_world.distance_to(contact_position)
		var suspension_length: float = hit_distance - wheel_config.radius
		var minimum_length: float = (
			wheel_config.suspension_rest_length - wheel_config.suspension_travel
		)
		var maximum_length: float = (
			wheel_config.suspension_rest_length + wheel_config.suspension_travel
		)
		suspension_length = clampf(suspension_length, minimum_length, maximum_length)

		# Positive compression means the suspension is shorter than its rest length.
		var compression: float = maxf(
			wheel_config.suspension_rest_length - suspension_length,
			0.0
		)
		var spring_force: float = wheel_config.spring_rate * compression

		# The velocity API takes a body-local offset from the center of mass.
		var contact_offset_local: Vector3 = (
			body_transform.basis.inverse()
			* (contact_position - body_transform.origin)
		)
		var contact_velocity: Vector3 = state.get_velocity_at_local_position(
			contact_offset_local
		)

		# Moving down along the suspension axis compresses the spring.
		var compression_velocity: float = -contact_velocity.dot(suspension_up)
		var damping_rate: float = (
			wheel_config.compression_damping
			if compression_velocity >= 0.0
			else wheel_config.rebound_damping
		)
		var damper_force: float = damping_rate * compression_velocity

		# A suspension cannot pull the ground toward the chassis.
		var total_suspension_force: float = maxf(spring_force + damper_force, 0.0)
		state.apply_force(
			suspension_up * total_suspension_force,
			contact_offset_local
		)

		wheel_telemetry.append({
			"wheel_name": wheel_config.name,
			"grounded": true,
			"contact_position": contact_position,
			"contact_normal": hit["normal"],
			"suspension_length": suspension_length,
			"compression": compression,
			"compression_velocity": compression_velocity,
			"spring_force": spring_force,
			"damper_force": damper_force,
			"total_force": total_suspension_force
		})

	suspension_telemetry_updated.emit(wheel_telemetry)
