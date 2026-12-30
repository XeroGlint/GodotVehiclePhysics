class_name GVPTVehicle
extends RigidBody3D
## Raycast suspension chassis with a first-pass tire-force approximation.
##
## Suspension and tire forces are evaluated in _integrate_forces at the
## physics timestep. Built-in gravity integration remains enabled.

signal suspension_telemetry_updated(telemetry: Array[Dictionary])

@export var wheel_configs: Array[GVPTWheelConfig] = []
@export var engine_config: GVPTEngineConfig
@export var transmission_config: GVPTTransmissionConfig

@export_group("Suspension")
@export_flags_3d_physics var suspension_collision_mask: int = 1
@export var suspension_enabled: bool = true

@export_group("Tire forces")
@export var tire_forces_enabled: bool = true
## Linear force response coefficients in N per (m/s). Tune in the demo.
@export_range(100.0, 30000.0, 100.0) var lateral_stiffness: float = 9000.0
@export_range(100.0, 30000.0, 100.0) var braking_stiffness: float = 12000.0
@export_range(0.0, 80.0, 1.0) var max_brake_force_per_wheel: float = 8000.0
@export_range(0.0, 60.0, 1.0) var max_steering_angle_degrees: float = 32.0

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
			wheel_telemetry.append(_make_airborne_telemetry(wheel_config))
			continue

		var contact_position: Vector3 = hit["position"]
		var contact_normal: Vector3 = hit["normal"].normalized()
		var hit_distance: float = mount_world.distance_to(contact_position)
		var suspension_length: float = hit_distance - wheel_config.radius
		var minimum_length: float = (
			wheel_config.suspension_rest_length - wheel_config.suspension_travel
		)
		var maximum_length: float = (
			wheel_config.suspension_rest_length + wheel_config.suspension_travel
		)
		suspension_length = clampf(suspension_length, minimum_length, maximum_length)

		var compression: float = maxf(
			wheel_config.suspension_rest_length - suspension_length,
			0.0
		)
		var spring_force: float = wheel_config.spring_rate * compression

		# Both direct-state methods use a world-space offset from body origin.
		var contact_offset: Vector3 = contact_position - body_transform.origin
		var contact_velocity: Vector3 = state.get_velocity_at_local_position(
			contact_offset
		)

		# Positive velocity means the suspension is being compressed.
		var compression_velocity: float = -contact_velocity.dot(suspension_up)
		var damping_rate: float = (
			wheel_config.compression_damping
			if compression_velocity >= 0.0
			else wheel_config.rebound_damping
		)
		var damper_force: float = damping_rate * compression_velocity
		var total_suspension_force: float = maxf(spring_force + damper_force, 0.0)

		state.apply_force(
			suspension_up * total_suspension_force,
			contact_offset
		)

		var tire_result: Dictionary = _calculate_tire_force(
			body_transform,
			contact_offset,
			contact_velocity,
			contact_normal,
			suspension_up,
			wheel_config,
			total_suspension_force
		)
		var tire_force: Vector3 = tire_result["force"]
		if tire_force.length_squared() > 0.0:
			state.apply_force(tire_force, contact_offset)

		wheel_telemetry.append({
			"wheel_name": wheel_config.name,
			"grounded": true,
			"contact_position": contact_position,
			"contact_normal": contact_normal,
			"suspension_length": suspension_length,
			"compression": compression,
			"compression_velocity": compression_velocity,
			"spring_force": spring_force,
			"damper_force": damper_force,
			"total_force": total_suspension_force,
			"longitudinal_speed": tire_result["longitudinal_speed"],
			"lateral_speed": tire_result["lateral_speed"],
			"longitudinal_tire_force": tire_result["longitudinal_force"],
			"lateral_tire_force": tire_result["lateral_force"],
			"tire_force": tire_force
		})

	suspension_telemetry_updated.emit(wheel_telemetry)


func _calculate_tire_force(
	body_transform: Transform3D,
	contact_offset: Vector3,
	contact_velocity: Vector3,
	contact_normal: Vector3,
	suspension_up: Vector3,
	wheel_config: GVPTWheelConfig,
	normal_load_estimate: float
) -> Dictionary:
	var result := {
		"force": Vector3.ZERO,
		"longitudinal_speed": 0.0,
		"lateral_speed": 0.0,
		"longitudinal_force": 0.0,
		"lateral_force": 0.0
	}
	if not tire_forces_enabled or normal_load_estimate <= 0.0:
		return result

	var steer_angle: float = 0.0
	if wheel_config.can_steer:
		steer_angle = deg_to_rad(
			steering_input * max_steering_angle_degrees
		)

	var wheel_forward: Vector3 = (-body_transform.basis.z).rotated(
		suspension_up,
		steer_angle
	)
	wheel_forward = (
		wheel_forward - contact_normal * wheel_forward.dot(contact_normal)
	).normalized()
	if wheel_forward.length_squared() < 0.0001:
		return result

	var wheel_right: Vector3 = wheel_forward.cross(contact_normal).normalized()
	var longitudinal_speed: float = contact_velocity.dot(wheel_forward)
	var lateral_speed: float = contact_velocity.dot(wheel_right)

	var brake_amount: float = brake_input * wheel_config.brake_weight
	if not wheel_config.can_steer:
		brake_amount = maxf(
			brake_amount,
			handbrake_input * wheel_config.brake_weight
		)

	var longitudinal_force: float = 0.0
	if absf(longitudinal_speed) > 0.01 and brake_amount > 0.0:
		var desired_brake: float = (
			-braking_stiffness * longitudinal_speed
		)
		var brake_limit: float = max_brake_force_per_wheel * brake_amount
		longitudinal_force = clampf(desired_brake, -brake_limit, brake_limit)

	var lateral_force: float = (
		-lateral_stiffness * lateral_speed * wheel_config.lateral_grip_multiplier
	)

	# A simple friction-circle cap prevents the combined tire force from
	# exceeding the available normal load multiplied by the wheel grip.
	var normal_alignment: float = maxf(contact_normal.dot(suspension_up), 0.0)
	var grip_limit: float = (
		normal_load_estimate
		* normal_alignment
		* wheel_config.grip_multiplier
	)
	var combined_force := Vector2(longitudinal_force, lateral_force)
	if combined_force.length() > grip_limit and combined_force.length() > 0.0:
		combined_force = combined_force.normalized() * grip_limit

	longitudinal_force = combined_force.x
	lateral_force = combined_force.y
	var total_tire_force: Vector3 = (
		wheel_forward * longitudinal_force
		+ wheel_right * lateral_force
	)

	result["force"] = total_tire_force
	result["longitudinal_speed"] = longitudinal_speed
	result["lateral_speed"] = lateral_speed
	result["longitudinal_force"] = longitudinal_force
	result["lateral_force"] = lateral_force
	return result


func _make_airborne_telemetry(wheel_config: GVPTWheelConfig) -> Dictionary:
	return {
		"wheel_name": wheel_config.name,
		"grounded": false,
		"compression": 0.0,
		"spring_force": 0.0,
		"damper_force": 0.0,
		"total_force": 0.0,
		"longitudinal_speed": 0.0,
		"lateral_speed": 0.0,
		"longitudinal_tire_force": 0.0,
		"lateral_tire_force": 0.0,
		"tire_force": Vector3.ZERO
	}
